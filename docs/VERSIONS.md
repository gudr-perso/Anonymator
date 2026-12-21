# Versions — Anonymator

Format [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/).
La source de vérité du numéro de version est `pyproject.toml`, reflété par `anonymator/__init__.py`.
Le texte destiné à l'utilisateur est dans `anonymator/nouveautes.md` ; ce fichier porte le détail.

> **Le garde-fou cherche la ligne `## [X.Y.Z]` exactement.** Ne pas la décorer : pas de `v`
> devant le numéro, pas de texte avant le crochet. La date se met après, sur la même ligne.
>
> **Ce fichier ne porte que la mineure en cours** — X.Y.0 et ses correctives. À la release
> X.Y.0, les sections de la mineure précédente A.B partent **telles quelles** dans
> `docs/archives/VERSIONS-vA.B.md` (versionné), et l'index du bas gagne une ligne. Le garde-fou
> refuse la publication tant que ce n'est pas fait.

**Composants embarqués.** `requirements.txt` n'exprime que des minima (`>=`) : deux builds d'un même tag ne
sont pas garantis identiques. Ce fichier et ses archives sont donc le **seul enregistrement de
ce qui a réellement été livré** — état du modèle et des composants tiers au
moment du gel, version par version.

Régénérer l'inventaire de l'environnement courant :
`.venv/Scripts/python -m pip list --format=freeze`

Pour reconstruire un environnement avec ces versions, `constraints.txt` fige la
pile du relevé v0.8.0 (plus `rapidocr` 3.9.2) :
`.venv/Scripts/python -m pip install -r requirements.txt -c constraints.txt`.
Sans lui, PySide6/shiboken6 6.12 est tiré et la suite de tests plante au hasard.

Historique antérieur à la méthode CAP⁴ (installée le 2026-12-21) : les sections ci-dessous et les
archives ont été déplacées telles quelles de `docs/RELEASE.md` ; seul leur titre a pris la forme
`## [X.Y.Z]`. Elles n'ont pas de ligne `T —`, qui n'existait pas encore.

## [Non publié]

### Ajouté
### Modifié

- Boutons secondaires posés sur la grille (Réponse de l'IA, Texte) dessinés comme des boutons
  (PR #42).
- Méthode CAP⁴ v3.11.0 installée : garde-fous `.claude/hooks/`, fichiers AVEC, registre de
  sécurité local ; `docs/ETAT-PROJET.md` archivé, historique sorti de `docs/RELEASE.md`.

### Corrigé

---

## [0.13.1] — 2026-12-13

Correctif, issu du test macOS de la `v0.13.0` (issue #34). Texte utilisateur dans
`anonymator/nouveautes.md` ; détail dans chaque PR.

- **macOS, seconde fenêtre** (PR #36) : `multiprocessing.freeze_support()` dans les
  points d'entrée ; le téléchargement du modèle ne relance plus l'application, et le
  `resource_tracker` se termine avec elle.
- **Stoplist « Ne jamais masquer »** (PR #37, #40) : `anonymator/config/ner_stoplist.json`
  est embarqué par le `.spec` ; absent, un avertissement est écrit au journal.
- **Notice macOS** (PR #35, #38) : lever la quarantaine avant de ranger l'app dans
  Applications ; cas `No such file` (glisser l'app dans le Terminal).

**Composants embarqués** : à relever au build (`pip list --format=freeze`).

## [0.13.0] — 2026-12-06

Version mineure : **détection plus juste**, et nom du fichier produit masqué.
Texte utilisateur dans `anonymator/nouveautes.md` ; détail dans chaque PR.

- **Nom du fichier produit** (PR #27) : masqué comme le contenu (nom, société,
  numéro). Interrupteur dans Réglages, allumé par défaut.
- **Faux positifs** (PR #28) : pronoms, fonctions, titres de sommaire, noms de
  fichiers et lignes de sommaire ne sont plus pris pour des personnes ou des
  mots de passe ; tabulation et retour à la ligne séparent les mots en docx/pptx.
- **Nom de famille seul, BIC, villes** (PR #29) : nom seul masqué quand la
  personne est reconnue ailleurs (homonyme « à vérifier ») ; BIC masqué quand
  « BIC » ou « SWIFT » l'annonce ; villes en `[VILLE_x]`, type coupable dans
  les Réglages.

**À valider avec le vrai modèle** : point 19 du mémo (faux positifs) et les
villes sur `exemples/texte_demo.txt`.

**Composants embarqués** : à relever au build (`pip list --format=freeze`).

## Versions précédentes

- [0.12](archives/VERSIONS-v0.12.md) — 0.12.0, 2026-12-04.
- [0.11](archives/VERSIONS-v0.11.md) — 0.11.0, 2026-12-03.
- [0.10](archives/VERSIONS-v0.10.md) — 0.10.0, 2026-12-03.
- [0.9](archives/VERSIONS-v0.9.md) — 0.9.0 à 0.9.1, 2026-09-30.
- [0.8](archives/VERSIONS-v0.8.md) — 0.8.0 à 0.8.1, 2026-09-22.
- [0.6](archives/VERSIONS-v0.6.md) — 0.6.0, 2026-09-02.
- Avant la 0.6 : pas d'inventaire des composants ; l'historique fonctionnel est porté par les tags `v0.2.0` → `v0.5.1` et le journal git.

---

<!-- Gabarit d'une section publiée :

## [0.1.0] — AAAA-MM-JJ

Une ou deux phrases sur ce que la version apporte, et sur ce qui a été mesuré.

T — pytest : N tests hors integration, 0 échec, AAAA-MM-JJ.

### Ajouté
### Modifié
### Corrigé
-->
