# Versions 0.10 — Anonymator

Sections déplacées telles quelles depuis l'historique de `docs/RELEASE.md` lors de
l'installation de la méthode CAP⁴ (2026-12-21) ; seul le titre a pris la forme `## [X.Y.Z]`.

## [0.10.0] — 2026-12-03 (taguée, pas encore buildée)

Version mineure : **lecture des images posées dans les PDF**, nouveaux refus
pour les PDF qui sortiraient sans masquage, et une série de correctifs de
l'interface. Embarque aussi les deux écarts assumés de la `v0.9.1`.

> **Fiabilité du masquage PDF.** Jusqu'à la `v0.9.1`, le texte contenu dans une
> image posée dans une page (capture collée, tampon, logo avec coordonnées) et
> le texte vectorisé (lettres dessinées en tracés) sortaient **en clair**, sans
> avertissement. Ils sont désormais lus ou refusés.

### PDF

- **Texte des images lu par OCR** (PR #7) : le moteur RapidOCR de l'écran Image
  lit les images posées dans les pages ; ce qu'il trouve est proposé à la revue
  et caviardé dans les pixels de l'image. Sans moteur OCR, les images sont
  retirées du PDF caviardé plutôt que laissées intactes.
- **Texte vectorisé refusé** (PR #7) : une page dont le texte n'est que du
  dessin ne peut pas être analysée ; le PDF est refusé au lieu de sortir sans
  masquage.
- **PDF mixte refusé** (PR #2) : un PDF est refusé dès qu'une de ses pages est
  scannée. Limite connue : faux refus possible sur une page de garde avec image
  de fond et titre court.
- Exemple `exemples/note_dossier_capture_demo.pdf` (capture collée dans une
  page), régénérable par `scripts/make_demo_pdf_images.py`.

### Interface

- **Bouton « Remise à zéro »** (PR #8) dans les écrans Texte, Fichier, PDF et
  Image : après confirmation, l'écran est reconstruit à neuf, comme à
  l'ouverture de l'application. Grisé pendant un traitement.
- **Seconde analyse** (PR #3) : dans les écrans Texte, PDF et Image, un second
  clic sur « Analyser » plantait (« Internal C++ object already deleted »).
- **Réglages** (PR #9) : un second téléchargement du modèle après une erreur,
  ou la fermeture de l'application après un téléchargement terminé, plantaient
  de la même façon. Le traitement est désormais commun à tous les écrans
  (`anonymator/ui/worker_owner.py`).
- **Clés non conformes sur l'écran Image** : une valeur à clé fausse (IBAN,
  NIR…) décochée affiche désormais la mention « ⚠ clé non conforme », comme
  ailleurs.
- `exemples/texte.txt` renommé `texte_demo.txt`.

### Installation et CI

- **`constraints.txt`** (PR #1, #6) fige les dépendances, PySide6 en 6.11.2 :
  la 6.12 fait planter la suite de tests au hasard. Installer avec
  `pip install -r requirements.txt -c constraints.txt`. La CI macOS l'utilise.

**Tests** : 877 verts sous Linux, 8 d'intégration désélectionnés.
**Composants embarqués** : à relever au build (`pip list --format=freeze`).
