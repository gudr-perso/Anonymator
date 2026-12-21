# Initialisation de la méthode et bootstrap du projet

> **Document versionné, et document d'exploitation.** Il explique ce que les garde-fous
> contrôlent et pourquoi ; il ne les recopie pas. Depuis que `.claude/hooks/` est versionné, les
> scripts arrivent par le clone et leur source ne vit qu'à cet endroit — *un fait, un
> propriétaire*. Ce qui manque encore à un clone frais est le **registre de sécurité**, gitignoré
> par construction, et ce fichier dit comment le recréer.
>
> Il sert deux fois : **initialiser** la méthode sur ce projet (une fois), et la **reprendre** sur
> une nouvelle machine (à chaque clone).
>
> Repris du kit CAP⁴ **v3.11.0** (plugin `cap4`) le 2026-12-21, installé sur un projet existant.
> **Écarts au kit**, tous dans `commit-gate.sh` ou autour :
> - les archives (`SECURITY-v*.md`, `VERSIONS-vA.B.md`) vivent dans **`docs/archives/`**, le dossier
>   d'archives déjà en usage, et non `docs/archive/` : partout où ce document écrit
>   `docs/archive/`, lire `docs/archives/` ;
> - **`lire_versions` est réécrite** (projet Python, §11) : elle choisit le format à l'extension
>   (`.toml`, `.py`, JSON par défaut) via `lire_versions_flux`, que `lire_version_ref` réutilise. Le
>   corps du hook diffère donc du kit : la fiche de mise à jour le dira « modifié localement »
>   (`LOCAL`), et la greffe se fait à la main, en reportant ces deux fonctions ;
> - un second banc, `.claude/hooks/banc-config-anonymator.sh`, éprouve la config du projet ; le
>   banc du kit se passe sur une copie du hook remise aux valeurs par défaut (§9).

---

## 1. La méthode en une page

**CAP⁴** — quatre briques, dans cet ordre : **cadrer** (BSP) → **mémoriser** (AVEC) →
**documenter** (D²) → **vérifier** (TRS).

| Brique | Ce qu'elle porte | Où ça vit |
|---|---|---|
| **B**SP | Le cadrage : brainstorming, spécification, plan. Documents **datés**, jamais retouchés. | `docs/superpowers/specs/` et `plans/` |
| **A**VEC | La mémoire de travail : trois fichiers vivants + le chef d'orchestre | `docs/AVANCEMENT.md`, `docs/VERSIONS.md`, `docs/EVENEMENTS.md`, `CLAUDE.md` |
| **D**² | Les deux documentations de référence, synchronisées à chaque version | `docs/documentation-fonctionnelle.md`, `docs/documentation-technique.md` |
| **T**R**S** | Tests à **chaque publication**, revue de code à **chaque release**, sécurité à **chaque commit** | la ligne `T —` de `docs/VERSIONS.md`, `/code-review`, `docs/SECURITY.md` (non versionné) |

Le détail des trois fichiers AVEC et des routines est dans `CLAUDE.md`. Ce fichier-ci ne porte que
**l'outillage** : ce qui rend la méthode mécanique au lieu de la laisser à la bonne volonté.

**Le principe qui gouverne tout le reste** : un hook n'impose que des conditions **mécaniques** — un
fichier existe, deux nombres s'accordent, une section est présente. Les jugements — « ce bug est-il
non trivial ? », « cette doc est-elle impactée ? » — restent des routines de `CLAUDE.md`, au mieux
rappelées. Un garde-fou qui prétend juger finit par bloquer à tort, et **un garde-fou qui bloque à
tort finit par se contourner**, ce qui est pire qu'un garde-fou qui laisse passer.

---

## 2. Ce qui arrive par le clone

`CLAUDE.md`, `.gitignore`, `.gitattributes`, tout `docs/` **sauf `SECURITY.md` et
`docs/archive/SECURITY-*.md`**, `.claude/hooks/` et `.claude/settings.json`, le code.

## 3. Ce qu'il faut recréer

| Fichier | Source | Geste |
|---|---|---|
| `docs/SECURITY.md` | **§5** | Le gabarit du kit, **puis écrire sa grille** |
| L'approbation du hook | — | `/hooks` dans Claude Code |

> *Cette section a raconté deux erreurs successives, et la seconde vient de la correction de la
> première. Chez `forge`, elle a d'abord pointé vers le **plan** de la tâche d'origine — un document
> **daté**, qu'on ne retouche pas, si bien qu'un contrôle ajouté un mois plus tard n'y a jamais été
> reporté. La correction du 2026-08-18 a déplacé la source **ici**, dans un document d'exploitation
> qui a le droit de suivre le script, avec un `diff` d'extraction pour mesurer la dérive. Ça n'a pas
> suffi : mesuré le 2026-09-05, la copie portée par ce fichier « comme seule source » avait
> **270 lignes d'écart** avec le hook réel, parce que le `diff` est une routine et qu'une routine
> tenue à la main ne l'est pas. La vraie correction est structurelle : `.claude/hooks/` entre dans
> le dépôt, et il n'y a plus qu'une copie à tenir.*

---

## 4. Initialiser le projet, pas à pas

### 4.1 Dépôt

    git init
    git add -A
    git commit -m "chore: socle documentaire (méthode CAP⁴)"

**Le `.gitignore` d'abord, et vérifié avant le premier commit** — un registre de sécurité poussé par
erreur ne se dépousse pas, et un garde-fou qui n'arrive pas par le clone ne garde rien. Les deux
sens se vérifient :

    git check-ignore docs/SECURITY.md docs/archive/SECURITY-v0.0.0.md   # doit renvoyer LES DEUX
    git check-ignore .claude/hooks/commit-gate.sh .claude/settings.json # ne doit RIEN renvoyer
    git check-ignore docs/archive/VERSIONS-v0.0.md                      # ne doit RIEN renvoyer

**Et un `.gitattributes`**, depuis que les hooks sont versionnés : sous Windows avec
`core.autocrlf=true`, un `.sh` extrait en CRLF échoue sur `\r: command not found`, et le message ne
dit pas d'où vient le `\r`. Le fragment est dans `templates/gitattributes` du kit.

### 4.2 Dépendances

Python 3.14 (Windows : `py -3.14 -m venv .venv`), puis
`.venv/Scripts/python -m pip install -r requirements.txt -c constraints.txt`, puis le correctif
OpenCV décrit dans les pièges de `CLAUDE.md`. `node` est requis par le garde-fou (lecture du
payload JSON) : sans lui, il bloque tout commit.

**Sous PowerShell**, si la stratégie d'exécution interdit les `.ps1`, `npx` et `npm` échouent en
« Impossible de charger le fichier …\npx.ps1 » (`UnauthorizedAccess`). Écrire `npx.cmd` et
`npm.cmd` — la variante `.cmd` s'exécute sans restriction. `npx.exe` n'existe pas.

### 4.3 Les fichiers AVEC

Trois fichiers dans `docs/`, versionnés donc présents après un clone ; à l'initialisation, les
créer depuis les gabarits du kit.

**Le format du premier paragraphe d'`AVANCEMENT.md` n'est pas décoratif** : le contrôle 3 lit le
bloc qui commence par `- **Version courante**` et s'arrête à la puce `- **` suivante. Les
affirmations d'état de production s'y écrivent **en gras**, une rédaction citée entre guillemets
français et sans gras.

**`VERSIONS.md`** : le garde-fou cherche la ligne `## [X.Y.Z]` exactement. Il ne porte que la
mineure en cours ; les précédentes vivent dans `docs/archive/VERSIONS-vX.Y.md`, **versionnées**, et
l'index en bas du fichier les nomme (contrôle 4, garde e).

### 4.4 Le registre de sécurité

`docs/SECURITY.md`, non versionné : le créer depuis le gabarit, **et écrire sa grille** (§5).

### 4.5 Les garde-fous

À l'initialisation, les copier depuis le kit ; **après un clone, ils sont déjà là, exécutables
compris** — pourvu que le bit ait été inscrit dans l'index.

    mkdir -p .claude/hooks
    cp <kit>/hooks/commit-gate.sh <kit>/hooks/banc-gate.sh .claude/hooks/
    cp <kit>/hooks/settings.json  .claude/
    chmod +x .claude/hooks/commit-gate.sh .claude/hooks/banc-gate.sh
    git update-index --add --chmod=+x .claude/hooks/commit-gate.sh .claude/hooks/banc-gate.sh

**Le `chmod` seul ne suffit pas sous Windows** : avec `core.filemode=false`, git ignore le bit du
disque et enregistre les scripts en `100644`. `.claude/settings.json` lançant le hook directement,
un clone Linux ou macOS ne le démarre pas — et rien ne le signale sur la machine d'installation.
`git ls-files -s .claude/hooks` doit afficher `100755`.

**Puis adapter le bloc « À ADAPTER » en tête de `commit-gate.sh`** : autorité de version, reflets,
branche de production, chemins des documents. C'est le seul bloc à toucher.

### 4.6 Activation

Ouvrir `/hooks` dans Claude Code et approuver le hook du projet.

### 4.7 Vérification — cinq gestes, pas un

**a. Le hook bloque.**

    echo '{"tool_name":"Bash","tool_input":{"command":"git commit -m test"}}' | .claude/hooks/commit-gate.sh; echo "code=$?"

Doit répondre `code=2` tant qu'aucune revue du jour n'est consignée.

**b. Le banc est vert.**

    bash .claude/hooks/banc-gate.sh .claude/hooks/commit-gate.sh

Doit finir par `== rouges : 0`.

**c. Le banc mesure vraiment.** Un banc vert ne prouve rien s'il ne rougit pas quand une garde saute.
Muter **une** garde — remplacer sa condition par `if false; then` sur une copie du hook — doit faire
rougir **une** assertion, et elle seule. À refaire après **toute** modification du hook.

**d. Le matcher couvre les deux outils de commande.** Lancer un `git commit` par l'outil PowerShell
dans un dépôt sans revue du jour, et constater le blocage. *Chez `forge`, le hook n'était enregistré
que sur `Bash`, et c'était « le trou le plus facile à tomber dedans sans le savoir, puisque rien ne
le signale : le commit passe, simplement ».*

**e. Le filtre `if` laisse passer ce qu'il doit, et rien de plus.** C'est le seul geste qui éprouve
`settings.json` plutôt que le script, et **aucun scénario du banc ne peut le remplacer** : le banc
envoie son JSON au hook, jamais à Claude Code, donc il ne voit pas le filtre qui décide si le hook
est lancé. Dans un dépôt sans revue du jour, par l'outil **Bash** :

1. une commande ordinaire — `ls -la` — doit passer **sans** que le hook tourne ;
2. `git commit --allow-empty -m essai` doit être **bloqué**.

Si le 2 passe, le hook n'est pas lancé du tout : filtre trop étroit, `settings.json` refusé par une
version de Claude Code qui ignore `if`, ou hook non approuvé dans `/hooks`. **C'est le seul des cinq
gestes qui attrape un garde-fou intégralement désarmé** — (a) interroge le script à la main, et un
script parfait enregistré de travers ne garde rien.

*Pour voir le 1 au lieu de le supposer, poser `echo LANCE >> /tmp/gate.log` en **deuxième** ligne du
hook — juste sous le shebang —, relancer les deux commandes, et compter : **une** ligne, pas deux.
La retirer ensuite.*

---

## 5. Le registre de sécurité

`docs/SECURITY.md`, **non versionné** : il ne part jamais sur un distant. Une entrée par commit.

**Sa grille est la seule partie qu'on ne peut pas copier d'un projet à l'autre.** Une grille
générique ne sert à rien : elle doit nommer les surfaces d'attaque **réelles** de ce produit, et la
revue consiste à passer le diff au travers, point par point, en écrivant une ligne par point — même
pour dire « sans objet ». Le gabarit du kit liste sept familles à instancier, pas à recopier.

**Le `###` en début de ligne est la seule chose que le garde-fou compte.** Ne pas l'utiliser pour
autre chose dans ce fichier.

**Il dit ce qui est OUVERT, il ne raconte pas.** Une entrée tient en **une ligne** quand il n'y a
rien à signaler — `### AAAA-MM-JJ — sujet — RAS` — et en **quinze au plus** sinon ; le raisonnement
d'une revue qui a trouvé quelque chose vit dans `EVENEMENTS.md` ou dans le plan daté de la version.
À la clôture de vX.Y.Z, les entrées partent dans `docs/archive/SECURITY-vX.Y.Z.md` — **gitignoré
comme le registre** — et il ne reste ici que l'entrée de clôture. Le contrôle 4 tient les deux
(§6).

---

## 6. Ce que le garde-fou contrôle

Quatre contrôles à la suite, dans un seul script — la fusion vient de `forge`, où deux hooks séparés
dupliquaient le `cd`, la lecture du payload et l'appel `node`. Sous Git Bash / Windows, le coût ne
vient pas du disque mais du **nombre de processus lancés**, ~90 ms pièce : un hook qui en lance deux
avant de savoir s'il a affaire à un commit les fait payer à **chaque** commande.

*Mesuré le 2026-10-21, médiane de 45 tours en rotation, chronomètre `EPOCHREALTIME` (builtin, donc
aucun processus dans l'intervalle) : sur une commande ordinaire le hook coûte **188 ms**, et un
script bash **vide** 189 ms. Il est au plancher de son interprète, et c'est tout ce qu'un script
peut viser. Ce qui a vraiment fermé la question est ailleurs — le filtre `if` du §8, qui ne le lance
plus du tout. Table complète et pistes écartées :
`<kit>/archive/2026-10-21-cout-de-lancement-mesures.md`.*

> *Et la méthode de mesure compte autant que le chiffre : les 266 ms et les 0,52 s qu'ont portés les
> versions précédentes venaient de harnais qui lançaient un `date` dans l'intervalle chronométré, à
> ~90 ms par borne. **Un banc de mesure est du code de décision comme un autre** — mesurer son
> propre plancher à vide est à un chronomètre ce que la mutation du §10 est au banc du garde-fou.*

### Contrôle 1 — une revue de sécurité par commit

Deux mesures, pas une : une entrée **datée du jour** doit exister, **et** le registre doit avoir
gagné une entrée depuis le dernier passage si un commit s'est intercalé.

**Le solde, faute de SHA.** Le commit qu'on écrit n'existe pas encore quand le hook court — ce qui
interdit toute vérification par SHA. Ce qui se mesure est un écart cumulé, `solde = entrées −
commits` : une revue par commit le laisse constant, l'entrée le monte d'un et le commit le redescend
d'un. Le script mémorise un **plancher** dans `.git/…/commit-gate-state` et refuse que le solde
passe dessous.

**La tolérance vaut exactement un commit, et ce n'est pas un arrondi.** Au moment où le hook
autorise un `git commit`, l'entrée de ce diff est écrite et le commit n'a pas eu lieu : le solde
vaut un de plus que son régime. Le plancher est donc posé à `solde − 1`, et il **cliquette vers le
haut** — un lot d'entrées reversé depuis un worktree n'achète qu'un commit, jamais autant que
d'entrées reversées.

**Il compte les commits par le reflog, pas par `HEAD`.** Un SHA de `HEAD` bouge aussi sur
`git checkout` : exiger une entrée de registre pour un changement de branche aurait été un faux
blocage quotidien. Le reflog de `HEAD` est **par worktree**, et ses entrées `commit`,
`commit (amend)` et `commit (merge)` ne comptent que ce qui crée réellement un commit ici — ni
`checkout`, ni `reset`, ni `rebase (pick)`, ni une fusion en avance rapide, qui n'en crée aucun.

**Le plancher vit dans le répertoire git du worktree**, donc chaque worktree compte pour lui-même et
disparaît avec lui. Son format porte un marqueur, `v2 <plancher> <commits> <entrées>` : un fichier
sans marqueur, ou dont la valeur n'est pas un entier, **vaut absence** — donc premier passage, une
tolérance d'un commit, jamais un blocage sur un fichier lu de travers.

> *Chez `forge`, ce contrôle n'a lu que la date pendant trois semaines, la discipline d'une revue
> par commit étant déléguée par écrit à l'auteur. Ce que cette délégation a coûté est mesuré, et les
> journées passées ne bougeront plus : **63 commits pour 19 entrées le 2026-08-13**, **16 pour 2 le
> 2026-08-15**. Une discipline laissée à la charge de l'auteur dans un dépôt qui commite souvent
> n'est pas tenue.*

### Contrôle 2 — cohérence de version

Si la version de **l'autorité** change de **valeur** — pas si le fichier change ; un `npm install`
modifie `package.json` sans rien publier —, alors :

1. `VERSIONS.md` porte une section `## [X.Y.Z]` ;
2. chaque **reflet** déclaré est à la même version, **à chacun des endroits** où il la porte (un
   `package-lock.json` la porte à la racine **et** dans `packages[""]` depuis lockfileVersion 2) ;
3. `AVANCEMENT.md` mentionne la version, si le projet l'exige.

Le point 3 est volontairement **grossier** — la version citée quelque part dans le fichier. Exiger
une forme précise reviendrait à valider une rédaction, ce que seule une relecture humaine peut
faire. Le hook compte, il ne lit pas.

**Chez Anonymator** : l'autorité est `pyproject.toml`, parce que c'est le fichier que l'audit du
parc CAP⁴ lit ; son reflet `anonymator/__init__.py` (`__version__`) est ce que l'exe affiche et ce
que le build compare au tag (`anonymator/release.py`). Les deux étaient déjà tenus égaux par
`tests/test_version.py` avant la méthode ; le garde-fou ajoute le contrôle au commit.

### Contrôle 3 — l'état de production se lit, il ne s'écrit pas de mémoire

Le contrôle lit le paragraphe « Version courante » d'`AVANCEMENT.md` et le confronte à la version
portée par la branche de production. Il bloque dans les deux sens : une affirmation
`**non poussée**` quand la version **est** publiée, une affirmation `**en ligne**` quand elle ne
l'est pas.

**Il lit la version, pas le décompte.** `git rev-list --count <prod>..HEAD` est rapporté — c'est la
lecture qui manque le plus souvent — mais il ne peut pas *trancher* : au moment où le hook court, le
commit qu'on écrit n'existe pas encore, si bien qu'à la clôture d'une version le décompte vaut zéro
alors que la version n'est pas publiée. Bloquer dessus serait faux à chaque clôture.

**Il ne fait aucun `git fetch`** : la référence de production est lue telle que le dépôt la connaît.
Périmée, elle fait manquer un cas, jamais inventer un blocage.

> *Chez `forge`, `AVANCEMENT.md` a annoncé **cinq fois** une version « non poussée » qui l'était, et
> chacune des cinq notes de correction nomme la même cause : l'état écrit de mémoire au lieu d'être
> lu. Quatre notes n'ont pas fermé la classe. Ce contrôle ne raconte rien, il lit.*

### Contrôle 4 — les fichiers de suivi ont un budget, et une rotation

**Une règle de sobriété sans garde ne tient pas.** Le gabarit d'entrée du registre était écrit en
tête du fichier depuis le premier jour de `forge` ; vingt-deux versions plus tard, mesuré le
2026-09-04, le registre faisait **2,1 Mo pour 594 entrées**, médiane à **400 mots** là où le gabarit
en prévoit trois lignes. `AVANCEMENT.md` faisait 624 Ko, dont **1 950 lignes avant son premier
titre**, et sa « prochaine action » décrivait une version cinq versions en arrière. `VERSIONS.md`
faisait 620 Ko, une section à 8 600 mots. La même version s'y racontait **cinq fois** — commit,
en-tête d'AVANCEMENT, section VERSIONS, « Faites (vX) », clôture du registre. Le coût n'est pas le
`grep`, c'est la lecture à chaque clôture et la rédaction de 3 000 à 5 000 mots par version.

Cinq gardes, les budgets comptés en lignes **non vides** :

| Garde | Budget | Quand |
|---|---|---|
| Une entrée du registre datée du jour | **15 lignes** sous son titre — une seule suffit s'il n'y a rien à signaler | à chaque commit |
| `AVANCEMENT.md` | **250 lignes** au total | quand il est modifié |
| La section `## [X.Y.Z]` de `VERSIONS.md` | **40 lignes**, jusqu'au titre `## ` suivant | à la publication de X.Y.Z |
| Le registre après rotation | **3 entrées datées**, et `docs/archive/SECURITY-vX.Y.Z.md` existe | à la publication de X.Y.Z |
| `VERSIONS.md` après rotation (v3.4.0) | **la seule mineure X.Y** ; et si la mineure change, `docs/archive/VERSIONS-vA.B.md` porte la section de la dernière A.B publiée | à la publication de X.Y.Z |

**`VERSIONS.md` tourne par mineure, pas par version.** Mesuré le 2026-11-05 chez
`zeendoc_siret_sync` : 923 lignes pour 39 sections. Le budget de 40 lignes borne chaque section,
jamais leur nombre. Une corrective ne se lit qu'à côté de sa X.Y.0 : l'archive les garde ensemble, et
la rotation tombe à la release X.Y.0, celle qui passe déjà le check de version. **L'archive est
versionnée**, à l'inverse de celle du registre — l'historique d'un produit est public, son registre
de sécurité ne l'est pas. Les sections partent **telles quelles** : la règle « une spécification ne
se retouche jamais » vaut pour elles, qui portent les écarts datés. Les titres `## [a.b.c]` d'un
commentaire HTML — le gabarit du bas — sont ignorés.

**Les budgets ne portent que sur ce qui bouge.** Une section ancienne trop longue ne bloque rien ;
c'est la section neuve qui est tenue. Un projet migré ne réécrit donc pas son historique — la
procédure est au §12.

**La rotation et le contrôle 1 se tiennent.** Déplacer les entrées vers l'archive ferait tomber le
solde `entrées − commits` et bloquerait à tort le commit suivant : le contrôle 1 compte donc le
registre **et** ses archives. Les deux gardes ne se comprennent pas séparément.

**Ces quatre nombres sont ceux de la méthode, pas ceux du projet.** Les relever revient à rouvrir la
porte qu'ils ferment ; un budget dépassé se traite dans le fichier. La règle de fond — *un fait, un
propriétaire, un budget* — est dans `CLAUDE.md`, et ce contrôle n'en tient que la partie mesurable.

### Quel dépôt il évalue

> **⚠ Le garde-fou garde le dépôt de la session, pas celui où l'on committe.** Il court *avant* la
> commande, depuis le dossier de la session : le `cd` d'un `cd ../wt-x && git commit` ne s'est pas
> encore exécuté. Jusqu'à la v3.2.0, une session ouverte sur `main` qui committait dans un worktree
> — par `cd`, ou par `git -C ../wt-x commit` — faisait contrôler **`main`** : son registre, son
> plancher, sa version. Le worktree, lui, ne l'était jamais.
>
> *Mesuré le 2026-11-05 sur `zeendoc_siret_sync` (kit v3.2.0), où c'était le chemin **principal** :
> aucun worktree `wt-*` ne portait de fichier `commit-gate-state` malgré leurs commits — le hook n'y
> avait jamais couru ; le plancher de `main` était resté à 3 pour un solde de 208, soit 205 commits
> que le contrôle 1 laissait passer sans revue ; et les contrôles de publication (section
> `VERSIONS.md`, ligne `T —`, archive du registre, budgets) n'avaient tourné sur **aucune** des
> releases faites en worktree, alors que la méthode affirme qu'ils « refusent la publication ».
> Banc vert, déclenchement vérifié depuis Bash et PowerShell : rien de ce qu'on vérifiait ne
> pouvait le voir.*
>
> **Consigne : ouvrir la session dans le dossier qui commite — un worktree, une session.** Depuis
> la v3.3.0, le hook suit `git -C <chemin>` et **refuse** un commit précédé d'un `cd` qui sort du
> dépôt de la session, au lieu d'évaluer l'autre en silence. C'est un filet, pas la règle : il ne
> voit que ce que la ligne de commande écrit en clair (§7, limite 4).

**Le répertoire courant de la session, et `CLAUDE_PROJECT_DIR` seulement en repli.** L'ordre inverse
a coûté deux blocages à `forge` le 2026-08-15 : cette variable nomme le **projet**, jamais le
worktree courant, si bien que les contrôles évaluaient un dépôt étranger au diff qu'on
écrivait. Et puisque la leçon est qu'un message qui ne dit pas *où* il a cherché est indéfendable,
chaque message de blocage nomme désormais le dépôt évalué.

**Conséquence dans un worktree neuf** : `docs/SECURITY.md` est gitignoré, donc non partagé, donc
absent. Le hook bloque, et il dit d'où le copier. C'est le comportement voulu : lire le registre
d'un autre dépôt, c'est valider un diff avec la revue de quelqu'un d'autre. Penser à **refusionner**
l'entrée dans le registre principal en refermant le worktree ; rien ne le fait à votre place.

---

## 7. Limites connues

**Sept trous, tous du même côté** — ils laissent passer un commit, aucun n'invente un blocage :

1. **Un commit lancé à la main dans un terminal ne déclenche rien.** Le garde-fou ne s'applique
   qu'aux commits passant par l'assistant. *Rattrapage partiel : le compteur du reflog monte quand
   même, donc la commande suivante passée par l'assistant réclame une entrée. Elle n'en réclame
   qu'**une**, quel que soit le nombre de commits échappés — le rattrapage est réel, il n'est pas
   exact.*
2. **Le contrôle 1 compte, il ne lit pas.** Un `cherry-pick` et un `revert` n'écrivent pas `commit`
   dans le reflog et ne sont pas comptés ; deux commits dans une seule commande ne sont vus qu'une
   fois ; le contenu de l'entrée n'est jamais confronté au diff — une entrée qui parle d'autre chose
   passe ; et **le premier commit qui suit la pose du plancher est libre**, prix exact de la
   tolérance d'un.
   *Le geste qui fermerait le troisième — rapprocher `git diff --cached --name-only` des chemins
   cités par la dernière entrée — a été écarté chez `forge` le 2026-08-18 : le geste le plus
   fréquent y est un second commit sur les **mêmes** fichiers (« correctif de relecture »), que
   l'entrée du premier satisferait sans rien prouver.*
3. **Le contrôle 3 ne s'exécute pas au moment où la phrase devient fausse.** Une affirmation devient
   fausse **après** une poussée, à un instant où aucun commit n'est fait : rien ne court alors. Le
   contrôle la rattrape au **commit suivant**, quel qu'il soit, parce qu'il relit la phrase au lieu
   d'attendre qu'on la réécrive. Mais entre la poussée et le commit suivant, le dépôt affirme
   quelque chose de faux et rien ne le dit.
4. **Le hook part du répertoire de la session, et ne voit de la commande que ce qu'elle écrit en
   clair.** C'était le plus gros trou de cette liste, et il était présenté comme marginal : voir
   l'avertissement du §6 et sa mesure. Depuis la v3.3.0, `git -C <chemin>` est suivi et un `cd`,
   `pushd` ou `Set-Location` qui sort du dépôt avant le commit est **refusé** — refusé et non suivi,
   parce qu'un enchaînement shell mal lu ferait évaluer un troisième dépôt en silence. Restent
   ouverts, côté « laisse passer » : `--git-dir` / `--work-tree`, `git.exe` et `cmd /c git` (que le
   filtre ne reconnaît pas comme `git`), un `-C "chemin avec espaces"` (que le filtre ne reconnaît
   pas non plus), un script qui committe, et un `cd` caché dans une variable d'environnement
   héritée. Le geste sûr reste celui de l'avertissement : **ouvrir la session dans le dossier qui
   commite**.

5. **Le contrôle 4 compte des lignes, pas des mots.** Une entrée de quinze lignes de trois cents
   mots chacune passe, et une section de VERSIONS qui tient en quarante lignes très longues aussi.
   Le budget mesure une **forme**, et c'est délibéré : compter les mots reviendrait à juger une
   rédaction, ce qu'un hook ne peut pas faire. Ce qui referme vraiment est la relecture — le budget
   ne fait que rendre la dérive visible avant qu'elle atteigne deux mégaoctets.
   *Il ne garde pas non plus les **anciennes** sections de VERSIONS ni les entrées archivées : les
   budgets ne portent que sur ce qui bouge, sans quoi aucun projet existant ne pourrait migrer.*

6. **La ligne `T —` est une déclaration, et rien ne la confronte au réel.** Le hook vérifie
   qu'elle existe et qu'elle porte quelque chose — pas qu'une suite a tourné, pas qu'elle était
   verte, pas qu'elle couvrait le diff. Une mesure périmée, partielle ou inexacte passe.
   *C'est délibéré, et c'est le choix de la v3.1.0 : vérifier la phrase supposerait de lire un
   rapport machine, ce qui coûtait soixante-dix lignes de hook et cinq scénarios pour garder
   contre une falsification — alors que le défaut que la méthode combat est l'**oubli**. La ligne
   obligatoire ferme l'oubli ; le reste relève de la relecture, et du plan daté de la version, qui
   nomme les tests qu'elle devait avoir.*

7. **Le filtre `if` de `settings.json` décide avant le hook, et le banc ne le voit pas.** Depuis la
   v3.2.0, le handler Bash porte `"if": "Bash(git *)"` : Claude Code ne lance plus le hook du tout
   quand il ne reconnaît aucune commande `git`. C'est ce qui rend une commande ordinaire gratuite,
   et c'est une garde **hors de portée du banc** — qui envoie son JSON au hook, jamais à Claude
   Code. La seule façon de l'éprouver est le geste (e) du §4.7, à la main.
   *Ce qu'on sait du filtre, mesuré le 2026-10-21 sur Claude Code 2.1.304 : il reconnaît le `git`
   d'un enchaînement (`echo x && git …`) et celui précédé d'une affectation (`GIT_PAGER=cat git
   …`) ; il ne reconnaît pas `bash -c "git commit …"`. **Ce dernier cas n'ouvre rien de neuf** : le
   filtre interne du hook le ratait déjà, le caractère qui précède `git` y étant un guillemet. Et
   la documentation promet de lancer le hook quand elle n'arrive pas à lire la commande — le doute
   coûte un processus, pas une impunité. Mais elle qualifie le filtre de « best-effort », et c'est
   la bonne façon de le lire : un `git commit` que ce filtre manquerait passerait **en silence**.*

**Un huitième est à moitié fermé** : le rappel D² sort sur **stdout**, et non plus sur stderr en
code 0 — une branche qui le jette — comme il le faisait chez `forge` jusqu'à ce qu'il reprenne ce
script, le 2026-09-05. Ce qu'on y gagne est borné : stdout en code 0 est montré à l'humain en mode
transcription, **jamais donné au modèle**. Et si le contrôle 3 bloque ensuite, la sortie passe en
code 2 et le rappel est perdu. **Le trou n'est donc fermé nulle part**, ici pas plus qu'ailleurs :
les deux hooks portent la même ligne, mesuré le 2026-09-06. La vraie fermeture serait
`hookSpecificOutput.additionalContext`, seul canal qui atteigne le modèle en code 0 — changement du
format de sortie du hook, donc geste plus lourd, à passer au banc.

> *La leçon qui vaut pour tous : **un trou écrit dans un fichier que le garde-fou ne lit pas reste
> un trou**, et il ne se signale pas de lui-même. Chez `forge`, le plus gros — la revue par jour au
> lieu de la revue par diff — n'a jamais figuré dans cette liste : il était écrit ailleurs, sous la
> forme d'une délégation assumée, et il a fallu une revue de conformité pour le voir.*
>
> *Et une liste de manques ne garde pas des **excès**. C'est pourquoi elle n'a pas vu venir le faux
> blocage du 2026-08-19 chez `forge` : ce qui garde contre ça, c'est le banc du §9, pas cette liste.*

**Propres à Anonymator (2026-12-21)** :

- **Sessions cloud éphémères** — *bloque à tort* : chaque fil cloud clone le dépôt à neuf, sans
  `docs/SECURITY.md` (gitignoré). Le garde-fou refuse alors le premier commit (« registre absent »).
  Parade : la copie de travail du registre vit dans les fichiers du projet Claude
  (`/mnt/project-files/cap4/`), recopiée dans `docs/` en début de fil et reversée en fin de fil.
  Un fil qui l'oublie perd ses entrées : le plancher, lui, repart de zéro sur chaque clone (il vit
  dans `.git/`), donc *laisse passer* le premier commit qui suit.
- **Hook non lancé dans une session ouverte au-dessus du dépôt** — *laisse passer* : `settings.json`
  appelle `"$CLAUDE_PROJECT_DIR"/.claude/hooks/commit-gate.sh`. Une session dont le dossier de
  projet n'est pas la racine du dépôt (fil cloud ouvert sur `/home/user`) ne charge pas ces réglages :
  la revue reste due à la main, le hook se lance à la main
  (`echo '{…}' | .claude/hooks/commit-gate.sh`) avant de committer.

---

## 8. Les garde-fous : où ils vivent

**Dans `.claude/hooks/`, versionnés, et nulle part ailleurs.** Ils arrivent par le clone ; ce
fichier ne les recopie pas.

| Fichier | Rôle |
|---|---|
| `.claude/hooks/commit-gate.sh` | Les quatre contrôles du §6. Le **seul bloc à toucher** est « À ADAPTER » en tête |
| `.claude/hooks/banc-gate.sh` | Le banc — voir §9 |
| `.claude/settings.json` | L'enregistrement du hook, sur `Bash` **et** `PowerShell` — **deux handlers**, voir ci-dessous |

*Ce fichier a longtemps porté la source complète des deux scripts, `.claude/` n'étant pas versionné,
avec un `diff` d'extraction censé mesurer la dérive entre les deux copies. Mesuré le 2026-09-05 chez
`forge` : **270 lignes d'écart**. Le `diff` était une routine, et une routine tenue à la main ne
l'est pas — c'est la thèse même de ce dispositif, qui s'appliquait à lui. Un fait, un propriétaire.*

**Après un clone**, il ne reste que deux gestes : recréer `docs/SECURITY.md` (§5), approuver le
hook dans `/hooks`. Le bit exécutable arrive avec les scripts, s'il a été inscrit dans l'index
(§4.5).

### Pourquoi deux handlers, et pas un matcher `Bash|PowerShell`

Le handler **Bash** porte `"if": "Bash(git *)"`, et c'est là qu'est passée la latence du
dispositif : un `if` qui ne correspond pas **empêche le lancement du processus**, il ne le laisse
pas sortir en code 0. Neuf commandes sur dix ne paient plus rien du tout. *Éprouvé sur Claude
Code **2.1.304** ; sur une version qui ne connaîtrait pas le champ, c'est le geste (e) du §4.7 qui
le dira — et lui seul.*

Le handler **PowerShell** est séparé et **n'en porte pas** : une règle `Bash(git *)` nomme l'outil
autant que la commande, donc elle ne peut pas correspondre à un appel PowerShell. Un seul handler
`matcher: "Bash|PowerShell"` muni de ce `if` **éteindrait le hook sur PowerShell** — précisément le
trou que le geste (d) du §4.7 existe pour attraper. Il garde donc son coût plein, ce qui est sans
conséquence : l'outil PowerShell sert rarement à committer, et le pré-filtre interne du hook l'y
ramène au plancher d'un script vide.

**Le pré-filtre `case "$payload" in *git*)` du hook reste en place**, et ce n'est pas une
redondance : si une version de Claude Code ignore `if`, le hook retrouve son comportement
d'avant — lent, et complet. Une garde dont on retire la ceinture le jour où on ajoute les bretelles
n'a jamais rien gagné.

*La forme **exec** (`"command": "bash", "args": ["${CLAUDE_PROJECT_DIR}/…"]`), qui supprime le
shell enveloppe et rendrait le bit `100755` inutile, a été **écartée** le 2026-10-21 : son gain ne
tombe que sur les commandes qui créent un commit, où un quart de seconde ne se voit pas, et deux de
ses trois écritures plausibles **désarment le hook sans un mot** — `$CLAUDE_PROJECT_DIR` sans
accolades, et un `.sh` passé en `command` sous Windows. Mesuré, pas supposé : les deux n'ont jamais
déclenché le hook de trace. Le motif du rejet est le mode d'échec, pas la performance.*

---

## 9. Le banc du garde-fou

**Il est né d'un blocage à tort, et c'est ce qui le motive.** Chez `forge`, le contrôle 1 a bloqué
deux fois le 2026-08-19 sur des commandes qui ne créaient aucun commit, et le défaut avait vécu un
jour entier : rien ne l'exerçait. Un garde-fou qui décide d'un blocage est du code de décision comme
un autre, et un projet qui exige un banc ailleurs ne peut pas s'en dispenser ici.

    bash .claude/hooks/banc-gate.sh .claude/hooks/commit-gate.sh

Le hook y court comme en vrai — payload JSON sur stdin, code 2 pour un blocage — sur des dépôts
jetables : `git init` sous un répertoire temporaire, effacé à la sortie. Aucun dépôt réel n'est
touché.

**Ce qu'il éprouve, et pourquoi chacun est là.** Les deux ordres — revue puis commit, commit puis
revue — parce que c'est la règle même. La cadence sur trois tours, parce qu'un contrôle qui tient un
tour peut dériver au troisième. L'avance rapide qui ne crée aucun commit, parce que c'est le cas
exact qui a bloqué à tort. Le fichier d'état illisible, parce qu'un garde-fou qui s'éteint en
silence sous du bruit est le pire des deux mondes — et parce que la valeur y est forgée en
`$(touch …)` : `read` ne substitue rien, et le banc le **vérifie** au lieu de le supposer. La
tolérance d'initialisation **et sa borne**, parce qu'une tolérance qu'on ne borne pas n'est plus une
tolérance. Le cliquet sur cinq entrées reversées, parce que le reversement d'un worktree est le seul
geste qui fasse monter le registre sans commit local. Une commande ordinaire sous un registre
absent, parce que le hook court devant **chaque** commande et qu'un faux blocage là-dessus
arrêterait tout. Et les budgets **à la borne et au-delà** — 15 lignes passent, 16 non ; 250 passent,
251 non ; 40 passent, 41 non —, parce qu'un budget dont on n'éprouve pas la borne est un budget dont
on ne connaît pas la valeur réelle.

| Scénarios | Ce qu'ils exercent | Générique ? |
|---|---|---|
| 1 à 11 | Contrôle 1, filtre de commande, fichier d'état | oui |
| 12 à 17 | Contrôle 2 — donc la config du projet : les relire si le bloc « À ADAPTER » a bougé | non |
| 18 à 23 | Contrôle 4 — budgets et rotation ; les trois qui publient une version suivent la config | oui, sauf 20-22 |
| 28 à 33 | Contrôle 4, garde e — `VERSIONS.md` par mineure, et la fin d'une section au titre `## ` | non : ils publient tous |

**Un banc vert ne prouve rien tant qu'il n'a pas rougi.** Chaque garde se mute séparément — sa
condition remplacée par `if false; then` sur une copie du hook — et doit faire rougir **une**
assertion, et elle seule. C'est la vérification que `forge` n'a pas faite le 2026-08-18, et qui lui
a coûté un jour de faux blocages le lendemain.

**Une assertion qui a deux causes ne mesure plus rien.** C'est pourquoi le banc pose l'archive du
registre d'avance dans les scénarios du contrôle 2 : sans elle, ils bloqueraient à la fois pour la
raison qu'ils nomment et pour une rotation manquante.

---

## 10. Vérifier qu'un hook fait ce qu'il dit

Trois gestes, et ils ne se remplacent pas l'un l'autre.

**a. Le banc est vert.**

    bash .claude/hooks/banc-gate.sh .claude/hooks/commit-gate.sh

Doit finir par `== rouges : 0`.

**b. Le banc mesure vraiment.** Copier le hook, remplacer **une** condition de garde par
`if false; then`, relancer le banc **sur la copie** : une assertion doit rougir, et elle seule. Une
mutation qui n'en fait rougir aucune dit qu'aucun scénario n'exerce cette garde ; une mutation qui
en fait rougir dix dit que le mutant ne s'exécute plus — vérifier d'abord `bash -n` sur la copie.

**c. Le hook est bien lancé.** Les deux gestes précédents n'éprouvent que le **script** : ils sont
tous deux verts sur un garde-fou que Claude Code ne lance jamais. Le geste (e) du §4.7 — une
commande ordinaire qui ne le lance pas, un `git commit` qui bloque — est le seul à mesurer
l'**enregistrement**, et il est le seul à couvrir le filtre `if` de `settings.json`. À refaire après
toute modification de `settings.json`, où le banc n'a aucune prise.

**La routine qui va avec** est dans `CLAUDE.md` : *hook modifié → le banc, puis la mutation d'une
garde ; `settings.json` modifié → le geste de bout en bout.* Sans elle, ce §10 n'est qu'une commande
que personne ne lance.

---

## 11. Adapter à un autre projet

Ce dispositif ne dépend que de trois choses : `git`, `node`, et un `bash`. Il se transporte tel quel.

*Une quatrième est arrivée avec la v3.2.0, et elle n'est pas un besoin mais un confort* : le filtre
`if` de `settings.json` suppose un Claude Code qui connaisse ce champ (éprouvé sur **2.1.304**). Une
version plus ancienne qui l'ignorerait rendrait au hook son coût d'avant, sans rien changer à ce
qu'il bloque ; une version qui **refuserait** le fichier l'éteindrait en silence, et c'est le geste
(e) du §4.7 qui le dit. Retirer la ligne `if` suffit à revenir à la v3.1.0.

Ce qui est **propre à un projet** et se réécrit :

| À adapter | Où | Quoi |
|---|---|---|
| L'autorité de version | `commit-gate.sh`, bloc « À ADAPTER » | `VERSION_FILE` |
| Les reflets | idem | `VERSION_MIRRORS` — vide si le projet n'en a pas |
| Exiger la version dans AVANCEMENT | idem | `REQUIRE_VERSION_IN_AVANCEMENT` |
| La branche de production | idem | `PROD_REF` |
| Les chemins des documents | idem | `REGISTRY`, `VERSIONS`, `AVANCEMENT` |
| Un format de version non-JSON | `lire_versions` | Seule fonction à remplacer : elle reçoit un chemin, écrit zéro, une ou plusieurs versions, une par ligne |
| La grille de sécurité | `docs/SECURITY.md` | **La partie la moins copiable.** Elle doit nommer les surfaces d'attaque réelles du produit |
| Le répertoire des archives du registre | `commit-gate.sh` | `ARCHIVES` — déduit de `REGISTRY`, à ne changer que si le projet range ses archives ailleurs |
| Les scénarios 12 à 17, 20 à 22 et 28 à 33 du banc | `banc-gate.sh` | Suivent l'autorité et les reflets choisis |

Le reste — contrôles 1 et 4, résolution du dépôt, filtre de commande, format du fichier d'état, les
onze premiers scénarios du banc et ceux du contrôle 4 qui ne publient pas — est **générique** et se
copie sans y toucher.

**Les quatre budgets du contrôle 4 ne sont pas une variable de projet.** Ils appartiennent à la
méthode : les relever revient à rouvrir la porte qu'ils ferment.

**Ce qu'il ne faut pas transporter** : les mesures datées. Les « 63 commits pour 19 entrées le
2026-08-13 » appartiennent à `forge` et racontent *pourquoi* une garde existe ; les recopier dans un
projet neuf en ferait des chiffres sans dépôt. Garder le **raisonnement**, remesurer chez soi.

---

## 12. Migrer un projet déjà avancé

*Ce paragraphe vaut pour un projet qui suit **déjà** la méthode et passe aux budgets de la v2.0.0.
Installer CAP⁴ sur un projet qui ne l'a jamais eue est un autre parcours : `INSTALLATION.md`,
« Installer sur un projet existant ».*

Un projet qui tournait avant le contrôle 4 a des fichiers hors budget, et il ne faut **rien
condenser** : condenser, c'est perdre ce qui était écrit sans que personne ne s'en aperçoive. On
**déplace**, et l'archive se cherche au `grep`.

1. **`AVANCEMENT.md`** — copier le fichier courant **tel quel** dans
   `docs/archive/AVANCEMENT-<date>-historique.md` (**versionné**, lui), puis le réécrire sous
   250 lignes depuis le squelette du kit. Les idées ouvertes qu'on garde renvoient à leur section
   d'origine dans l'archive.
2. **`SECURITY.md`** — déplacer **toutes** les entrées dans
   `docs/archive/SECURITY-v<première>-a-v<courante>.md` (gitignoré). Garder dans le registre : la
   grille, les points ouverts **relus et re-statués**, le gabarit, et l'entrée du jour.
3. **`VERSIONS.md` ne se réécrit pas.** Le budget de 40 lignes ne porte que sur les sections neuves
   — le contrôle ne lit que la section de la version qu'on publie. Depuis la v3.4.0, il se
   **déplace** par mineure : voir « Migrer vers la v3.4.0 » ci-dessous.
4. **Vérifier que le hook laisse passer**, à blanc, avant de committer quoi que ce soit :

        echo '{"tool_name":"Bash","tool_input":{"command":"git commit -m test"}}' | bash .claude/hooks/commit-gate.sh; echo "code=$?"

   Un `code=2` doit s'expliquer par un message du hook, jamais par une surprise. Le message nomme le
   fichier, le nombre mesuré et le budget.

> *Le piège de cette migration est de vouloir « faire propre » en résumant l'historique. Ce qui a
> coûté cher chez `forge` n'est pas d'avoir trop écrit une fois, c'est d'avoir réécrit la même chose
> cinq fois. L'archive n'est pas un cimetière : c'est le propriétaire des faits qu'on n'a plus
> besoin de lire chaque jour.*

### Migrer vers la v3.0.0 — la brique T

La garde ne mord qu'à la **prochaine publication** : les budgets ne portent que sur ce qui bouge, et
aucune section ancienne n'est réclamée. Trois gestes :

1. Recopier le `commit-gate.sh` du kit — il porte la garde de la ligne T, et l'accélérateur de
   la v3.1.0 qui rend les commandes ordinaires trois fois plus rapides.
2. À la prochaine version, écrire la ligne `T —` dans sa section de `VERSIONS.md`, runner et
   périmètre nommés.

> *Rien à reprendre dans l'historique. Un projet qui publie une corrective le lendemain de la
> migration écrit sa première ligne T à ce moment-là, et pas avant.*

### Migrer vers la v3.2.0 — le hook qu'on ne lance plus

Rien ne devient obligatoire : un projet qui ne copie rien garde un garde-fou identique dans ce
qu'il bloque, et lent. Deux gestes, puis un troisième qui n'est pas optionnel :

1. Recopier `commit-gate.sh` — le `$(dirname …)` du bloc « À ADAPTER » courait **avant** le filtre
   de commande, donc à chaque commande : 267 ms → 188 ms, le plancher d'un script bash vide.
2. Recopier `settings.json` — **deux** handlers désormais, et le handler Bash porte
   `"if": "Bash(git *)"`, qui empêche le lancement du processus au lieu de le laisser sortir en
   code 0. Un projet qui avait adapté son `settings.json` reporte le `if` plutôt que d'écraser.
3. **Passer le geste (e) du §4.7.** Il n'est pas facultatif : le filtre `if` vit dans
   `settings.json`, où le banc n'a aucune prise, et une version de Claude Code qui refuserait le
   champ laisserait un garde-fou **muet** derrière un banc vert.

> *Le gain de l'étape 1 était à portée depuis le premier jour et la campagne de la v3.1.0 l'a
> manqué : elle traquait les processus lancés **sous** le filtre, et celui-là était au-dessus, dans
> le seul bloc que le kit invite à éditer. La leçon n'est pas « il en restait un », c'est qu'une
> optimisation se mesure **cas par cas contre un plancher connu**, jamais en relisant le code à la
> recherche de ce qui a l'air lent.*

### Migrer vers la v3.3.0 — le garde-fou suit `git -C`, et refuse un `cd` qui sort

1. Recopier `commit-gate.sh` et `banc-gate.sh`, puis passer le banc (§9) : `rouges : 0`.
2. **Vérifier où le projet committe.** Si des worktrees sont committés depuis une session ouverte
   ailleurs, chercher leur fichier d'état : `git -C <worktree> rev-parse --git-path
   commit-gate-state`. **Absent malgré des commits**, le hook n'y a jamais couru — ni revue
   comptée, ni contrôle de publication. Ce n'est pas un défaut à corriger après coup dans
   l'historique : c'est une mesure à écrire dans `docs/EVENEMENTS.md`, et une consigne à prendre —
   un worktree, une session.
3. Relever le plancher de la branche principale s'il est resté bas : un plancher très inférieur au
   solde laisse passer autant de commits sans revue. Supprimer le fichier d'état le **repose** au
   commit suivant, à `solde − 1`.

> *Sans recopie, rien ne casse : le projet garde la limite telle que la v3.2.0 la décrivait. Mais il
> garde aussi un garde-fou qui contrôle un autre dépôt que celui du commit, sans le dire.*

### Migrer vers la v3.4.0 — `VERSIONS.md` tourne par mineure

La garde mord à la **prochaine publication**, corrective comprise : toute section d'une autre
mineure restée dans `VERSIONS.md` la bloque. La migration se fait donc **avant**, en une fois :

1. Recopier `commit-gate.sh` et `banc-gate.sh`, passer le banc (§9) : `rouges : 0`.
2. **Découper l'historique, sans rien réécrire** : pour chaque mineure A.B autre que la courante,
   déplacer ses sections, octet pour octet, dans `docs/archive/VERSIONS-vA.B.md` (un titre
   `# Versions A.B`, puis les sections dans leur ordre). Ajouter en bas de `VERSIONS.md` la
   section `## Versions précédentes` du gabarit, une ligne par archive.
3. Vérifier que les archives **ne sont pas ignorées** : `git check-ignore docs/archive/VERSIONS-v*.md`
   ne doit rien renvoyer. Un `.gitignore` qui vise `docs/archive/` en entier les perdrait.
4. **Committer ce déplacement seul**, sans autre changement : `git log --follow` et `git blame`
   restent lisibles, et la relecture se limite à « rien n'a été retouché » — un
   `git diff --stat` qui retire de `VERSIONS.md` exactement ce qu'il ajoute aux archives.
5. Chercher les renvois à `VERSIONS.md` dans les plans, `EVENEMENTS.md` et `AVANCEMENT.md` : ceux qui
   visent une version archivée la nomment — l'index dit où la lire. Les plans datés ne se
   retouchent pas : leur renvoi reste juste, à l'index près.

> *Sans recopie, rien ne casse : `VERSIONS.md` continue de grossir d'une section par version, et
> le projet garde le défaut mesuré au départ. La garde e ne s'applique qu'à un hook recopié.*

### Migrer vers la v3.10.0 — la veille des dépendances installées par URL

**Seulement si le projet a une dépendance installée depuis une URL** — `"xlsx":
"https://cdn.sheetjs.com/xlsx-0.20.3/xlsx-0.20.3.tgz"` en est le cas d'école, `npm` n'en ayant
qu'une copie gelée et vulnérable. Sinon, **passer** : rien ne change, et le workflow n'aurait rien à
surveiller. Pour le savoir, chercher une valeur `http(s)://` dans les `dependencies` et
`devDependencies` de `package.json` ; un `resolved` du verrou qui n'est ni `registry.npmjs.org` ni
un tarball `/<nom>/-/<base>-<version>.tgz` de miroir (`<base>` = `<nom>` sans son `@scope/`) en est une aussi. Un verrou v1 (npm 6) écrit un tarball distant en `"version": "https://…/xlsx-0.20.3.tgz"`, sans `resolved` : c'en est une. (`file:`, `git+https:` et
`npm:` n'en sont pas.)

1. Copier `templates/github/` du kit dans `.github/` du projet — deux fichiers :

        mkdir -p .github/workflows
        cp <chemin>/_methode-cap4/templates/github/workflows/cap4-veille-url.yml .github/workflows/
        cp <chemin>/_methode-cap4/templates/github/cap4-veille-url.mjs           .github/

2. Si le projet a déjà un dossier `.github/`, ne rien écraser : les deux fichiers portent un nom
   propre au kit. Aucun secret à créer : le `GITHUB_TOKEN` du workflow suffit. Seul prérequis, que les
   *Issues* soient activées sur le dépôt (réglages → *Features*) : le ticket en est le canal.
3. Committer, pousser, puis **lancer le workflow une fois à la main** (onglet *Actions* →
   *cap4-veille-url* → *Run workflow*, ou `gh workflow run cap4-veille-url.yml`) : un workflow
   `schedule` ne se déclenche que depuis la branche par défaut, et le premier lundi n'est pas le
   moment de découvrir qu'il échoue. Lire son résumé de job : il liste chaque dépendance par URL.
4. Si un ticket « CAP⁴ — veille des dépendances installées par URL » s'ouvre, c'est qu'il y a
   quelque chose à traiter, pas que la veille est cassée. Il se ferme tout seul quand tout est à jour.
   Le ticket se retrouve par le marqueur caché de son corps ou par son titre : le renommer ne crée pas
   de doublon, et s'il y en a plusieurs d'ouverts, le plus ancien reste, les autres sont fermés.

> *Sans recopie, rien ne casse : la dépendance reste simplement invisible, comme avant. Le piège
> est de la surveiller « de tête » : une veille qui dépend de quelqu'un qui y pense s'arrête le jour
> où il n'y pense plus, et c'est pour ça que celle-ci est un workflow et pas une ligne de checklist.
> Il tourne côté GitHub, sans session Claude : un ticket ouvert est sa seule trace.*

### Migrer vers la v3.10.1 — les acquittements de la veille

**Seulement si la veille de la 3.10.0 est en place et qu'elle signale une faille qui est en réalité
corrigée.** Cas réel : `xlsx` 0.20.3 installé depuis `cdn.sheetjs.com` est corrigé de
CVE-2023-30533 (dès la 0.19.3) et de CVE-2024-22363 (dès la 0.20.2), mais OSV marque **toutes** les
versions npm de `xlsx` touchées, parce que SheetJS n'a jamais republié le correctif sur npm : le
ticket ne se ferme jamais, et une vraie faille nouvelle s'y noierait. Sinon, **passer**.

1. Recopier le script mis à jour, rien d'autre (le workflow ne change pas) :

        cp <chemin>/_methode-cap4/templates/github/cap4-veille-url.mjs .github/

2. **Créer `.github/cap4-acquittements.json` seulement quand un faux positif est confirmé, avec une
   source** — jamais par précaution. Une liste JSON, une entrée par faille :

        [
          {
            "paquet": "xlsx",
            "faille": "GHSA-4r6h-8v6p-xvw6",
            "corrigee_en": "0.19.3",
            "source": "https://nvd.nist.gov/vuln/detail/CVE-2023-30533",
            "date": "2026-12-10",
            "motif": "corrigée sur le CDN SheetJS, jamais republiée sur npm"
          }
        ]

   `faille` est l'identifiant OSV (`GHSA-…`) **ou** l'un de ses alias (`CVE-…`) ; tous les champs
   sont obligatoires sauf `motif`. La `source` est la page qui établit le correctif (NVD, avis de
   l'éditeur), en `https://`.
3. **La règle.** Une faille n'est acquittée que si une entrée la désigne (paquet + identifiant ou
   alias) **et** que la version installée est au moins `corrigee_en` ; une version plus ancienne,
   illisible, ou en pré-publication du même noyau (`0.20.2-rc.1` pour `0.20.2`), n'est pas acquittée et la faille est signalée avec une note. Un fichier illisible ou
   une entrée invalide **n'acquitte rien** : le ticket s'ouvre et dit « acquittements illisibles » ou
   « entrée N : champ … manquant ou invalide ». Les failles acquittées ne rouvrent pas le ticket ;
   le résumé du job les liste (« acquittée : id, corrigée en X, source »).
4. Committer, puis relancer le workflow à la main : si seules des failles acquittées restaient, le
   ticket se ferme avec « tout est à jour ».

L'audit du parc (`cap4-composants.sh`) lit le même fichier dans chaque dépôt, avec les mêmes règles :
une faille acquittée y sort en ligne `acq` au lieu de `vuln`, et ne compte plus dans la *Priorité*.

> *Un acquittement est une **décision** : datée, sourcée, relue par celui qui la prend. Ce n'est
> pas un moyen de faire taire une faille réelle : l'entrée ne vaut que pour la version qui a le
> correctif, et dès que la version installée est plus ancienne, la faille revient. Sans recopie,
> rien ne casse : le ticket reste ouvert tant que la base de failles se trompe.*

### Migrer vers la v3.11.0 — les reports de mise à jour bloquée en amont

**Seulement si une mise à jour que l'audit des composants signale est volontairement reportée**,
parce qu'elle est bloquée en amont. Cas réels du 2026-12-20 : `typescript` 6 → 7 (`@astrojs/check`
0.9.12 n'accepte que `^5 || ^6`, `npm ci` échoue), et `css-what` 7.0.0, faille indirecte tirée par
`svgo`, qui n'accepte pas encore `css-what` 8. Sinon, **passer** : rien à copier, l'audit vit dans le
kit.

1. **Créer `.github/cap4-reports.json`** dans le dépôt de l'appli, à côté de
   `.github/cap4-acquittements.json` (deux fichiers distincts : un acquittement **cache** une faille,
   un report ne cache **rien**). Une liste JSON, une entrée par report :

        [
          {
            "paquet": "typescript",
            "cible": "7",
            "date": "2026-12-20",
            "raison": "@astrojs/check 0.9.12 exige typescript ^5 || ^6 (npm ci échoue)",
            "attendre": "@astrojs/check compatible TS 7",
            "source": "https://github.com/withastro/language-tools"
          },
          {
            "paquet": "css-what",
            "faille": "GHSA-r6f8-4c3m-9q2w",
            "date": "2026-12-20",
            "raison": "tiré par svgo 4.1.0, qui n'accepte pas css-what 8",
            "attendre": "svgo compatible css-what 8",
            "source": "https://www.npmjs.com/package/svgo"
          }
        ]

   Chaque entrée porte **soit** `cible` (report d'une version d'une dépendance **directe** : la
   version, `7`, `7.1` ou `7.1.0`, qui lèvera le report), **soit** `faille` (report d'une faille,
   directe ou indirecte : l'id OSV tel que l'audit l'affiche, ou l'un de ses alias, comme un
   acquittement ; `paquet` = le paquet qui porte la faille, ici css-what et non svgo ; une entrée par
   faille). Tous les autres champs sont obligatoires : `date` (AAAA-MM-JJ, une date qui existe),
   `raison` et `attendre` (texte d'une ligne, 200 caractères au plus, sans `<`, `>`, `[`, `]` ni
   accent grave), `source` (`https://`, la PR, le ticket ou la page qui établit le blocage). Une
   entrée en double, une faille nommée sous un autre paquet que le sien, ou une `cible` sur une
   indirecte sont signalées « à corriger ».
2. **La règle.** Le report **ne masque rien** : l'écart reste compté *En retard*, la faille reste
   une vulnérabilité et compte dans la *Priorité*. L'audit ajoute seulement, à côté, « reporté :
   <raison> (depuis le JJ/MM) ». Un report est **levé** quand la version installée atteint la
   `cible`, quand la faille est acquittée, ou quand rien ne correspond plus (faille corrigée,
   paquet retiré : à vérifier, une entrée mal écrite donne le même signal) ; l'audit dit alors
   « report levé ». Un fichier illisible ou une entrée invalide est signalé (« reports à
   corriger »), jamais tu.
3. Committer. La veille hebdomadaire (`cap4-veille-url`) ne lit pas ce fichier : un report ne
   change rien à ce qu'elle doit signaler.

> *Un report est une **mémoire**, pas une excuse : il dit pourquoi on n'a pas bougé et ce qu'on
> attend, à la place d'une note de tête. Il ne fait taire aucune alerte, et il se périme tout seul
> dès que l'amont débloque.*
