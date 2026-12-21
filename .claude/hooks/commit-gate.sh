#!/usr/bin/env bash
# ============================================================================
# Garde-fou CAP⁴ — version générique, paramétrable par le bloc ci-dessous.
#
# Quatre contrôles à la suite, avant toute commande qui crée un commit :
#   1. une revue de sécurité consignée dans le registre — une par commit, et
#      non une par jour ;
#   2. si la version de l'autorité change : section correspondante dans
#      VERSIONS.md, reflets alignés, version mentionnée dans AVANCEMENT.md ;
#   3. l'état de production annoncé par AVANCEMENT.md s'accorde avec ce que la
#      branche de production porte réellement ;
#   4. les fichiers de suivi tiennent leur budget de lignes, le registre a été
#      tourné vers ses archives à la publication d'une version, et VERSIONS.md
#      ne garde que la mineure publiée.
#
# **Rien ne s'exécute avant le filtre de commande.** Ce hook court avant CHAQUE
# commande, et sous Git Bash / Windows un processus lancé coûte ~90 ms — mesuré
# le 2026-10-21 au chronomètre builtin, sur 45 tours en rotation. La résolution
# du dépôt est donc descendue sous le filtre, et le `$(dirname …)` du bloc de
# config au-dessus a disparu : une commande ordinaire lit le payload, ne
# reconnaît pas un commit, et sort — 188 ms, le plancher d'un script bash vide.
#
# *Depuis la v3.2.0, `settings.json` ne le lance même plus sur une commande
# ordinaire : son handler Bash porte `"if": "Bash(git *)"`. Le pré-filtre
# ci-dessous reste la ceinture, pour le jour où ce champ serait ignoré.*
#
# Origine : `forge` (2026-08-19), généralisé le 2026-08-26.
# Documentation du sens de chaque contrôle : docs/SETUP.md §6.
# ============================================================================
set -uo pipefail

# ┌───────────────────────────────────────────────────────────────────────────┐
# │ À ADAPTER — configuration du projet. C'est le SEUL bloc à toucher.        │
# └───────────────────────────────────────────────────────────────────────────┘

# Le fichier qui fait AUTORITÉ sur le numéro de version, en JSON.
#   projet npm ordinaire  → "package.json"
#   extension navigateur  → "manifest.json"  (c'est ce que le navigateur lit)
VERSION_FILE="pyproject.toml"
# Anonymator : pyproject.toml plutôt que anonymator/__init__.py, parce que c'est
# le fichier que l'audit du parc CAP⁴ lit (cap4-parc.sh). Les deux sont tenus
# égaux par tests/test_version.py ; __version__ est ce que l'exe affiche.

# Les fichiers qui doivent SUIVRE l'autorité. Vide = aucun contrôle d'alignement.
#   extension npm → ("package.json" "package-lock.json")
# Un `package-lock.json` porte la version à deux endroits depuis lockfileVersion 2,
# la racine et packages[""] : les deux sont lus, sans avoir à le déclarer.
VERSION_MIRRORS=("anonymator/__init__.py")

# La version publiée doit-elle être mentionnée dans AVANCEMENT.md ? (1 / 0)
REQUIRE_VERSION_IN_AVANCEMENT=1

# La référence git qui porte la production, pour le contrôle 3.
PROD_REF="origin/main"

# Chemins des documents de la méthode, relatifs à la racine du dépôt.
REGISTRY="docs/SECURITY.md"
VERSIONS="docs/VERSIONS.md"
AVANCEMENT="docs/AVANCEMENT.md"

# Les archives par version du registre — `SECURITY-vX.Y.Z.md` — vivent dans ce
# répertoire, gitignoré comme le registre lui-même. Il se DÉDUIT de `REGISTRY`
# pour qu'un seul chemin soit à tenir ; le changer ici si le projet range ses
# archives ailleurs.
#
# **Déduit par expansion, pas par `dirname`.** Cette ligne est au-dessus du filtre
# de commande : elle courait donc avant CHAQUE commande, et le `$(dirname …)`
# qu'elle portait y lançait un processus. Mesuré le 2026-10-21 : 268 ms contre
# 191 ms pour le même chemin rapide sans elle — **30 % du coût du hook, sur les
# neuf commandes sur dix qui ne créent aucun commit**. La campagne de la v3.1.0
# l'avait manqué : elle cherchait les processus *sous* le filtre.
#
# Anonymator : `docs/archives/` (au pluriel), le dossier d'archives déjà en
# usage avant la méthode — un seul dossier plutôt que deux voisins.
case "$REGISTRY" in
  */*) ARCHIVES="${REGISTRY%/*}/archives" ;;
  *)   ARCHIVES="./archives" ;;
esac

# Note pour un projet NON-JSON (pyproject.toml, Cargo.toml, gradle.properties…) :
# seule la fonction `lire_versions` ci-dessous est à remplacer. Elle reçoit un
# chemin et écrit zéro, une ou plusieurs versions, une par ligne. Tout le reste
# du script est indépendant du format.

# ┌───────────────────────────────────────────────────────────────────────────┐
# │ À partir d'ici, générique. Ne pas modifier sans repasser le banc.         │
# └───────────────────────────────────────────────────────────────────────────┘

# node sert à lire le payload JSON et les numéros de version. Son absence est
# une panne d'outillage, pas une ambiguïté de format : on bloque plutôt que de
# laisser un garde-fou hors service passer inaperçu.
command -v node >/dev/null 2>&1 || { echo "commit-gate: node introuvable, impossible de lire le payload. Garde-fou inopérant." >&2; exit 2; }

# **Lu par un builtin, pas par `cat`.** Un `cat` coûterait un processus, soit
# ~90 ms sur chaque commande. Le `read` ne rend pas 0 faute de délimiteur : le
# `|| true` est donc normal, pas une négligence.
IFS= read -r -d '' payload 2>/dev/null || true
[ -z "$payload" ] && exit 0

# **Pré-filtre, et il ne lance rien non plus.** Une commande dont le payload ne
# contient nulle part le mot `git` ne peut pas créer de commit : on sort avant
# `node`. C'est un sur-ensemble STRICT du filtre réel — `GIT_PREFIXE` exige lui
# aussi le littéral `git` —, donc aucun angle mort neuf, et neuf commandes sur
# dix n'atteignent plus node.
#
# *La première tentative, un `printf | grep`, avait RALENTI le hook — deux
# processus pour en économiser un. Seul en supprimer paie, et `dash` avec un
# `cat` reste plus lent que `bash` avec son `read` builtin : la table des
# mesures est dans `archive/2026-10-21-cout-de-lancement-mesures.md` du kit.*
case "$payload" in *git*) ;; *) exit 0 ;; esac

# Extraction JSON réelle plutôt qu'un sed gourmand : un sed sur `.*` avale les
# champs voisins (ex. "description"), et sur un fichier minifié attraperait la
# version d'autre chose que du paquet.
command=$(printf '%s' "$payload" | node -e 'let d="";process.stdin.on("data",c=>d+=c).on("end",()=>{try{process.stdout.write(JSON.parse(d).tool_input?.command??"")}catch{process.exit(0)}})')

if [ -z "$command" ]; then
  echo "commit-gate: tool_input.command introuvable dans le payload (JSON invalide ou format inattendu) ; laisse passer sans vérification. Si ça se reproduit, vérifier le format envoyé par le hook PreToolUse." >&2
  exit 0
fi

# Filtre par motif plutôt que par sous-chaîne littérale : une simple recherche
# de "*git commit*" rate "git   commit" (espaces multiples), "git -c x=y
# commit", et les opérations qui créent un commit sans le mot "commit"
# (merge, revert, cherry-pick, rebase --continue, am).
#
# Le préfixe est nommé une fois : un début de commande, puis `git` et ses
# options globales éventuelles (`-C chemin`, `-c clé=valeur`). Les deux motifs
# ci-dessous le partagent, et une correction de l'un profite à l'autre.
GIT_PREFIXE='(^|[;&|(]|&&|\|\|)[[:space:]]*git([[:space:]]+-[^[:space:]]+([[:space:]]+[^[:space:]]+)?)*[[:space:]]+'

if ! printf '%s' "$command" | grep -Eq "${GIT_PREFIXE}(commit|merge|revert|cherry-pick|rebase|am)([[:space:]]|\$)"; then
  exit 0
fi

# --- Les gestes de récupération ne créent aucun commit ---
#
# **Ajouté le 2026-09-06, sur un faux positif mesuré chez `forge`.** Le motif
# ci-dessus ne lit que le verbe : `git rebase --abort`, `git merge --abort`,
# `git cherry-pick --quit` et leurs cousins y entraient comme des créations de
# commit. Conséquence concrète, et c'est ce qui la rend inacceptable : un rebase
# qui tourne mal un jour où l'entrée du registre n'est pas encore écrite laisse
# l'arbre en état intermédiaire ET refuse la commande qui l'en sortirait. Le
# garde-fou bloquait alors une **récupération**, jamais une écriture — l'inverse
# exact de ce que l'en-tête du contrôle 1 revendique.
#
# `--continue` reste bloqué, et ce n'est pas un oubli : c'est le seul de la
# famille qui crée réellement un commit.
#
# **La dispense s'éteint dès qu'un `git commit` figure dans la commande**, pour
# qu'un `git rebase --abort && git commit -m x` ne passe pas à la faveur du
# premier. Ce qui reste ouvert se dit : `git rebase --abort && git merge x`
# passerait, la dispense ne regardant pas chaque invocation séparément. C'est un
# commit manqué, pas un blocage inventé — le sens d'échec que ce hook s'impose —
# et le plancher du contrôle 1 le rattrape au commit suivant, le solde étant
# alors sous la barre. Un faux positif, lui, n'a rien qui le rattrape.
if printf '%s' "$command" | grep -Eq -- '--(abort|quit|skip|edit-todo)([[:space:]]|$)' \
  && ! printf '%s' "$command" | grep -Eq "${GIT_PREFIXE}commit([[:space:]]|\$)"; then
  exit 0
fi

# --- Résolution du dépôt : celui d'où part le commit ---
#
# **Le répertoire courant d'abord, CLAUDE_PROJECT_DIR en repli seulement.**
# L'ordre inverse a coûté deux blocages à `forge` le 2026-08-15 : cette variable
# nomme le **projet**, jamais le worktree courant, si bien que les trois
# contrôles évaluaient un dépôt étranger au diff qu'on écrivait — et que le
# premier blocage décrivait la release d'une AUTRE session. La leçon est qu'un
# message qui ne dit pas *où* il a cherché est indéfendable : chaque message
# ci-dessous nomme donc le dépôt évalué.
rev=()
resoudre_depot() {
  rev=()
  mapfile -t rev < <(git rev-parse --show-toplevel --git-common-dir --git-path commit-gate-state 2>/dev/null)
  [ "${#rev[@]}" -ge 3 ] && [ -n "${rev[0]:-}" ]
}

if ! resoudre_depot; then
  if ! { [ -n "${CLAUDE_PROJECT_DIR:-}" ] && cd "${CLAUDE_PROJECT_DIR}" 2>/dev/null && resoudre_depot; }; then
    echo "commit-gate: impossible de déterminer le dépôt (ni le répertoire courant, ni CLAUDE_PROJECT_DIR='${CLAUDE_PROJECT_DIR:-}' n'est un dépôt git). Garde-fou inopérant." >&2
    exit 0
  fi
fi

# --- Le dépôt de la COMMANDE, et non celui de la session ---
#
# **Ajouté le 2026-11-05, sur une mesure faite chez `zeendoc_siret_sync`.** Le
# hook court AVANT la commande : son répertoire courant est celui de la session,
# et le `cd` d'un `cd ../wt-x && git commit` ne s'est pas encore exécuté. Ce
# projet développait en worktrees committés depuis une session ouverte sur
# `main` : aucun worktree ne portait de fichier d'état — le hook n'y avait
# jamais couru —, le plancher de `main` était resté à 3 pour un solde de 208,
# et les contrôles de publication n'avaient tourné sur aucune release. Banc
# vert, déclenchement vérifié : rien de ce qu'on vérifiait ne pouvait le voir.
#
# Deux règles, et aucune ne lance de processus tant que la commande n'a ni `cd`
# ni `-C` :
#   - `git -C <chemin>` est SUIVI, chaîné comme git le fait (chaque `-C`
#     relatif au précédent) : c'est ce dépôt-là qui est évalué ;
#   - un `cd` placé avant l'invocation qui committe est suivi pour VÉRIFIER
#     seulement : s'il reste dans le dépôt de la session, rien ne change — c'est
#     le `cd <session> && git commit` courant ; s'il en sort, ou si sa cible ne
#     se lit pas (`$VAR`, `cd -`), le commit est REFUSÉ.
#
# *Refuser plutôt que suivre le `cd`* : lire un enchaînement shell est
# approximatif (sous-shells, conditions, variables), et un `cd` mal lu ferait
# évaluer un troisième dépôt en silence — le défaut exact qu'on referme. Un
# refus se voit ; `git -C` est un seul jeton, sans ambiguïté, et c'est ce que le
# message propose.
session_top=${rev[0]}
refuser_dossier() {
  echo "commit-gate: $1" >&2
  echo "Le garde-fou évalue le dépôt de la session (${session_top}) et ne suit pas un changement de dossier. Relancer avec « git -C <chemin> commit … », ou ouvrir la session dans le dossier qui commite." >&2
  exit 2
}
# Retire une paire de guillemets englobants, simples ou doubles. Builtin, sans
# sous-shell : appelée en `$( )`, elle coûterait un fork par cible.
sans_guillemets() {
  cible=$1
  case "$cible" in \"*\"|\'*\') cible=${cible:1:${#cible}-2} ;; esac
}

q="'"
invocation=""
re_invocation="${GIT_PREFIXE}(commit|merge|revert|cherry-pick|rebase|am)([[:space:]]|\$)"
[[ $command =~ $re_invocation ]] && invocation=${BASH_REMATCH[0]}

# Les `cd` qui PRÉCÈDENT l'invocation. Ceux d'après ne changent rien au commit.
# Insensible à la casse pour PowerShell (`set-location`), et seulement ici :
# appliquée au `-C` ci-dessous, elle prendrait `git -c clé=valeur` pour un
# changement de dossier.
avant=${command%%"$invocation"*}
re_cd="(^|[;&|(]|&&|\|\|)[[:space:]]*(cd|pushd|chdir|sl|Set-Location|Push-Location)([[:space:]]+-(Literal)?Path)?([[:space:]]+(\"[^\"]*\"|${q}[^${q}]*${q}|[^[:space:];&|)]+))?[[:space:]]*([;&|)]|\$)"
ici=$PWD
bouge=0
shopt -s nocasematch
while [[ $avant =~ $re_cd ]]; do
  avant=${avant#*"${BASH_REMATCH[0]}"}
  verbe=${BASH_REMATCH[2]}
  sans_guillemets "${BASH_REMATCH[6]}"
  case "$cible" in
    ''|-|*'$'*|*'`'*|*'%'*) refuser_dossier "« ${verbe} ${cible} » avant le commit : cible illisible pour le garde-fou." ;;
    '~'|'~/'*) cible="${HOME}${cible#\~}" ;;
  esac
  cd -- "$cible" 2>/dev/null || refuser_dossier "« ${verbe} ${cible} » avant le commit : dossier introuvable."
  bouge=1
done
shopt -u nocasematch
if [ "$bouge" = 1 ]; then
  arrivee=$(git rev-parse --show-toplevel 2>/dev/null)
  [ "$arrivee" = "$session_top" ] \
    || refuser_dossier "la commande change de dépôt avant de committer (${arrivee:-hors dépôt git})."
fi

# Les `-C` de l'invocation elle-même, entre `git` et le verbe — et seulement
# là : après le verbe, `git commit -C <commit>` réutilise un message, il ne
# change pas de dossier.
options=${invocation%[[:space:]]}
options=${options%[[:space:]]*}
options=${options#*git}
re_C="(^|[[:space:]])-C[[:space:]]+(\"[^\"]*\"|${q}[^${q}]*${q}|[^[:space:]]+)"
suivi=0
while [[ $options =~ $re_C ]]; do
  options=${options#*"${BASH_REMATCH[0]}"}
  sans_guillemets "${BASH_REMATCH[2]}"
  cd -- "$cible" 2>/dev/null || { echo "commit-gate: « git -C ${cible} » : dossier introuvable depuis ${PWD}." >&2; exit 2; }
  suivi=1
done
if [ "$suivi" = 1 ]; then
  resoudre_depot || { echo "commit-gate: « git -C » mène à ${PWD}, qui n'est pas un dépôt git." >&2; exit 2; }
else
  # Les chemins relatifs de `rev` se lisent depuis là où ils ont été résolus.
  cd -- "$ici" 2>/dev/null || true
fi

project_dir=${rev[0]}
common_dir=${rev[1]}
state_file=${rev[2]}

if ! cd "$project_dir" 2>/dev/null; then
  echo "commit-gate: '${project_dir}' inaccessible. Garde-fou inopérant." >&2
  exit 0
fi

# Un worktree lié porte un **fichier** `.git`, le dépôt principal un
# répertoire. Le test ne coûte aucun processus, et il ne sert qu'à rendre le
# message d'un registre absent actionnable : dire d'où le copier.
if [ -f .git ]; then
  depot_principal=$(cd -- "$(dirname -- "$common_dir")" 2>/dev/null && pwd)
else
  depot_principal=""
fi

failed=0

# Zéro, une ou plusieurs versions portées par un fichier JSON, une par ligne.
# Seule fonction à remplacer pour un projet non-JSON (cf. bloc À ADAPTER).
lire_versions() {
  lire_versions_flux "$1" < "$1" 2>/dev/null
}

# Anonymator (projet Python) : le format se choisit à l'extension du chemin.
# JSON garde le code générique ; `.toml` lit `version = "…"` sous [project] ou
# [tool.poetry] ; `.py` lit `__version__ = "…"`. Lit le contenu sur stdin, pour
# servir aussi à `lire_version_ref` (contenu tiré de git).
lire_versions_flux() {
  case "$1" in
    *.toml)
      awk '/^\[/{s=($0 ~ /^\[(project|tool\.poetry)\][[:space:]]*\r?$/); next}
           s && /^[[:space:]]*version[[:space:]]*=/ {
             if (match($0, /["\047][^"\047]+["\047]/)) { print substr($0, RSTART+1, RLENGTH-2); exit } }'
      return ;;
    *.py)
      sed -nE "s/^__version__[[:space:]]*=[[:space:]]*[\"']([^\"']+)[\"'].*/\1/p" | head -n 1
      return ;;
  esac
  node -e '
    try {
      const p = JSON.parse(require("fs").readFileSync(0, "utf8"));
      const out = [];
      if (p.version) out.push(String(p.version));
      if (p.packages && p.packages[""] && p.packages[""].version) out.push(String(p.packages[""].version));
      if (out.length) process.stdout.write(out.join("\n") + "\n");
    } catch {}
  ' 2>/dev/null
}

# La version portée par une référence git, pour l'autorité seulement.
lire_version_ref() {
  git show "$1:${VERSION_FILE}" 2>/dev/null | lire_versions_flux "${VERSION_FILE}" | head -n 1 | tr -d '\n'
}

# --- Contrôle 1 : une revue de sécurité par commit ---
#
# **La date ne suffit pas, et ce n'était pas un oubli.** Chez `forge`, ce
# contrôle n'a lu que la date pendant trois semaines, la discipline d'une revue
# par commit étant déléguée par écrit à l'auteur. Ce que cette délégation a
# coûté est mesuré, et les journées passées ne bougeront plus : 63 commits pour
# 19 entrées le 2026-08-13, 16 pour 2 le 2026-08-15. Une discipline laissée à la
# charge de l'auteur dans un dépôt qui commite souvent n'est pas tenue.
#
# **Le solde, plutôt que le SHA.** Le commit qu'on écrit n'existe pas encore
# quand ce script court — ce qui écarte toute vérification par SHA. Ce qu'on
# peut mesurer est un écart cumulé : `solde = entrées − commits`. Une revue par
# commit le laisse constant — l'entrée le monte d'un, le commit le redescend
# d'un —, et un commit sans revue le fait tomber. Le script mémorise un
# **plancher** et refuse que le solde passe dessous.
#
# **Une tolérance d'exactement un, et elle n'est pas un arrondi.** Au moment où
# ce script autorise un `git commit`, l'entrée de ce diff est déjà écrite et le
# commit n'a pas eu lieu : le solde vaut donc un de plus que son régime. Le
# plancher est posé à `solde - 1` pour cette raison précise, et il cliquette
# **vers le haut** — `max(plancher, solde - 1)` —, si bien qu'un lot d'entrées
# reversé depuis un worktree n'achète qu'un seul commit, jamais autant que
# d'entrées reversées.
#
# **Pourquoi le reflog et non `HEAD`.** Un SHA de `HEAD` bouge aussi sur
# `git checkout`, et on change de branche sans arrêt — bloquer là-dessus aurait
# exigé une entrée de registre pour un simple changement de branche. Le reflog
# de `HEAD` est **par worktree**, et ses entrées `commit`, `commit (amend)` et
# `commit (merge)` ne comptent que ce qui crée réellement un commit ici.
#
# **Ce qu'il ne ferme pas.** Un `cherry-pick` ou un `revert` n'écrit pas
# `commit` dans le reflog et n'est donc pas compté ; deux commits dans une seule
# commande ne sont vus qu'une fois ; le contenu de l'entrée n'est pas confronté
# au diff ; et **le premier commit qui suit la pose du plancher est libre**,
# prix exact de la tolérance d'un. Ces cas manquent un commit — ils ne peuvent
# pas inventer de blocage. Le mode d'échec reste le silence, jamais le faux
# positif, ce qui est l'ordre de grandeur qu'on peut se permettre pour un
# garde-fou qui court devant chaque commande.
today=$(date +%F)

if [ ! -f "$REGISTRY" ]; then
  echo "${REGISTRY} absent de ${project_dir}." >&2
  if [ -n "$depot_principal" ]; then
    echo "Ce répertoire est un worktree lié, et le registre est gitignoré donc non partagé : le copier depuis ${depot_principal}/${REGISTRY}, y écrire la revue, et penser à l'y refusionner." >&2
  else
    echo "Le recréer depuis docs/SETUP.md avant de committer." >&2
  fi
  failed=1
else
  # **Les archives comptent.** Le contrôle 4 exige que la clôture d'une version
  # déplace les entrées du registre vers `${ARCHIVES}/SECURITY-vX.Y.Z.md` ; si
  # le décompte ne lisait que le registre, la rotation ferait tomber le solde
  # d'autant et bloquerait à tort le commit suivant. Les deux gardes se
  # tiennent : celle-ci compte ce que celle-là déplace.
  entrees=$(cat "$REGISTRY" "$ARCHIVES"/SECURITY-*.md 2>/dev/null | grep -c '^### ')

  if ! grep -q "^### ${today}" "$REGISTRY"; then
    echo "Aucune revue de sécurité datée du ${today} dans ${project_dir}/${REGISTRY}." >&2
    echo "Analyser le diff selon la grille, consigner l'entrée, puis recommencer." >&2
    failed=1
  fi

  commits=$(git reflog show HEAD --format=%gs 2>/dev/null | grep -c '^commit')
  solde=$(( ${entrees:-0} - ${commits:-0} ))

  # **Le format est marqué, et la valeur est contrôlée entière.** Un fichier
  # d'état tronqué ou trituré passait le seul test de présence et ressortait en
  # « [: … : integer expected » sur CHAQUE commande git, le contrôle étant dès
  # lors inopérant sans que rien ne le dise — du bruit et aucune garde. Une
  # valeur illisible vaut donc absence, et le plancher se repose.
  plancher=""
  if [ -f "$state_file" ]; then
    read -r marque valeur _ < "$state_file" 2>/dev/null || true
    if [ "${marque:-}" = "v2" ] && [[ ${valeur:-} =~ ^-?[0-9]+$ ]]; then
      plancher=$valeur
    fi
  fi

  if [ -z "$plancher" ]; then
    plancher=$(( solde - 1 ))
    echo "commit-gate: plancher posé à ${plancher} dans ${project_dir} (${entrees} entrée(s) au registre, ${commits} commit(s) au reflog). Le contrôle « une revue par commit » mord dès le commit qui suivra celui-ci."
  elif [ "$solde" -lt "$plancher" ]; then
    echo "Un commit a eu lieu sans que ${project_dir}/${REGISTRY} gagne sa revue." >&2
    echo "Solde « entrées − commits » : ${entrees} − ${commits} = ${solde}, sous le plancher de ${plancher}." >&2
    echo "La règle est une revue par diff, pas une par jour : une entrée datée du ${today} peut très bien exister et couvrir un autre commit." >&2
    echo "Écrire l'entrée du diff qui vient d'être commité, puis recommencer." >&2
    failed=1
  fi

  # Le plancher n'est posé que si le contrôle 1 est passé : sinon on
  # enregistrerait comme « suffisant » un registre qu'on vient de refuser.
  # **Le cliquet ne redescend jamais** : sans le `-gt`, une série de commits
  # refusés puis contournés rabaisserait la barre d'autant, et le garde-fou
  # finirait par entériner le contournement.
  if [ "$failed" -eq 0 ]; then
    [ "$(( solde - 1 ))" -gt "$plancher" ] && plancher=$(( solde - 1 ))
    printf 'v2 %s %s %s\n' "$plancher" "${commits:-0}" "${entrees:-0}" > "$state_file" 2>/dev/null \
      || echo "commit-gate: plancher non écrit dans ${state_file} (répertoire git en lecture seule ?). Le contrôle « une revue par commit » est inopérant tant que ça dure." >&2
  fi
fi

# --- Contrôle 2 : cohérence de version ---
#
# On compare des VALEURS, pas des noms de fichiers : que l'autorité figure dans
# un diff ne veut rien dire en soi (un `npm install` modifie `package.json` sans
# toucher à "version"). On lit la version courante sur le disque et la
# précédente dans HEAD, et on ne s'intéresse qu'à un changement réel de valeur.
version=""
[ -f "$VERSION_FILE" ] && version=$(lire_versions "$VERSION_FILE" | head -n 1)

if [ -n "$version" ]; then
  previous=$(lire_version_ref HEAD)

  if [ -z "$previous" ]; then
    : # L'autorité n'existait pas encore dans HEAD : création initiale, pas une
      # publication de version.
  elif [ "$previous" = "$version" ]; then
    : # Version inchangée : rien à vérifier, même si le fichier a changé.
  else
    escaped=${version//./\\.}

    if ! grep -q "^## \[${escaped}\]" "$VERSIONS" 2>/dev/null; then
      echo "${VERSION_FILE} passe en ${version} mais ${project_dir}/${VERSIONS} n'a pas de section [${version}]." >&2
      failed=1
    fi

    # Les reflets. Chaque version trouvée dans un fichier reflet doit valoir
    # l'autorité — y compris la seconde d'un package-lock.json, que `npm version`
    # tient à jour mais qu'une édition à la main oublie régulièrement.
    for mirror in "${VERSION_MIRRORS[@]+"${VERSION_MIRRORS[@]}"}"; do
      [ -f "$mirror" ] || continue
      [ "$mirror" = "$VERSION_FILE" ] && continue
      while IFS= read -r v; do
        [ -z "$v" ] && continue
        if [ "$v" != "$version" ]; then
          echo "${VERSION_FILE} est en ${version} mais ${mirror} porte ${v} (${project_dir})." >&2
          failed=1
        fi
      done < <(lire_versions "$mirror")
    done

    # La brique A d'AVEC. Le contrôle est volontairement GROSSIER — la version
    # citée quelque part dans le fichier — parce que le hook compte, il ne lit
    # pas : exiger une forme précise reviendrait à valider une rédaction, ce que
    # seule une relecture humaine peut faire.
    if [ "$REQUIRE_VERSION_IN_AVANCEMENT" = "1" ] && ! grep -q -- "${escaped}" "$AVANCEMENT" 2>/dev/null; then
      echo "${VERSION_FILE} passe en ${version} mais ${project_dir}/${AVANCEMENT} ne mentionne pas cette version." >&2
      failed=1
    fi

    # --- La brique T : la version dit ce que ses tests ont fait ---
    #
    # **La garde ne court QUE si la section existe.** Sinon le message « pas de
    # section » et celui-ci se cumuleraient, et une assertion qui a deux causes
    # ne mesure plus la garde qu'elle nomme — c'est la règle du banc, tenue ici.
    #
    # Volontairement grossier, comme la brique A : on exige une ligne `T —` qui
    # porte quelque chose. Un `n/a` NU est refusé — un « non concerné » sans
    # raison ne prouve pas qu'il a été considéré, c'est la règle du rapport de
    # fin de release tenue par une condition mécanique.
    #
    # La ligne nomme le runner ET le périmètre. Le second n'est pas décoratif :
    # un test désélectionné par un marqueur (`addopts = "-m 'not integration'"`)
    # n'apparaît pas du tout dans un rapport JUnit, contrairement à un `skipped`.
    # Aucun fichier ne porte donc le périmètre ; seule cette phrase le peut.
    if grep -q "^## \[${escaped}\]" "$VERSIONS" 2>/dev/null; then
      ligne_t=$(awk -v titre="## [${version}]" '
        index($0, titre) == 1 {p=1; next}
        p && /^## \[/ {exit}
        p && /^[[:space:]]*-?[[:space:]]*T —/ {print; exit}' "$VERSIONS" 2>/dev/null)
      reste_t=$(printf '%s' "$ligne_t" | sed -E 's/^[[:space:]]*-?[[:space:]]*T —[[:space:]]*//')

      # **Une seule condition décide, deux messages l'expliquent.** La version
      # précédente testait d'abord `-z "$ligne_t"` puis, en `elif`, le reste
      # vide ou `n/a` nu — mais la seconde condition couvre déjà la première
      # (pas de ligne ⇒ reste vide). Muter la première ne faisait donc rougir
      # aucune assertion : le cas retombait sur la seconde et bloquait quand
      # même. Deux branches qui se recouvrent ne se mesurent pas séparément.
      # La garde couvre ici DEUX scénarios, et sa mutation fait rougir deux
      # assertions — comme l'alignement des reflets au contrôle 2.
      if [ -z "$reste_t" ] || printf '%s' "$reste_t" | grep -qiE '^n/a\.?$'; then
        if [ -z "$ligne_t" ]; then
          echo "${VERSION_FILE} passe en ${version} mais la section [${version}] de ${project_dir}/${VERSIONS} ne porte pas de ligne « T — »." >&2
          echo "Relancer la suite en one-shot, puis écrire son résultat — « T — vitest : 412 tests, 0 échec, ${today}. » — ou un n/a motivé — « T — n/a — diff sans code. »" >&2
        else
          echo "La ligne « T — » de la section [${version}] de ${project_dir}/${VERSIONS} ne porte rien, ou un « n/a » sans motif." >&2
          echo "Un « non concerné » sans raison ne prouve pas qu'il a été considéré : écrire « T — n/a — <motif> »." >&2
        fi
        failed=1
      fi

    fi

    # **Sur stdout, et c'est délibéré.** Un hook PreToolUse ne remonte stderr
    # qu'avec un code de sortie 2 ; ce rappel-ci sort en code 0 quand tout le
    # reste passe, si bien que sur stderr il partirait dans une branche qui le
    # jette (« trou 3 » de `forge`, documenté chez lui et jamais refermé). Ce
    # qu'on y gagne est borné et il faut le dire : stdout en code 0 est montré à
    # l'humain en mode transcription, jamais donné au modèle. C'est le bon
    # destinataire — celui qui clôt la release — mais la ligne ne revient pas
    # dans la conversation. Et si le contrôle 3 bloque ensuite, la sortie passe
    # en code 2 et ce rappel est perdu ; il y a alors de toute façon un blocage
    # à traiter, ce qui borne le dommage.
    if [ "$failed" -eq 0 ]; then
      echo "Version ${version} : penser à D² (documentation fonctionnelle et technique), à EVENEMENTS.md et à /code-review."
    fi
  fi
fi

# --- Contrôle 3 : l'état de production se lit, il ne s'écrit pas de mémoire ---
#
# Chez `forge`, AVANCEMENT.md a annoncé CINQ FOIS une version « non poussée »
# qui l'était, et chacune des cinq notes de correction nomme la même cause :
# l'état de production écrit de mémoire au lieu d'être lu. Quatre notes n'ont
# pas fermé la classe ; ce contrôle-ci ne raconte rien, il lit.
#
# **Pourquoi le décompte ne peut pas décider.** `git rev-list --count` est
# rapporté plus bas, mais il ne peut pas *trancher* : au moment où ce script
# court, le commit qu'on écrit n'existe pas encore, si bien qu'à la clôture
# d'une version le décompte vaut ZÉRO alors que la version n'est pas publiée.
# Bloquer là-dessus serait faux à chaque clôture.
#
# **Aucun `git fetch`.** La référence de production est lue telle que ce dépôt
# la connaît : périmée, elle fait MANQUER un cas, jamais inventer un blocage.
#
# **Il lit la forme, pas le sens.** Une affirmation vivante est en gras —
# `**non poussée**`, `**en ligne**` — quand une rédaction citée vit entre
# guillemets français et sans gras. Chercher les marqueurs de gras évite de
# prendre une citation pour une affirmation, ET évite une classe de bogue à
# part : « « » et « » » sont multi-octets, et une classe négative dans un `sed`
# orienté octets ne les découpe pas où on croit.
if [ -f "$AVANCEMENT" ] && git rev-parse --verify --quiet "$PROD_REF" >/dev/null 2>&1; then
  courante=$(awk '/^- \*\*Version courante\*\*/{p=1;print;next} p&&/^- \*\*/{exit} p{print}' "$AVANCEMENT" 2>/dev/null)
  version_distante=$(lire_version_ref "$PROD_REF")
  avance=$(git rev-list --count "${PROD_REF}"..HEAD 2>/dev/null)

  if [ -n "$version" ] && [ -n "$version_distante" ] && [ -n "$courante" ]; then
    if [ "$version_distante" = "$version" ]; then
      # `-i` : une affirmation en tête de phrase — « **Non poussée**. » —
      # traversait une comparaison sensible à la casse sans un mot.
      if printf '%s' "$courante" | grep -qi -- '\*\*non pouss'; then
        echo "${project_dir}/${AVANCEMENT} annonce la version courante « non poussée », mais ${PROD_REF} porte déjà ${version}." >&2
        echo "Corriger la ligne, et y joindre une note datée." >&2
        failed=1
      fi
    elif printf '%s' "$courante" | grep -qiE -- '\*\*en ligne\*\*|\*\*puis poussée\*\*|\*\*poussée\*\*'; then
      echo "${project_dir}/${AVANCEMENT} annonce la version courante en ligne, mais ${PROD_REF} porte ${version_distante} et non ${version}." >&2
      echo "git rev-list --count ${PROD_REF}..HEAD rend ${avance:-?} : ce que la branche porte et que ${PROD_REF} n'a pas." >&2
      failed=1
    fi
  fi

  # Rapporté dès que le fichier bouge, qu'il y ait blocage ou non : ce qui a
  # manqué cinq fois n'est pas une garde, c'est une LECTURE, et la voici sous
  # les yeux de qui écrit la phrase. Sur stdout, pour la raison dite plus haut.
  if ! git diff --quiet HEAD -- "$AVANCEMENT" 2>/dev/null; then
    echo "${AVANCEMENT} modifié — état lu et non supposé : ${PROD_REF} porte ${version_distante:-?}, la branche est en avance de ${avance:-?} commit(s). Ces valeurs sont celles du dernier fetch, jamais du distant."
  fi
fi

# --- Contrôle 4 : les fichiers de suivi ont un budget, et une rotation ---
#
# **Mesuré chez `forge` le 2026-09-04, après vingt-deux versions** : le registre
# faisait 2,1 Mo pour 594 entrées, la médiane à 400 mots là où son gabarit en
# prévoit trois lignes ; `AVANCEMENT.md` 624 Ko, dont 1 950 lignes avant le
# premier titre ; `VERSIONS.md` 620 Ko, une section à 8 600 mots. La même
# version s'y racontait cinq fois, et la partie décisionnelle du registre — ses
# points ouverts — tenait en 90 lignes sur 34 000. Un fichier de suivi qu'on ne
# peut plus lire en entier n'est plus un fichier de suivi.
#
# La règle est dans `CLAUDE.md`, section « Règle de suivi ». Ce contrôle en
# tient la partie mesurable, parce qu'une règle de sobriété sans garde ne tient
# pas contre un rédacteur dont la pente est la prose — les 594 entrées le
# prouvent, le gabarit était écrit en tête du fichier depuis le premier jour.
#
# Quatre gardes, toutes en lignes **non vides** :
#   a. une entrée du registre datée du jour porte au plus 15 lignes sous son
#      titre — une ligne suffit quand il n'y a rien à signaler ;
#   b. `AVANCEMENT.md`, quand il est modifié, tient en 250 lignes ;
#   c. à la publication d'une version, sa section de `VERSIONS.md` tient en
#      40 lignes ;
#   d. à la publication d'une version, le registre a été **tourné** : ses
#      entrées sont parties dans `${ARCHIVES}/SECURITY-v<version>.md`, et il
#      n'en reste que l'entrée de clôture — trois au plus, pour laisser une
#      clôture se faire en deux ou trois commits ;
#   e. à la publication d'une version, `VERSIONS.md` ne porte que des sections
#      de **sa** mineure X.Y, et quand la mineure change, la précédente A.B a
#      été archivée dans `${ARCHIVES}/VERSIONS-vA.B.md` (ajoutée en v3.4.0).
#
# Les budgets ne portent que sur ce qui bouge : une section ancienne trop longue
# ne bloque rien, c'est la section neuve qui est tenue. Le banc rejoue les cinq
# gardes, à la borne et au-delà.
#
# Ces quatre nombres sont ceux de la MÉTHODE, pas ceux du projet : les relever
# revient à rouvrir la porte qu'ils ferment. Un budget dépassé se traite dans le
# fichier, pas ici.
budget_entree=15
budget_avancement=250
budget_section=40
budget_registre=3

non_vides() { grep -c '[^[:space:]]' "$1" 2>/dev/null || echo 0; }

if [ -f "$REGISTRY" ]; then
  # Longueur de chaque entrée du jour : lignes non vides entre son titre et le
  # titre suivant. awk sort « <n> <titre> » par entrée.
  trop_longue=$(awk -v today="$today" -v max="$budget_entree" '
    /^### /{ if (p && n > max) print n " " t; p = index($0, "### " today) == 1; t = $0; n = 0; next }
    p && /[^[:space:]]/ { n++ }
    END { if (p && n > max) print n " " t }' "$REGISTRY")
  if [ -n "$trop_longue" ]; then
    echo "Une entrée du jour dépasse le budget de ${budget_entree} lignes dans ${project_dir}/${REGISTRY} :" >&2
    printf '%s\n' "$trop_longue" | sed 's/^\([0-9]*\) /  \1 lignes — /' >&2
    echo "Le registre consigne un périmètre, des constats et un statut ; le raisonnement vit dans le plan daté ou dans EVENEMENTS.md." >&2
    failed=1
  fi
fi

if [ -f "$AVANCEMENT" ] && ! git diff --quiet HEAD -- "$AVANCEMENT" 2>/dev/null; then
  lignes_avancement=$(non_vides "$AVANCEMENT")
  if [ "$lignes_avancement" -gt "$budget_avancement" ]; then
    echo "${project_dir}/${AVANCEMENT} fait ${lignes_avancement} lignes non vides, au-delà du budget de ${budget_avancement}." >&2
    echo "Il ne porte que l'état courant, la prochaine action et les idées ouvertes ; l'historique est dans VERSIONS.md et dans git." >&2
    failed=1
  fi
fi

if [ -n "${version:-}" ] && [ -n "${previous:-}" ] && [ "$previous" != "$version" ]; then
  # Comparaison littérale et non par motif : passé par `-v`, un `\[` redevient un
  # crochet nu et la version se lit comme une classe de caractères.
  #
  # **La section s'arrête au premier titre `## `, et plus seulement à `## [`**
  # (v3.4.0). Depuis que `VERSIONS.md` ne garde que sa mineure, la X.Y.0 qu'on
  # publie y est souvent la seule section : elle aurait compté l'index des
  # archives — une ligne par mineure, sans fin — et le gabarit commenté du bas.
  lignes_section=$(awk -v titre="## [${version}]" 'index($0, titre) == 1 {p=1; next} p && /^## / {exit} p && /[^[:space:]]/ {n++} END {print n+0}' "$VERSIONS" 2>/dev/null)
  if [ "${lignes_section:-0}" -gt "$budget_section" ]; then
    echo "La section [${version}] de ${project_dir}/${VERSIONS} fait ${lignes_section} lignes non vides, au-delà du budget de ${budget_section}." >&2
    echo "Ajouté / Modifié / Corrigé en puces, les écarts datés ; le récit d'une version vit dans son plan." >&2
    failed=1
  fi

  archive="${ARCHIVES}/SECURITY-v${version}.md"
  if [ ! -f "$archive" ]; then
    echo "Publier ${version} demande d'avoir tourné le registre : ${project_dir}/${archive} n'existe pas." >&2
    echo "Déplacer les entrées de la version depuis ${REGISTRY} vers ce fichier, en ne gardant que l'entrée de clôture." >&2
    failed=1
  fi
  if [ -f "$REGISTRY" ]; then
    restantes=$(grep -c '^### [0-9]' "$REGISTRY")
    if [ "${restantes:-0}" -gt "$budget_registre" ]; then
      echo "${project_dir}/${REGISTRY} garde ${restantes} entrées datées après rotation, au-delà de ${budget_registre} : la rotation n'est pas faite." >&2
      failed=1
    fi
  fi

  # --- e. `VERSIONS.md` ne garde que la mineure publiée ---
  #
  # **Ajoutée en v3.4.0, sur une mesure faite chez `zeendoc_siret_sync`** : le
  # 2026-11-05, 923 lignes pour 39 sections. Le budget de 40 lignes borne la
  # section, jamais leur nombre : le fichier croît sans fin, seulement moins vite.
  #
  # **Par mineure, pas par version** : une corrective X.Y.Z ne se lit qu'à côté
  # de sa X.Y.0, et l'archive les garde ensemble. **Versionnée**, à l'inverse de
  # celle du registre : l'historique d'un produit est public, son registre de
  # sécurité ne l'est pas. Le `.gitignore` du kit ne vise que `SECURITY-*`.
  #
  # Un format de version qu'on ne lit pas — pas de `X.Y.Z` en tête — n'est pas
  # contrôlé : un commit manqué, jamais un blocage inventé.
  if [[ $version =~ ^([0-9]+\.[0-9]+)\.[0-9]+ ]]; then
    mineure=${BASH_REMATCH[1]}

    # Les titres `## [a.b.c]` d'une autre mineure. **Les commentaires HTML sont
    # sautés** : le gabarit du kit porte un `## [0.1.0]` d'exemple dans un
    # `<!-- … -->`, et il bloquerait toute publication. Comparaison littérale
    # par `index`, pour la raison donnée au budget de section ci-dessus ; le
    # point final empêche `1.1.` de reconnaître `1.10.0`.
    etrangeres=$(awk -v m="## [${mineure}." '
      /<!--/ { c = 1 }
      c { if (/-->/) c = 0; next }
      /^## \[[0-9]+\.[0-9]+\.[0-9]/ && index($0, m) != 1 { print }' "$VERSIONS" 2>/dev/null)
    if [ -n "$etrangeres" ]; then
      echo "Publier ${version} demande que ${project_dir}/${VERSIONS} ne garde que la mineure ${mineure}. Y restent :" >&2
      printf '%s\n' "$etrangeres" | head -n 5 | sed 's/^/  /' >&2
      echo "Déplacer chaque mineure A.B, correctives comprises et sans les réécrire, vers ${ARCHIVES}/VERSIONS-vA.B.md, puis tenir l'index des archives en bas de ${VERSIONS}." >&2
      failed=1
    fi

    # **Une condition, deux messages**, pour la raison donnée à la brique T : un
    # `if` sur l'absence puis un `elif` sur la section se recouvriraient — un
    # `grep` sur un fichier absent échoue aussi —, et muter le premier ne ferait
    # rien rougir. Exiger la section de `previous`, et pas seulement le fichier,
    # écarte une archive vide posée pour faire taire la garde.
    if [[ $previous =~ ^([0-9]+\.[0-9]+)\.[0-9]+ ]] && [ "${BASH_REMATCH[1]}" != "$mineure" ]; then
      mineure_close=${BASH_REMATCH[1]}
      archive_versions="${ARCHIVES}/VERSIONS-v${mineure_close}.md"
      if ! grep -q "^## \[${previous//./\\.}\]" "$archive_versions" 2>/dev/null; then
        if [ ! -f "$archive_versions" ]; then
          echo "Publier ${version} ouvre la mineure ${mineure} : ${project_dir}/${archive_versions} n'existe pas." >&2
        else
          echo "${project_dir}/${archive_versions} ne porte pas la section [${previous}], la dernière publiée de la mineure ${mineure_close}." >&2
        fi
        echo "Y déplacer les sections ${mineure_close}.x de ${VERSIONS}, telles quelles." >&2
        failed=1
      fi
    fi
  fi
fi


[ "$failed" -eq 1 ] && exit 2
exit 0
