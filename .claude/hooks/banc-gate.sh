#!/usr/bin/env bash
# ============================================================================
# Banc du garde-fou CAP4 — version generique.
#
#   banc-gate.sh <chemin/vers/commit-gate.sh>
#
# Rend 0 si tout est vert, 1 sinon. Aucun depot reel n'est touche : chaque
# scenario a son propre `git init` sous un repertoire temporaire, efface a la
# sortie. Le hook y court comme en vrai — payload JSON sur stdin, code 2 pour
# un blocage.
#
# **Il est ne d'un blocage a tort, et c'est ce qui le motive.** Chez `forge`, le
# controle 1 a bloque deux fois le 2026-08-19 sur des commandes qui ne creaient
# aucun commit, et le defaut avait vecu un jour entier : rien ne l'exercait. Un
# garde-fou qui decide d'un blocage est du code de decision comme un autre.
#
# **Un banc vert ne prouve rien tant qu'il n'a pas rougi.** Apres toute
# modification du hook, muter UNE garde — remplacer sa condition par
# `if false; then` — doit faire rougir UNE assertion, et elle seule.
#
# Les scenarios 1 a 11 sont GENERIQUES : ils n'exercent que le controle 1, le
# filtre de commande et le fichier d'etat. Les scenarios 12 a 17 exercent le
# controle 2, donc la configuration du projet : les relire si le bloc
# « A ADAPTER » du hook a ete touche. Les scenarios 18 a 23 exercent le
# controle 4 — les budgets des fichiers de suivi et la rotation du registre —
# et redeviennent generiques, sauf les trois qui publient une version. Les
# scenarios 28 a 32 exercent la garde e du controle 4 — l'archive de
# VERSIONS.md par mineure — et publient tous une version.
# ============================================================================
set -uo pipefail

HOOK=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
BASE=$(mktemp -d)
TODAY=$(date +%F)
rouges=0

# Le hook, sur une commande donnee. Rend 0 (laisse passer) ou 2 (bloque).
passe() {
  printf '{"tool_name":"Bash","tool_input":{"command":"%s"}}' "$1" \
    | bash "$HOOK" >/dev/null 2>&1
  echo $?
}

# Idem, mais avec une variante du hook (config differente).
passe_avec() {
  printf '{"tool_name":"Bash","tool_input":{"command":"%s"}}' "$2" \
    | bash "$1" >/dev/null 2>&1
  echo $?
}

entree() { printf '\n### %s — entree %s\n\ncorps\n' "$TODAY" "$1" >> docs/SECURITY.md; }
commit() { git commit -q --allow-empty -m "c$1"; }

neuf() {
  d="$BASE/$1"; mkdir -p "$d/docs"; cd "$d" || exit 1
  git init -q . 2>/dev/null
  git config user.email b@b; git config user.name B; git config commit.gpgsign false
  printf '# registre\n' > docs/SECURITY.md
  entree 0
  git add -A 2>/dev/null; git commit -q -m init 2>/dev/null
}

# Depot avec les fichiers de version a 1.0.0, commites. Le scenario n'a plus
# qu'a bumper ce qu'il veut eprouver.
#
# **L'archive du registre y est posee d'avance**, parce que tous ces scenarios
# bumpent vers 1.1.0 et que le controle 4 exige la rotation a la publication :
# sans elle, chacun bloquerait pour DEUX raisons a la fois, et une assertion qui
# a deux causes ne mesure plus la garde qu'elle nomme. **Celle de VERSIONS.md
# aussi**, depuis la v3.4.0 et pour la meme raison : 1.0.0 -> 1.1.0 change de
# mineure, et la garde e exige alors l'archive de la 1.0.
#
# L'archive de VERSIONS.md d'une mineure, portant la section de sa derniere
# version publiee — ce que la garde e exige quand la mineure change.
archive_versions() {
  mkdir -p docs/archive
  printf '# Versions %s\n\n## [%s] — 2020-01-01\n\n- T — n/a — banc.\n' "$1" "$2" > "docs/archive/VERSIONS-v$1.md"
}

neuf_version() {
  neuf "$1"
  printf '{"version":"1.0.0"}\n' > package.json
  printf '{"version":"1.0.0","packages":{"":{"version":"1.0.0"}}}\n' > package-lock.json
  printf '# Versions\n' > docs/VERSIONS.md
  printf -- '- **Version courante** : 1.0.0\n' > docs/AVANCEMENT.md
  git add -A 2>/dev/null; git commit -q -m v1 2>/dev/null
  mkdir -p docs/archive
  printf '# archive\n\n### 2020-01-01 — ancienne\n\ncorps\n' > docs/archive/SECURITY-v1.1.0.md
  archive_versions 1.0 1.0.0
  entree v
}

# Consomme la tolerance d'initialisation — le premier commit qui suit la pose
# du plancher est libre, par construction. Les scenarios qui mesurent la REGLE
# doivent donc chauffer d'abord ; ceux qui mesurent la TOLERANCE ne le font pas.
chauffer() { entree chauffe; passe "git commit -m chauffe" >/dev/null; commit chauffe; }

verdict() {
  if [ "$2" = "$3" ]; then printf '  vert   %s\n' "$1"
  else printf '  ROUGE  %s (attendu %s, obtenu %s)\n' "$1" "$2" "$3"; rouges=$((rouges+1)); fi
}

echo "== banc du garde-fou : $HOOK"

# ---------------------------------------------------------------------------
# Controle 1, filtre de commande, fichier d'etat — generique.
# ---------------------------------------------------------------------------

# 1. Le bon ordre : entree ecrite, commit, puis une commande git qui ne commite pas.
neuf bon-ordre; chauffer
entree 1
a=$(passe "git commit -m x"); commit 1
b=$(passe "git merge --ff-only autre")
verdict "bon ordre : le commit est autorise"                    0 "$a"
verdict "bon ordre : la commande git suivante passe"            0 "$b"

# 2. Le mauvais ordre : commit sans entree.
neuf mauvais-ordre; chauffer
passe "git commit -m x" >/dev/null; commit 1
b=$(passe "git commit -m y")
verdict "mauvais ordre : le commit sans revue est refuse"       2 "$b"

# 3. Cadence disciplinee, trois tours.
neuf cadence; chauffer
r=0
for i in 1 2 3; do entree "$i"; c=$(passe "git commit -m x"); [ "$c" = 0 ] || r=$c; commit "$i"; done
verdict "cadence disciplinee : aucun tour refuse"               0 "$r"

# 4. Deux commits pour une entree.
neuf deux-commits; chauffer
entree 1
passe "git commit -m x" >/dev/null; commit 1
passe "git commit -m y" >/dev/null; commit 2
b=$(passe "git commit -m z")
verdict "deux commits pour une revue : refuse"                  2 "$b"

# 5. Avance rapide : aucun commit cree, donc rien a devoir. C'est le cas exact
#    qui a bloque a tort chez `forge`.
neuf ff; chauffer
entree 1; passe "git commit -m x" >/dev/null; commit 1
a=$(passe "git merge --ff-only b"); b=$(passe "git merge --ff-only b")
verdict "avance rapide sans commit : passe"                     0 "$a"
verdict "avance rapide, deux fois de suite : passe"             0 "$b"

# 6. Registre absent.
neuf absent; rm -f docs/SECURITY.md
verdict "registre absent : refuse"                              2 "$(passe 'git commit -m x')"

# 7. Aucune entree du jour.
neuf sans-jour
printf '# registre\n\n### 2020-01-01 — vieille\n\ncorps\n' > docs/SECURITY.md
verdict "aucune entree du jour : refuse"                        2 "$(passe 'git commit -m x')"

# 8. Commande ordinaire : jamais evaluee. Le hook court devant CHAQUE commande,
#    et un faux blocage la-dessus arreterait tout.
neuf ordinaire; rm -f docs/SECURITY.md
verdict "commande ordinaire : passe malgre le registre absent"  0 "$(passe 'ls -la')"

# 8bis. Les gestes de recuperation ne creent aucun commit — ajoute le 2026-09-06
#    sur un faux positif mesure chez `forge` : le filtre ne lisait que le verbe,
#    si bien que `git rebase --abort` y entrait comme une creation de commit. Le
#    hook bloquait donc la commande qui sort d'un rebase rate, c'est-a-dire une
#    recuperation et non une ecriture.
#
#    **Le registre est absent, comme au scenario 8 ci-dessus**, et c'est ce qui
#    donne son sens aux quatre premieres assertions : si le hook evaluait la
#    commande, il bloquerait a coup sur faute de revue. Un `passe` ne peut donc
#    venir que du filtre, jamais d'un controle satisfait par ailleurs.
neuf recuperation; rm -f docs/SECURITY.md
verdict "rebase --abort : passe"                                0 "$(passe 'git rebase --abort')"
verdict "merge --abort : passe"                                 0 "$(passe 'git merge --abort')"
verdict "cherry-pick --quit : passe"                            0 "$(passe 'git cherry-pick --quit')"
verdict "am --skip : passe"                                     0 "$(passe 'git am --skip')"
# Le seul de la famille qui cree reellement un commit : il reste evalue.
verdict "rebase --continue : refuse, il cree un commit"         2 "$(passe 'git rebase --continue')"
# La dispense s'eteint des qu'un `git commit` figure dans la commande, sans quoi
# elle s'acheterait avec un `--abort` pose devant.
verdict "recuperation puis commit : refuse quand meme"          2 "$(passe 'git rebase --abort && git commit -m x')"

# 9. La tolerance d'initialisation vaut EXACTEMENT un commit.
neuf tolerance
passe "git commit -m x" >/dev/null; commit 1
a=$(passe "git commit -m y"); commit 2
b=$(passe "git commit -m z")
verdict "tolerance : le premier commit apres la pose est libre" 0 "$a"
verdict "tolerance : le second ne l'est pas"                    2 "$b"

# 10. Un lot d'entrees reverse n'achete qu'un commit, jamais autant que
#     d'entrees. Le reversement d'un worktree est le seul geste qui fasse
#     monter le registre sans commit local.
neuf cliquet; chauffer
for i in 1 2 3 4 5; do entree "lot$i"; done
passe "git commit -m x" >/dev/null; commit 1
a=$(passe "git commit -m y"); commit 2
b=$(passe "git commit -m z")
verdict "cliquet : cinq entrees reversees achetent un commit"   0 "$a"
verdict "cliquet : et pas deux"                                 2 "$b"

# 11. Un fichier d'etat illisible vaut absence : ni bruit, ni garde
#     silencieusement eteinte. La valeur forgee ici n'est PAS executee —
#     `read` ne substitue rien —, et le banc le VERIFIE au lieu de le supposer.
neuf etat-corrompu; chauffer
etat=$(git rev-parse --git-path commit-gate-state)
temoin="$BASE/preuve-injection"
rm -f "$temoin"
printf 'v2 $(touch %s) 0 0\n' "$temoin" > "$etat"
bruit=$(printf '{"tool_name":"Bash","tool_input":{"command":"git commit -m x"}}' \
  | bash "$HOOK" 2>&1 >/dev/null | grep -c 'integer expected')
existe=non; [ -f "$temoin" ] && existe=oui
verdict "etat corrompu : aucune execution de la valeur forgee"  non "$existe"
verdict "etat corrompu : aucun bruit d'expression"              0 "$bruit"

# 11bis. Le depot de la COMMANDE, pas celui de la session — ajoute le
#    2026-11-05 sur une mesure faite chez `zeendoc_siret_sync` : des worktrees
#    committes depuis une session ouverte sur `main` n'avaient jamais ete
#    controles, faute que le hook suive `git -C` ou voie le `cd`.
#
#    **La session est d'abord mise en dette** — un commit sans revue apres la
#    chauffe —, et c'est ce qui rend la premiere assertion discriminante :
#    evaluee contre la session, elle serait refusee ; evaluee contre le
#    worktree, neuf, elle passe par la tolerance d'initialisation. *Ecrite sans
#    cette dette, elle restait verte sur le hook de la v3.2.0 : mesure le
#    2026-11-05, en passant le banc neuf sur l'ancien hook.* L'entree qui suit
#    solde la dette : un refus ne peut plus venir que de la garde du dossier.
neuf session-wt; chauffer; commit dette
git worktree add -q "$BASE/wt" 2>/dev/null
a=$(passe "git -C $BASE/wt commit -m x")
etat_wt=non; (cd "$BASE/wt" && [ -f "$(git rev-parse --git-path commit-gate-state)" ]) && etat_wt=oui
entree 1
verdict "git -C worktree : c'est le worktree qui est evalue"    0 "$a"
verdict "git -C worktree : son fichier d'etat est pose"         oui "$etat_wt"
verdict "cd vers un autre depot puis commit : refuse"           2 "$(passe "cd $BASE/wt && git commit -m x")"
verdict "Set-Location vers un autre depot : refuse"             2 "$(passe "Set-Location $BASE/wt; git commit -m x")"
verdict "cd vers le depot de la session : passe"                0 "$(passe "cd $BASE/session-wt && git commit -m x")"
# `-c` minuscule est une option de configuration, jamais un changement de
# dossier : la garde du `cd` est insensible a la casse, celle du `-C` non.
verdict "git -c cle=valeur commit : passe"                      0 "$(passe 'git -c user.name=x commit -m x')"

# ---------------------------------------------------------------------------
# Controle 2 — depend de la configuration du projet.
#
# Ces scenarios supposent la config par defaut du kit :
#   VERSION_FILE="package.json"  /  VERSION_MIRRORS=()  /  AVANCEMENT exige.
# Si le bloc « A ADAPTER » du hook a change, adapter `neuf_version` et les
# attentes ci-dessous.
# ---------------------------------------------------------------------------

# 12. Bump de l'autorite sans section VERSIONS.md.
neuf_version sans-section
printf '{"version":"1.1.0"}\n' > package.json
printf -- '- **Version courante** : 1.1.0\n' > docs/AVANCEMENT.md
verdict "bump sans section VERSIONS.md : refuse"                2 "$(passe 'git commit -m x')"

# 13. AVANCEMENT.md muet sur la version publiee (brique A d'AVEC).
neuf_version avancement-muet
printf '{"version":"1.1.0"}\n' > package.json
printf '# Versions\n\n## [1.1.0]\n\n- T — vitest : 12 tests, 0 echec, %s.\n' "$TODAY" > docs/VERSIONS.md
verdict "AVANCEMENT.md muet sur la version : refuse"            2 "$(passe 'git commit -m x')"

# 14. Tout est aligne : le bump passe.
neuf_version aligne
printf '{"version":"1.1.0"}\n' > package.json
printf '# Versions\n\n## [1.1.0]\n\n- T — vitest : 12 tests, 0 echec, %s.\n' "$TODAY" > docs/VERSIONS.md
printf -- '- **Version courante** : 1.1.0\n' > docs/AVANCEMENT.md
verdict "bump coherent : passe"                                 0 "$(passe 'git commit -m x')"

# 15. Version INCHANGEE alors que le fichier a bouge par ailleurs : le controle
#     compare des valeurs, pas des noms de fichiers. Un `npm install` modifie
#     package.json sans publier quoi que ce soit.
neuf_version inchangee
printf '{"version":"1.0.0","dependencies":{"x":"1"}}\n' > package.json
verdict "autorite modifiee sans bump : passe"                   0 "$(passe 'git commit -m x')"

# 16-17. Les REFLETS. La config par defaut n'en declare aucun : le banc forge
#     une variante du hook avec `VERSION_MIRRORS=("package-lock.json")` pour
#     eprouver la machinerie generique, y compris la seconde version que porte
#     un package-lock (packages[""]), celle qu'une edition a la main oublie.
variante="$BASE/hook-mirrors.sh"
sed 's|^VERSION_MIRRORS=()|VERSION_MIRRORS=("package-lock.json")|' "$HOOK" > "$variante"

neuf_version reflet-decale
printf '{"version":"1.1.0"}\n' > package.json
printf '{"version":"1.0.0","packages":{"":{"version":"1.0.0"}}}\n' > package-lock.json
printf '# Versions\n\n## [1.1.0]\n\n- T — vitest : 12 tests, 0 echec, %s.\n' "$TODAY" > docs/VERSIONS.md
printf -- '- **Version courante** : 1.1.0\n' > docs/AVANCEMENT.md
verdict "reflet en retard sur l'autorite : refuse"              2 "$(passe_avec "$variante" 'git commit -m x')"

neuf_version reflet-partiel
printf '{"version":"1.1.0"}\n' > package.json
printf '{"version":"1.1.0","packages":{"":{"version":"1.0.0"}}}\n' > package-lock.json
printf '# Versions\n\n## [1.1.0]\n\n- T — vitest : 12 tests, 0 echec, %s.\n' "$TODAY" > docs/VERSIONS.md
printf -- '- **Version courante** : 1.1.0\n' > docs/AVANCEMENT.md
verdict "reflet a moitie bumpe (packages[\"\"] oublie) : refuse" 2 "$(passe_avec "$variante" 'git commit -m x')"

# 24-27. La brique T. La section de la version doit porter une ligne `T —` qui
#     ne s'arrete pas la : soit une mesure, soit un n/a MOTIVE. Le n/a nu est
#     refuse parce qu'un « non concerne » sans raison ne prouve pas qu'on y a
#     pense.
#
#     **Le scenario 12 (section absente) doit garder UNE seule cause** : la
#     garde ne court que si la section existe. S'il rougissait ici aussi, son
#     assertion ne mesurerait plus la garde qu'elle nomme.
neuf_version t-presente
printf '{"version":"1.1.0"}\n' > package.json
printf '# Versions\n\n## [1.1.0]\n\n- T — vitest : 12 tests, 0 echec, %s.\n' "$TODAY" > docs/VERSIONS.md
printf -- '- **Version courante** : 1.1.0\n' > docs/AVANCEMENT.md
verdict "T : ligne presente et renseignee, passe"               0 "$(passe 'git commit -m x')"

neuf_version t-absente
printf '{"version":"1.1.0"}\n' > package.json
printf '# Versions\n\n## [1.1.0]\n\n- Ajoute : des trucs.\n' > docs/VERSIONS.md
printf -- '- **Version courante** : 1.1.0\n' > docs/AVANCEMENT.md
verdict "T : aucune ligne T dans la section, refuse"            2 "$(passe 'git commit -m x')"

neuf_version t-na-motive
printf '{"version":"1.1.0"}\n' > package.json
printf '# Versions\n\n## [1.1.0]\n\n- T — n/a — diff sans code.\n' > docs/VERSIONS.md
printf -- '- **Version courante** : 1.1.0\n' > docs/AVANCEMENT.md
verdict "T : n/a motive, passe"                                 0 "$(passe 'git commit -m x')"

neuf_version t-na-nu
printf '{"version":"1.1.0"}\n' > package.json
printf '# Versions\n\n## [1.1.0]\n\n- T — n/a\n' > docs/VERSIONS.md
printf -- '- **Version courante** : 1.1.0\n' > docs/AVANCEMENT.md
verdict "T : n/a sans motif, refuse"                            2 "$(passe 'git commit -m x')"

# ---------------------------------------------------------------------------
# Controle 4 — les budgets des fichiers de suivi, et la rotation du registre.
#
# Ces scenarios sont GENERIQUES : les budgets sont ceux de la methode, pas ceux
# du projet. Seuls ceux qui publient une version (20 a 22) supposent la config
# par defaut — autorite `package.json`, version exigee dans AVANCEMENT.md.
# ---------------------------------------------------------------------------

# Une entree de registre de N lignes non vides sous son titre.
entree_longue() {
  printf '\n### %s — entree longue\n\n' "$TODAY" >> docs/SECURITY.md
  for i in $(seq 1 "$1"); do printf 'ligne %s\n' "$i" >> docs/SECURITY.md; done
}
# Un fichier de N lignes non vides.
lignes() { : > "$1"; for i in $(seq 1 "$2"); do printf 'ligne %s\n' "$i" >> "$1"; done; }

# 18. Une entree du jour trop longue est refusee ; a la borne, elle passe.
neuf entree-longue; chauffer
entree_longue 16
verdict "budget SECURITY : 16 lignes sous le titre, refuse"     2 "$(passe 'git commit -m x')"
neuf entree-borne; chauffer
entree_longue 15
verdict "budget SECURITY : 15 lignes sous le titre, passe"      0 "$(passe 'git commit -m x')"

# 19. AVANCEMENT.md modifie au-dela de son budget est refuse ; a la borne, il
#     passe. Le fichier doit exister dans HEAD : un fichier non suivi n'est pas
#     « modifie », et le budget ne porte que sur ce qui bouge.
neuf avancement-long
lignes docs/AVANCEMENT.md 10; git add -A 2>/dev/null; git commit -q -m avancement 2>/dev/null; chauffer
lignes docs/AVANCEMENT.md 251; entree 1
verdict "budget AVANCEMENT : 251 lignes, refuse"                2 "$(passe 'git commit -m x')"
lignes docs/AVANCEMENT.md 250
verdict "budget AVANCEMENT : 250 lignes, passe"                 0 "$(passe 'git commit -m x')"

# Un depot pret a publier une version : package.json en 1.0.0 dans HEAD, puis
# 1.1.0 sur le disque, section [1.1.0] de N lignes dans VERSIONS.md, AVANCEMENT
# qui la mentionne (controle 2), archive du registre presente, registre reduit a
# l'entree de cloture.
pret_a_publier() {
  neuf "$1"
  printf '{"name":"x","version":"1.0.0"}\n' > package.json
  git add -A 2>/dev/null; git commit -q -m paquet 2>/dev/null; chauffer
  printf '{"name":"x","version":"1.1.0"}\n' > package.json
  { printf '# versions\n\n## [1.1.0] — %s\n\n' "$TODAY"; printf -- '- T — vitest : 12 tests, 0 echec, %s.\n' "$TODAY"; for i in $(seq 2 "$2"); do printf -- '- ligne %s\n' "$i"; done; } > docs/VERSIONS.md
  printf -- '- **Version courante** : 1.1.0\n' > docs/AVANCEMENT.md
  mkdir -p docs/archive; printf '# archive\n\n### 2020-01-01 — ancienne\n\ncorps\n' > docs/archive/SECURITY-v1.1.0.md
  archive_versions 1.0 1.0.0
  printf '# registre\n' > docs/SECURITY.md; entree cloture
}

# 20. Une section de version trop longue est refusee ; a la borne, elle passe.
#     Le second cas eprouve aussi le solde : le registre vient d'etre tourne, et
#     seules les entrees archivees le sauvent du controle 1.
pret_a_publier versions-longue 41
verdict "budget VERSIONS : section de 41 lignes, refuse"        2 "$(passe 'git commit -m x')"
pret_a_publier versions-borne 40
verdict "budget VERSIONS : section de 40 lignes, passe"         0 "$(passe 'git commit -m x')"

# 21. Publier sans avoir archive le registre de la version est refuse. L'entree
#     supplementaire tient le solde du controle 1, pour que le refus ne puisse
#     venir que de la rotation manquante.
pret_a_publier sans-archive 5; rm -f docs/archive/SECURITY-v1.1.0.md; entree appoint
verdict "rotation : archive de la version absente, refuse"       2 "$(passe 'git commit -m x')"

# 22. Publier avec un registre non tourne — plus de trois entrees datees — est
#     refuse.
pret_a_publier registre-plein 5
for i in 1 2 3; do entree "reste$i"; done
verdict "rotation : quatre entrees datees au registre, refuse"   2 "$(passe 'git commit -m x')"

# 23. Les entrees archivees comptent dans le solde : tourner le registre ne fait
#     pas croire a un commit sans revue. Sans cette garde, la rotation ferait
#     tomber le solde et bloquerait a tort le commit suivant.
neuf archive-comptee; chauffer
for i in 1 2 3; do entree "v$i"; passe "git commit -m x" >/dev/null; commit "$i"; done
mkdir -p docs/archive
awk '/^### /{n++} n>=2 && n<=4' docs/SECURITY.md > docs/archive/SECURITY-v0.md
awk '/^### /{n++} !(n>=2 && n<=4)' docs/SECURITY.md > docs/SECURITY.tmp && mv docs/SECURITY.tmp docs/SECURITY.md
entree apres-rotation
verdict "rotation : les entrees archivees comptent au solde"     0 "$(passe 'git commit -m x')"

# 28-32. La garde e — VERSIONS.md ne garde que la mineure publiee, et la
#     mineure close est archivee. Ajoutee en v3.4.0. `pret_a_publier` pose deja
#     l'archive de la 1.0 : chaque scenario retire ou ajoute UNE chose, pour que
#     le refus ne puisse venir que de ce qu'il nomme.
#
#     **Muter la seconde condition fait rougir 30 ET 31**, et c'est voulu : une
#     condition, deux messages, comme la brique T — l'absence et la section
#     manquante sont deux scenarios d'une meme garde.
pret_a_publier versions-autre-mineure 5
printf '\n## [1.0.0] — 2020-01-01\n\n- T — n/a — banc.\n' >> docs/VERSIONS.md
verdict "VERSIONS : une section d'une autre mineure reste, refuse"  2 "$(passe 'git commit -m x')"

pret_a_publier versions-commentaire 5
printf '\n<!-- Gabarit :\n\n## [0.1.0] — AAAA-MM-JJ\n-->\n' >> docs/VERSIONS.md
verdict "VERSIONS : le gabarit en commentaire est ignore, passe"    0 "$(passe 'git commit -m x')"

pret_a_publier versions-sans-archive 5; rm -f docs/archive/VERSIONS-v1.0.md
verdict "VERSIONS : archive de la mineure close absente, refuse"    2 "$(passe 'git commit -m x')"

pret_a_publier versions-archive-vide 5; printf '# Versions 1.0\n' > docs/archive/VERSIONS-v1.0.md
verdict "VERSIONS : archive sans la section [1.0.0], refuse"        2 "$(passe 'git commit -m x')"

# 32. Une corrective reste dans sa mineure : la [1.1.0] voisine est permise, et
#     aucune archive n'est demandee — celle de la 1.0 est retiree pour le prouver.
#     La 1.1.0 est d'abord commitee, pour que HEAD la porte.
pret_a_publier versions-corrective 5
git add -A 2>/dev/null; git commit -q -m v110 2>/dev/null
rm -f docs/archive/VERSIONS-v1.0.md
printf '{"name":"x","version":"1.1.1"}\n' > package.json
{ printf '# versions\n\n## [1.1.1] — %s\n\n- T — n/a — banc.\n\n' "$TODAY"; printf '## [1.1.0] — 2020-01-01\n\n- T — n/a — banc.\n'; } > docs/VERSIONS.md
printf -- '- **Version courante** : 1.1.1\n' > docs/AVANCEMENT.md
printf '# archive\n\n### 2020-01-01 — ancienne\n\ncorps\n' > docs/archive/SECURITY-v1.1.1.md
printf '# registre\n' > docs/SECURITY.md; entree cloture-111; entree appoint
verdict "VERSIONS : corrective, sa mineure reste entiere, passe"    0 "$(passe 'git commit -m x')"

# 33. Une section a la borne, suivie de l'index des archives : l'index ne compte
#     pas dans son budget. La section s'arrete au premier titre `## `, plus
#     seulement a `## [` — sans quoi la X.Y.0, seule de sa mineure, porterait
#     l'index a son compte et se verrait refusee pour une ligne de plus.
pret_a_publier versions-index 40
printf '\n## Versions precedentes\n\n- [1.0](archive/VERSIONS-v1.0.md) — 1.0.0.\n' >> docs/VERSIONS.md
verdict "VERSIONS : l'index ne compte pas dans la section, passe"   0 "$(passe 'git commit -m x')"

cd /tmp && rm -rf "$BASE"
echo "== rouges : $rouges"
exit $((rouges > 0))
