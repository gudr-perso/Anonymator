# Anonymator — règles projet

Application de bureau **locale** d'anonymisation et de pseudonymisation (texte, fichiers Office et
CSV, PDF, images), en Python / PySide6 avec GLiNER, PyMuPDF et RapidOCR. Diffusée en zips Windows et
macOS Apple Silicon (pCloud), en deux éditions verrouillées : **Cum'Anonyme** (CUMA, vert) et
**CAP'nonyme** (CAP Consulting, bleu). Licence AGPL-3.0, dépôt public. Méthode de travail : CAP⁴.

**Point de reprise : [`docs/AVANCEMENT.md`](docs/AVANCEMENT.md).** Procédure de release et de build :
[`docs/RELEASE.md`](docs/RELEASE.md). Méthode et garde-fous : [`docs/SETUP.md`](docs/SETUP.md).
Doc utilisateur Notion : https://app.notion.com/p/3cad0619270981cda866d4c1421fde41

## Suivi de projet — méthode AVEC (à lire et tenir à jour)

> Ce projet s'inscrit dans la méthode **CAP⁴** (BSP · AVEC · D² · TRS) : **cadrer** (BSP) →
> **mémoriser** (AVEC) → **documenter** (D²) → **vérifier** (TRS — **t**ests à la publication,
> revue de code (**r**eview) **à la release**, audit de **s**écurité **à chaque commit**). Ce
> fichier opère **AVEC**, **D²** et **TRS**.
>
> *Instancié depuis le kit CAP⁴ **v3.11.0**, le 2026-12-21 — installé sur un projet existant
> (v0.13.1).* Cette ligne dit sur quelle version des garde-fous le projet
> tourne ; sans elle, il faut comparer les fichiers à la main pour le savoir. Une mise à jour
> s'y ajoute sans effacer l'origine : « *… le AAAA-MM-JJ — à jour en vX.Y.Z le AAAA-MM-JJ.* » —
> la dernière version citée sur la ligne fait foi (`prompts/mettre-a-jour.md`).

Le projet tient sa mémoire selon la **méthode AVEC** : `CLAUDE.md` (le chef d'orchestre) pilote
**trois** fichiers vivants dans `docs/`, dont les initiales forment le mot **AVEC** :

- **A** — **`docs/AVANCEMENT.md`** — **l'état courant, et rien d'autre** : version courante,
  prochaine action, idées non tranchées. Aucun historique — il est dans `VERSIONS.md` et dans git.
  À rouvrir **en premier** pour reprendre le projet.
- **V** — **`docs/VERSIONS.md`** — historique des changements **par version** (Keep a Changelog),
  mineure en cours seulement ; les précédentes dans `docs/archives/VERSIONS-vX.Y.md`.
- **É** — **`docs/EVENEMENTS.md`** — mémoire des événements techniques (pièges résolus, décisions
  marquantes) au format Contexte / Erreur brute / Hypothèse / Action / Résultat / Leçon. Sert à ne
  pas re-déboguer deux fois la même chose.
- **C** — **`CLAUDE.md`** (ce fichier) — règles, **pointeurs** vers les trois docs et **routines**.

Deux chemins complètent le dispositif :

- **`docs/SECURITY.md`** — registre des revues de sécurité, une entrée par commit. **Non versionné**,
  jamais poussé, et ses archives par version (`docs/archives/SECURITY-vX.Y.Z.md`) non plus.
- **`.claude/hooks/`** — les garde-fous, **versionnés** : ils arrivent par le clone, et leur source
  ne vit qu'à cet endroit. `docs/SETUP.md` explique ce qu'ils contrôlent et ne les recopie pas — une
  source de hook qui vit à deux endroits dérive, et chez `forge` la copie avait pris 270 lignes
  d'écart avant que quiconque le voie.

**Leur contenu ne se recopie pas ici** — CLAUDE.md ne garde que ces pointeurs et les routines.

**Version** : la source de vérité est **`pyproject.toml`** (ce que lit l'audit du parc), avec un
reflet tenu égal par `tests/test_version.py` : **`anonymator/__init__.py`** (`__version__`, ce que
l'exe affiche dans « À propos »). La page utilisateur `anonymator/nouveautes.md` porte une entrée
par version diffusée, que le build exige (`anonymator/release.py`). Ne jamais stocker le numéro ailleurs comme
autorité ; `AVANCEMENT.md` l'affiche en reflet, `VERSIONS.md` l'historise.

### Principe D² — les deux documentations

En complément d'AVEC (la **mémoire de travail**), le principe **D²** porte la **documentation de
référence** : deux documents tenus **synchronisés avec chaque version** livrée.

- **`docs/documentation-fonctionnelle.md`** — **ce que fait** le produit, du point de vue
  utilisateur, fonctionnalité par fonctionnalité (aucun code).
- **`docs/documentation-technique.md`** — **comment c'est fait** : stack, architecture, et le
  **rôle / fonctionnement des grandes fonctions** de chaque module.

Ces deux docs ne sont pas des snapshots figés : à chaque changement de version, on vérifie qu'elles
reflètent toujours le code livré ; si une doc est absente, on la crée.

### Règles de documentation

- **Une spécification ne se retouche jamais après coup.** C'est un document daté, revu par ce qui a
  été construit après elle. Un écart entre elle et le code s'écrit, se date et se motive dans
  `docs/VERSIONS.md`, à la section de la version qui l'a pris — jamais en corrigeant l'original, qui
  effacerait ce qu'on savait au moment de décider. Ce qui reste exigé est l'inverse du silence :
  aucun écart ne diverge sans être écrit.
- **Jamais de total de tests dans un commentaire** pour attester d'une mesure : « 409 tests sur 409
  verts » se périme au test suivant, et rien ne le signale. Citer un **effet** (« aucun test ne
  tombait »), un **delta** (« 6 fichiers, 65 tests tombent ») ou un **nom de test**. Les trois
  survivent à l'ajout d'un test ailleurs. Garder la date de la mesure, qui la rend rejouable.
- **Aucune donnée personnelle réelle dans un fichier versionné.**
  Ici, c'est la matière même du produit : les exemples (`exemples/`) et les tests ne portent que
  des personnes, IBAN, NIR et sociétés **fictifs**. Un SIREN d'exemple doit être **absent** du
  répertoire Sirene (vérifié sur recherche-entreprises.api.gouv.fr) ; exception assumée :
  `404833048` (réel) reste dans des tests unitaires. L'IBAN et les deux NIR de
  `exemples/texte_demo.txt` ont **volontairement** une clé fausse (voir Décisions).

### Règles de code

- Français pour les commentaires, les libellés d'interface et les messages de commit. Anglais
  pour les identifiants de code.
- **Aucun appel réseau** hors du téléchargement guidé du modèle GLiNER : c'est la promesse du
  produit. Les modèles OCR sont embarqués et imposés explicitement (sinon résolus en ligne).
- **Aucune valeur d'origine dans un journal**, un message d'erreur ou un fichier temporaire. La
  table des pseudonymes vit **en mémoire seulement**.
- Développement piloté par spec puis plan (`docs/superpowers/`), en TDD, exécuté par sous-agents
  avec revue entre chaque tâche (`superpowers:subagent-driven-development`).
- PyMuPDF reste isolé dans `anonymator/files/pdf/`. Une sortie à fuite (valeur en clair dans un
  format produit) est le défaut le plus grave du projet : tout correctif s'accompagne d'un test
  qui relit le fichier produit, et d'un exemple dans `exemples/` nommé dans le mémo de contrôle.
- Tests : `pytest` (offscreen via `tests/conftest.py`) ; `-m integration` pour les vrais modèles,
  désélectionnés par défaut (`addopts` de `pyproject.toml`) — à nommer dans la ligne `T —`.

### Documentation des bibliothèques — Context7

Le code qui appelle une bibliothèque externe s'écrit d'après **sa documentation à la version
installée**, pas d'après la mémoire du modèle : elle date de son entraînement et ignore quelle
version tourne ici.

- **Lire d'abord la version installée** — celle du fichier de verrouillage (`package-lock.json`,
  `poetry.lock`…), ou du fichier embarqué si la bibliothèque est vendorisée. Pas la plage déclarée
  dans `package.json` : `^18.2.0` ne dit pas laquelle tourne.
- **Puis interroger Context7** — `resolve-library-id` pour l'identifiant et les versions indexées,
  `query-docs` avec l'identifiant **versionné** (`/vercel/next.js/v15.1.8`). Version exacte absente
  de l'index → prendre la plus proche, **et l'écrire** dans la réponse.
- **Context7 indisponible** (absent de `claude mcp list`, ou pas `Connected`) → le signaler. Revenir
  en silence à la mémoire du modèle, c'est le défaut que cette règle ferme.
- **Hors de son périmètre** : savoir si une dépendance est à jour. C'est `npm outdated` (ou
  l'équivalent de l'écosystème) ; Context7 ne sert qu'ensuite, à lire ce qui casse entre la version
  installée et la cible.

C'est une routine, et aucun hook ne la vérifie : « la doc consultée était la bonne » est un jugement,
pas une condition mécanique.

### Règle de suivi : un fait, un propriétaire, un budget

Tranché le 2026-09-05 chez `forge`, après mesure : vingt-deux versions avaient porté `SECURITY.md`
à 2 Mo pour 594 entrées de 400 mots en médiane, `AVANCEMENT.md` à 1 950 lignes avant son premier
titre, et la même version se racontait cinq fois. Un fichier de suivi qu'on ne peut plus lire en
entier ne suit plus rien. *(Motif attribué à `forge` ; chez Anonymator, la mesure d'avant la
méthode : `docs/ETAT-PROJET.md` faisait 345 lignes et annonçait encore, le 2026-12-21, une
`v0.10.0` « à builder » trois versions plus tard.)*

- **Chaque fait a un seul propriétaire.** Le message de commit dit *quoi*. `docs/VERSIONS.md` dit
  *quoi, par version* — Ajouté / Modifié / Corrigé en puces, plus les écarts datés.
  `docs/AVANCEMENT.md` dit *où on en est* — version courante, briques, prochaine action, idées
  ouvertes — et **aucun historique**. `docs/EVENEMENTS.md` dit *ce qu'un diagnostic a appris*.
  `docs/SECURITY.md` dit *ce qui est ouvert* et tient le registre des revues. Le **récit** d'une
  version — le pourquoi, les mesures, ce qu'on a essayé — vit dans son plan ou sa conception datés
  sous `docs/superpowers/`, et nulle part ailleurs.
- **Budgets, en lignes non vides, tenus par le contrôle 4 du garde-fou** : une entrée de
  `docs/SECURITY.md` tient en **une ligne** quand il n'y a rien à signaler
  (`### date — sujet — RAS`) et en **15 lignes** sinon ; une section de `docs/VERSIONS.md` en
  **40** ; `docs/AVANCEMENT.md` en **250** au total. Un budget dépassé bloque le commit, il ne se
  négocie pas dans l'entrée.
- **Rotation à chaque version.** La clôture de vX.Y.Z déplace les entrées du registre vers
  `docs/archives/SECURITY-vX.Y.Z.md` (gitignoré comme lui) et n'y laisse que l'entrée de clôture.
  Ces archives se lisent **à la demande**, par recherche texte, et ne s'importent jamais par `@` :
  ce qui reste à traiter est reporté dans « Points ouverts », que le registre garde d'une version
  à l'autre.
  `AVANCEMENT.md` n'ouvre pas de « Faites » : ce qui est livré est dans `VERSIONS.md` et dans git.
- **Rotation à chaque mineure pour `VERSIONS.md`.** `docs/VERSIONS.md` ne porte que la mineure en
  cours — X.Y.0 et ses correctives. La release X.Y.0 déplace les sections de la mineure précédente
  A.B, **telles quelles**, vers `docs/archives/VERSIONS-vA.B.md` (**versionné**, à l'inverse du
  registre : l'historique du produit est public) et ajoute la ligne de l'archive à l'index en bas du
  fichier. Un renvoi à une version passée la nomme (« VERSIONS 1.3.0 ») : l'index dit où la lire.
- **Ce qui reste en prose** : `docs/EVENEMENTS.md`, et les plans. C'est là que le raisonnement a de
  la valeur, parce qu'on y revient pour ne pas refaire.

### Routines à appliquer de moi-même (sans qu'on me le demande)

- **Bug non trivial corrigé** (diagnostic non évident au premier coup d'œil) → ajouter une entrée à
  `docs/EVENEMENTS.md` au format Contexte / Erreur **brute** / Hypothèse / Action / Résultat /
  Leçon. Les typos et ajustements triviaux n'y vont **pas**.
- **Nouvelle version décidée** → bumper l'autorité de version et ses reflets, ajouter la section
  correspondante dans `docs/VERSIONS.md` (≤ 40 lignes), refléter la version dans
  `docs/AVANCEMENT.md` (≤ 250 lignes), **tourner le registre** vers
  `docs/archives/SECURITY-vX.Y.Z.md`, **et appliquer D²** — le tout dans le commit de release
  (`release: vX.Y.Z`). Le garde-fou refuse la publication tant que l'archive n'existe pas.
  **Avant d'écrire la section** → relancer la suite **en one-shot** sur l'état qu'on publie
  (`npm test`, `pytest`… — jamais le watcher, qui ne rejoue que les tests affectés), puis reporter
  son résultat dans la **ligne `T —`** de la section, **runner et périmètre nommés** :
  `T — vitest : 412 tests, 0 échec, AAAA-MM-JJ.` ou `T — pytest : 128 tests hors integration,
  0 échec, AAAA-MM-JJ.` Le périmètre n'est pas décoratif — un test désélectionné par un marqueur
  n'apparaît pas dans le rapport, qui reste vert et muet. Projet sans suite → `T — n/a — <motif>`,
  le motif réécrit à chaque version. Le garde-fou refuse la publication sans cette ligne.
  **Release X.Y.0 (mineure ou majeure)** → passer d'abord le check de version
  (skill `/cap4:appli-check-version`, mode `release`) : ses vulnérabilités
  vont dans l'entrée du registre, son résultat dans la ligne R du rapport. Une corrective X.Y.Z
  s'en dispense, et l'écrit. **Et archiver la mineure close** : ses sections de `docs/VERSIONS.md`
  partent, sans retouche, dans `docs/archives/VERSIONS-vA.B.md`. Le garde-fou refuse la publication
  tant qu'une section d'une autre mineure reste dans `VERSIONS.md`, ou que l'archive ne porte pas
  la dernière version de la mineure close.
- **Feature terminée, nouvelle demande, ou idée écartée** → mettre à jour `docs/AVANCEMENT.md`.
- **Revue sécurité avant chaque commit** → analyser le diff (`git diff HEAD`) selon la grille de
  `docs/SECURITY.md`, puis y consigner une entrée datée (registre **interne, gitignoré** — jamais
  poussé). Le garde-fou `.claude/hooks/commit-gate.sh` **bloque le commit** tant que ce n'est pas
  fait, et il mesure une revue **par diff**, pas une par jour : une entrée datée d'aujourd'hui peut
  très bien couvrir un autre commit. La routine reste **due même si le hook est absent** (machine
  neuve, `/hooks` non approuvé).
- **État de production écrit dans `docs/AVANCEMENT.md`** → le **lire**, jamais l'écrire de mémoire.
  C'est la classe d'erreur qui s'est produite cinq fois chez `forge`.
- **Hook modifié** — c'est-à-dire : le fichier `.claude/hooks/commit-gate.sh` ou
  `banc-gate.sh` vient d'être **édité**. Ni à un commit, ni à une release, ni à une majeure :
  **uniquement quand le code du garde-fou lui-même change**, ce qui n'arrive que dans deux cas —
  une garde s'est révélée fautive et on la corrige, ou le kit a publié une version qu'on recopie.
  Un projet qui se contente d'utiliser la méthode ne déclenche **jamais** cette routine.
  → passer **les deux vérifications**, dans cet ordre : le banc
  (`bash .claude/hooks/banc-gate.sh .claude/hooks/commit-gate.sh`, `rouges : 0`), puis la **mutation
  d'une garde** — sa condition remplacée par `if false; then` sur une copie — qui doit faire rougir
  **une** assertion, et elle seule. Les hooks sont versionnés : il n'y a plus de copie à reporter
  ailleurs, et c'est délibéré — chez `forge`, la copie que `SETUP.md` portait « comme seule source »
  avait divergé de 270 lignes du hook réel.
- **`.claude/settings.json` modifié** — matcher, `command`, ou le filtre `if` du handler Bash.
  **Le banc n'a aucune prise là-dessus** : il envoie son JSON au hook, jamais à Claude Code, donc il
  reste vert sur un garde-fou que plus rien ne lance. → passer le geste **(e) du §4.7 de
  `docs/SETUP.md`** : une commande ordinaire qui ne lance pas le hook, un `git commit` qui bloque.
  C'est le seul geste qui attrape un garde-fou intégralement désarmé.

#### Rapport de fin de release (format imposé)

À **chaque** release, clore par ce bloc, **exactement** dans cet ordre et ce libellé. Cocher ce qui
a été fait ; pour une brique non concernée, l'écrire (« n/a — … ») au lieu de la retirer, pour
prouver qu'elle a été considérée.

```
Méthode projet appliquée (release vX.Y.Z)
- Version : <autorité> + <reflets> → X.Y.Z.
- V — VERSIONS.md : section X.Y.Z (Ajouté / Modifié / Corrigé), ≤ 40 lignes ; mineure A.B archivée vers docs/archives/VERSIONS-vA.B.md  [ou : n/a — corrective X.Y.Z].
- A — AVANCEMENT.md : version, date, tableau, prochaine action ; ≤ 250 lignes.
- É — EVENEMENTS.md : entrée (…)  [ou : n/a — pas de diagnostic non trivial].
- D² — documentation-fonctionnelle.md §X et documentation-technique.md (fonction) mises à jour  [ou : n/a — sans impact].
- T — Tests : <runner> : N tests <périmètre>, 0 échec, AAAA-MM-JJ  [ou : n/a — <motif>]. Repris tel quel en ligne « T — » de la section VERSIONS.md.
- S — SECURITY.md : revue du diff consignée, registre tourné vers docs/archives/SECURITY-vX.Y.Z.md.
- R — Revue de code : `/code-review` passé sur le diff de la version, findings traités ou notés  [ou : n/a — diff sans code].
- R — Check de version (mode release) : fraîcheur : N écarts majeurs (…), M vulnérabilités au registre  [ou : à jour]  [ou : n/a — corrective X.Y.Z].
```

**Ce bloc va deux fois : dans le message du commit `release:`, et recopié en entier dans la réponse
qui clôt la release, en bloc de code, avec toutes ses lignes (celles en « n/a » comprises).** Dans le
commit seul, l'utilisateur ne le voit pas : il ne peut pas vérifier que chaque temps de la méthode a
été passé.

Compléter par une **preuve de vérification** (les tests, **et** une mesure ou une capture si l'UI
est touchée — pas seulement les tests), la liste des fichiers modifiés, et l'état commit
(**ne commiter que sur demande** ; proposer le message `release: vX.Y.Z — …` sinon).

## Décisions de cadrage (validées)

Reprises de `docs/ETAT-PROJET.md` (archivé le 2026-12-21). Elles ne se rediscutent pas sans raison neuve.

- **Masquage non réversible par défaut** ; pseudonymes numérotés (`[PERSONNE_1]`…) livrés en `v0.11.0`,
  table **en mémoire seulement**. Relais Anthropic / vault : hors périmètre.
- Détection floue = **GLiNER** (pas Ollama) ; substitution **déterministe** (« le code dispose »).
- **Deux marques diffusées, thème verrouillé** : **Cum'Anonyme** (CUMA vert) et **CAP'nonyme** (CAP bleu).
  L'exe force son thème et **masque le sélecteur** (verrou UI seulement ; les 2 thèmes restent dans le binaire).
  Un mode **dev** non verrouillé garde le sélecteur (non diffusé). Titres Space Grotesk, texte Inter.
- Couleurs **fonctionnelles** par type d'entité = jeu **fixe** (indépendant du thème).
- **Types actifs par défaut** (source : `anonymator/config/entities.json`) : tout est actif **sauf le BIC**
  (bruyant sur un FEC ; activable dans les Paramètres). Le **code postal** est actif depuis la `v0.7.0`
  (quasi-identifiant), l'**URL** depuis la `v0.9.0` (y compris la forme « www.… » et la cible des liens).
  `MASK` est un pseudo-type réservé au forçage manuel.
- **ORG masqué par défaut** (banques incluses).
- **Règles métier utilisateur** : moteur **symétrique** `keep` (allow-list) / `mask` (force-list → `[REGLE-INTERNE]`),
  par **motif** (simple avec jokers, ou regex expert), éditables **sans toucher au code** et **partageables**.
- **Tableaux : on raisonne par colonne**, pas par cellule. Plan `TYPED` / `TEXT` / `SKIP` calculé par `columns.py`,
  avec garde-fous plein-cadre, garde « identifiant » et cardinalité à deux critères. Une colonne `SKIP` est
  tout de même lue par les règles déterministes (seul le NER en est écarté), et les intitulés de colonne
  passent à la détection. L'hypothèse « première ligne = en-têtes » est **tranchée par l'utilisateur**
  (`csv.Sniffer` est instable), par feuille en XLSX.
- **Un forçage manuel de colonne prime sur le référentiel** : `detect_column(..., force=True)` court-circuite
  `is_active`, le menu propose **tous** les types (inactifs signalés) plus le pseudo-type neutre `MASK` → `[MASQUÉ]`,
  jamais produit par la détection auto. Les règles « conserver » restent prioritaires.
- **GLiNER non bloquant** : l'app démarre toujours ; sans le modèle → **mode dégradé** (règles déterministes seules +
  bannière). Téléchargement guidé (barre % réelle) depuis l'accueil ou Paramètres ; reprise sans redémarrage.
- **GLiNER tronque > ~384 tokens** : découper le texte **avant** le NER (piège rencontré sur PDF).
- **Exe windowed** : `sys.stdout`/`sys.stderr` sont `None` → garde-fou dans `anonymator/__main__.py`.
- **PDF** : PDF **natifs uniquement** (refusés dès qu'**une** page est scannée ou en texte vectorisé ;
  contournement : exporter en `.png` et passer par le mode Image). Le texte des **images posées dans les
  pages** est lu par l'OCR de l'écran Image (`files/pdf/image_ocr.py`) et passe en revue comme le reste ; le
  caviardage n'efface que la zone visée dans le bitmap. Sans moteur OCR, les images sont retirées du PDF
  caviardé (comptées au rapport d'audit). Une image sans texte (photo) reste : zone manuelle. **2 modes** (rédaction juridique = destruction réelle via PyMuPDF + extraction texte), **revue visuelle
  obligatoire** avant destruction ; propagation tout-document des valeurs confirmées + ordre de lecture.
  PyMuPDF isolé dans `anonymator/files/pdf/`.
- **Office .docx/.pptx** : remap mutualisé, **revue par liste d'entités** (pas de rendu visuel), couverture cœur +
  périphérique, **purge systématique des métadonnées** d'identité tracée dans l'audit.
- **Images** : OCR **RapidOCR** (PP-OCRv6 ONNX), modèles **embarqués** dans l'exe (~32 Mo) et
  **imposés explicitement** — laissés par défaut ils seraient résolus via un hébergeur externe,
  ce qui casserait la promesse « aucun appel réseau ». Licence Apache-2.0 **code et poids**,
  sans clause non commerciale ; contrairement à GLiNER ils sont *redistribués*, d'où
  `third-party-licenses/Apache-2.0.txt`. `onnxruntime` était déjà embarqué via `gliner`.
  **Promesse : l'application propose, l'utilisateur valide** — jamais « tout a été vu ». Revue
  obligatoire (`run_redact` rend `None` sans session) et **tracé manuel** de zones, qui rend la
  fonction utile même quand l'OCR échoue. Caviardage **mot à mot** par **écrasement des pixels**, purge EXIF
  (GPS compris). Limite assumée et annoncée : une mise en page en colonnes est lue entrelacée.
- **Jeu de démonstration : un exemple par module.** `texte_demo.txt` (Texte), `clients_demo.csv`
  et `.xlsx` (Fichier), `compte_rendu_reunion_demo.pdf` et `note_dossier_capture_demo.pdf` (PDF, le second avec une capture collée, généré par `scripts/make_demo_pdf_images.py`), `capture_mail_demo.png` (Image,
  régénérable par `scripts/make_demo_image.py`). **L'IBAN et les deux NIR de `texte_demo.txt`
  ont volontairement des clés de contrôle fausses** (décision du 2026-10-05) : ils démontrent le
  comportement « clé non conforme » — pointillé, mention, case décochée — qui est le plus
  déroutant de l'outil et que mieux vaut rencontrer sur un exemple que sur son propre fichier.
  **Ne pas les « corriger ».**
- **Valeurs à clé de contrôle fausse : même traitement sur les quatre écrans** — surlignage en
  pointillé, mention explicite, case décochée. La session (`SpatialReviewSession`) en porte la
  logique ; chaque écran doit afficher la mention. ⚠️ Le libellé de la liste est **décoré**, la
  valeur brute vit dans `Qt.UserRole` : lire `item.text(0)` casse le décochage.
- **Sessions de revue** : une hiérarchie unique (`ReviewSessionBase` → `TabularReviewSession` → CSV/XLSX,
  plus `OoxmlReviewSession` et `SpatialReviewSession`), `_index()` **rejouable** (aucun compte différentiel),
  et `apply_and_save(out_path)` commun — l'écran n'a pas à connaître le format.
- **Licence** : **AGPL-3.0** (imposé par PyMuPDF) → repo public + `LICENSE` AGPL ; **pas** de licence commerciale
  Artifex. Versionnage : **tag `vX.Y.Z` par release**, pas par commit ; `__version__` unique lu par l'UI.
  **On ne diffuse que des builds faits depuis un tag** (correspondance source/binaire, AGPL art. 6).
  GLiNER `urchade/gliner_multi-v2.1` = Apache-2.0 (usage commercial OK).
- **macOS** : arm64 uniquement, macOS 11+, pas de notarisation tant que la diffusion reste restreinte.
- **Pas d'installeur Windows ni de signature de code** (décision du 2026-12-03, voir « Tranché » dans `docs/AVANCEMENT.md`).
- **Neutralité de marque dans la doc commune** : la doc utilisateur et le `README.md` ne nomment
  **jamais** Cum'Anonyme ni CAP'nonyme, parlent du « projet Anonymator » et désignent l'exécutable
  comme « le `.exe` à la racine du dossier dézippé, qui porte le nom de votre édition ». Les
  captures de `docs/img/` sont des visuels CAP, inutilisables telles quelles dans un document commun.

## Architecture

```
 UI PySide6 (ui/)  ── écrans Texte · Fichier · PDF · Image · Réponse de l'IA · Réglages · Règles
      │  workers QThread (aucun traitement long dans le thread UI)
      ▼
 sessions de revue (core/)  ── l'utilisateur valide avant toute écriture
      │
      ▼
 pipeline (pipeline.py) = déterministe (regex + clés) ∥ NER GLiNER (ner.py, paresseux, optionnel)
      │                     → merge → règles utilisateur → masquage / pseudonymes
      ▼
 formats (files/) : csv·xlsx · ooxml (docx/pptx) · pdf (PyMuPDF, isolé) · image (RapidOCR embarqué)
```

**Principe d'isolation** : tout reste sur le poste. Le seul accès réseau est le téléchargement
guidé du modèle GLiNER ; l'application démarre et fonctionne sans lui (mode dégradé).

## Structure des fichiers

```
anonymator/
  model.py            Entity (dataclass span)
  validators.py       Luhn, IBAN mod97, NIR, BIC (pays ISO), code postal FR
  deterministic.py    détecteurs regex+checksum -> Entities
  secrets_detect.py   heuristique d'entropie (mots de passe/secrets)
  textnorm.py         normalisation de texte pour la détection
  merge.py            résolution des chevauchements (déterministe > confiance > longueur)
  ner.py              NerDetector (protocole), FakeNer (tests), NullNer (mode dégradé), GlinerDetector (réel, torch paresseux)
  dedup.py            détecte une fois par valeur unique
  referential.py      référentiel JSON (anonymator/config/entities.json)
                      active_codes() = détection auto ; forceable_codes() = forçage manuel (inclut les inactifs + MASK)
  user_rules.py       règles métier utilisateur (keep/mask par motif, mode simple/regex)
  pipeline.py         detect(text, ner, ref) : déterministe ∥ NER -> merge
                      detect_column(value, etype, ref, force=False) : cellule d'une colonne typée
  anonymize.py        apply_masking(text, entities, ref) -> texte [CATÉGORIE]
  output_naming.py    <nom>_ano_AAAAMMJJHHMMSS.<ext>
  brand.py            marque = surcouche thème + nom produit (CAP / CUMA / dev)
  brands/             cap.py, cuma.py : points d'entrée verrouillés (build paramétré)
  files/              encoding, csv_io, columns (plan TYPED/TEXT/SKIP par colonne), txt_io,
                      xlsx_io + xlsx_parts (scan_workbook / apply_workbook), anonymize_file (orchestrateur + dispatcher)
    textlayer.py      couche de texte positionné : WordBox / PageText / PageScan + mapping entité→rectangles
                      + propagation. Aucune dépendance de format : un PDF natif l'extrait, un OCR la reconstruit.
    coverage.py       registre des périmètres par format (ooxml + image), lu par PerimetreCard
    pdf/              pdf_io, extract, mapping, redact (caviardage réel PyMuPDF), render, propagate
                      (extract/mapping/propagate ré-exportent textlayer)
    image/            ocr (protocole OcrEngine + FakeOcr / NullOcr / RapidOcrEngine, modèles embarqués imposés,
                      réduction au-delà de 2000 px), layout (ordre de lecture depuis les boîtes OCR), image_io
                      (décodage, orientation EXIF appliquée AVANT purge, scan_image, anonymize_image_redact),
                      redact (écrasement des pixels), __init__ (COVERAGE_IMAGE)
    ooxml/            docx_io, pptx_io, scan, run_remap, text_unit, xml_parts, metadata (purge)
  report/audit.py     AuditReport (agrégation + export CSV/JSON) — brique moteur, PAS exposée dans l'UI
  core/               model_status (dispo/taille cache GLiNER), model_download (DL HuggingFace + progression),
                      chunking, risk,
                      review_session_base -> tabular_review_session -> file_review_session (CSV) / xlsx_review_session,
                      review_session (texte), ooxml_review_session,
                      spatial_review_session (PDF + image ; pdf_review_session ré-exporte)
  ui/                 PySide6 : main_window (démarrage non bloquant, thème piloté par marque),
                      home_screen, settings_screen, rules_screen, about_screen / about (mentions AGPL + contact),
                      registration (invitation à s'enregistrer), text_screen, file_screen (grille, pagination,
                      sélecteur de feuille, menu d'en-tête de colonne), pdf_screen, image_screen,
                      spatial_canvas (aperçu + overlays + zoom ; pdf_canvas ré-exporte),
                      workers QThread (text_analyze, file_scan/anonymize, xlsx_scan, ooxml_scan, pdf_scan,
                      image_scan, download), model_loader, preferences, colors, entity_meta, icons, theme, components/
tests/                un fichier de test par module (TDD), 122 fichiers
exemples/             jeu de démonstration à données fictives, un exemple par module (voir « Décisions »),
                      un fichier par point du mémo de contrôle, et trois documents réalistes (contrat .docx,
                      bulletin de paie .pdf, FEC .txt) ; README.md décrit chaque fichier ; copié à la racine
                      du dossier distribué par build.ps1 ; couvert par test_demo_dataset.py et
                      test_demo_documents.py
html/index.html       landing page Cum'Anonyme
scripts/              build.ps1 (Windows, zip par marque), build.sh + make_icns.sh (macOS), make_ico.py,
                      make_demo_image.py
.github/              workflows/build-macos.yml (runner macos-14 arm64) ; cap4-reports.json (reports de mise à jour, CAP⁴)
.claude/              hooks/ (commit-gate, banc-gate, banc-config-anonymator) + settings.json : garde-fous CAP⁴
docs/                 AVANCEMENT, VERSIONS, EVENEMENTS, SETUP (méthode CAP⁴), RELEASE.md,
                      documentation-fonctionnelle/-technique (D²), DOCUMENTATION.md (en retard, v0.5.1),
                      installation-gliner.md, img/ (captures 0.5.1, visuels CAP),
  superpowers/        specs/ et plans/ de chaque chantier
  archives/           anciens handoffs, ETAT-PROJET-2026-12-21.md (ancien point de reprise), VERSIONS-vA.B.md
                      des mineures closes ; SECURITY-v*.md (gitignorés)
```

## Pièges connus de ce projet

- **Plusieurs PC et sessions parallèles** : le projet est travaillé depuis plusieurs machines, et parfois par
  plusieurs sessions Claude en même temps. Avant de partir : `git fetch && git log --oneline origin/main -3`.
  Avant de conclure que « tout est poussé » :
  `git for-each-ref --format='%(refname:short)|%(upstream:short)' refs/heads` (montre les branches **sans distant** ;
  un correctif a dormi ainsi sur une branche locale jamais poussée en septembre).
- **Python** : sur la machine d'origine, `python`/`python3` sont des stubs Windows Store → toujours
  `.venv/Scripts/python`. Recréer le venv si besoin :
  `py -3.14 -m venv .venv` puis `.venv/Scripts/python -m pip install -r requirements.txt -c constraints.txt`.
- **Version de Python** : venv en **3.14** depuis le 2026-07-29. Les versions sont figées dans `constraints.txt`
  (PySide6 6.12 fait planter les tests au hasard) : vérifier la disponibilité des wheels `cp3XX`
  (torch, PySide6, PyMuPDF, gliner) avant de sauter de version, puis mettre ce fichier à jour.
- **OpenCV, à vérifier juste après chaque `pip install -r`** : `rapidocr` tire `opencv-python` (variante complète,
  plugins Qt, conflit avec PySide6 sous PyInstaller). Les deux variantes écrivent le même dossier `cv2` et ne
  cohabitent pas. Seul `opencv-python-headless` doit rester :
  `pip uninstall -y opencv_python` puis `pip install --force-reinstall --no-deps opencv-python-headless`.
- **Le `.venv/` n'est pas dans git**. À recréer sur chaque machine.
- **pCloud** : le dossier de travail est synchronisé par pCloud. Exclure `.venv/` de la synchro (fait côté client
  sur la machine d'origine). Le `.git` synchronisé peut changer en cours de session, voire **disparaître**
  (constaté le 2026-07-29) : remède = `git clone` du remote ailleurs, puis recopier son `.git/` dans le dossier
  de travail. Après un build complet le dossier contient ~3,9 Go non versionnés (`.venv`, `dist`, `build`) ;
  `build/` est un cache supprimable.
- **Fins de ligne** : certains blobs ont été poussés en CRLF depuis une autre machine → des fichiers apparaissent
  modifiés alors que `git diff` est vide. Ne pas les committer ; nettoyer un jour d'un coup avec
  `git add --renormalize .`.
- **Lancer les tests** : `.venv/Scripts/python -m pytest -q`. Plateforme offscreen gérée par `tests/conftest.py`.
  Tests d'intégration (vrais modèles) : `-m integration`.
- **Lancer l'appli** : `.venv/Scripts/python -m anonymator` (mode dev, sélecteur de thème actif).
- **Builder les exes** : `scripts/build.ps1 cap|cuma|dev|all` (~4 min par marque). L'archive est nommée d'après
  `__version__` et **le script supprime l'archive existante** avant de la recréer : **bumper la version avant de
  builder une marque**, sinon on écrase des binaires déjà diffusés. **Ne pas rediriger la sortie avec `2>&1`** :
  sous PowerShell 5.1, les `INFO` de PyInstaller sur stderr deviennent des erreurs et le build avorte.
- **Commits sous PowerShell** : passer par `git commit -F <fichier>` ; les guillemets dans un `-m` cassent
  le passage d'argument.
- **Petits pièges de code** : `Referential()` n'existe pas, utiliser `Referential.load_default()` ;
  `set_overlays(entity_rects, manual_rects, unconfirmed_rects)` attend les manuelles **avant** les non confirmées
  (inverser n'erre pas, ça affiche le mauvais style) ; `isVisible()` d'un widget enfant est faux tant que la
  fenêtre parente n'est pas affichée (appeler `.show()` dans les tests d'overlay) ; `sed` avec `#` comme
  délimiteur sur un motif contenant `#` corrompt le fichier en silence.
- **Remote** : `https://github.com/gudr-perso/Anonymator.git`, branche `main`.
- **Pousser** : il faut le compte **`gudr-perso`** (le compte `gudr-cuma` reçoit un `403`). Si besoin :
  `git remote set-url origin https://gudr-perso@github.com/gudr-perso/Anonymator.git`
- **Convention** : une branche `feat/...` (ou `fix/...`) par chantier, fusion dans `main` après revue, puis push.
- **Release** : procédure `docs/RELEASE.md`, plus la routine « Nouvelle version décidée » ci-dessus ;
  tag `vX.Y.Z` puis build **depuis le tag**. Le cloud ne peut pas pousser de tag : il se pose depuis le
  PC (Remote Control) ou par Guillaume.
- **Sessions cloud et registre de sécurité (2026-12-21)** : `docs/SECURITY.md` est gitignoré, donc
  absent de chaque clone frais, et le garde-fou bloque alors tout commit. Sa copie de travail vit
  dans les fichiers du projet Claude (`/mnt/project-files/cap4/SECURITY.md`, ses archives à côté) :
  la recopier dans `docs/` avant le premier commit, et l'y reverser après le dernier. Sans ce
  dossier, le recréer depuis `docs/SETUP.md` §5 et reporter la grille.
