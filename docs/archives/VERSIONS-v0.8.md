# Versions 0.8 — Anonymator

Sections déplacées telles quelles depuis l'historique de `docs/RELEASE.md` lors de
l'installation de la méthode CAP⁴ (2026-12-21) ; seul le titre a pris la forme `## [X.Y.Z]`.

## [0.8.1] — 2026-09-22

Correctif d'affichage, **remplace la v0.8.0** (dont les archives n'ont pas été
diffusées).

- **Invitation à s'enregistrer, édition CUMA** : le premier paragraphe était
  coupé en haut et en bas. Le titre « Bienvenue dans Cum'Anonyme », plus large
  que les paragraphes, élargissait le dialogue ; la hauteur du paragraphe était
  alors calculée pour cette largeur (2 lignes) au lieu de sa largeur réelle
  (3 lignes). Test ajouté pour les deux éditions.
- Espace insécable dans « (1 minute) ».

**Tests** : 715 verts, 1 d'intégration désélectionné. Composants embarqués
identiques à la v0.8.0 (même environnement de build).

## [0.8.0] — 2026-09-22

Release **fonctionnelle** : invitation à s'enregistrer. Le traitement des
fichiers est strictement inchangé — mêmes entrées, mêmes sorties qu'en v0.7.0.

### Invitation à s'enregistrer

- Au **premier lancement**, un dialogue propose de s'enregistrer : « M'enregistrer »,
  « Plus tard », « Ne plus demander ». Jamais bloquant ; une seule relance, au
  5ᵉ lancement, puis plus rien. Les installations existantes le verront au
  premier lancement de la v0.8.0.
- « M'enregistrer » ouvre le **formulaire Notion de l'édition** dans le
  navigateur par défaut. **L'application n'effectue aucun appel réseau** : la
  promesse « aucune donnée ne quitte votre machine » reste vraie telle quelle
  (garde-fou : `tests/test_registration.py` vérifie qu'aucune bibliothèque
  réseau n'est importée).
- **Un formulaire par édition** (`Brand.form_url`) : CAP'nonyme et Cum'Anonyme
  ne partagent pas leur formulaire. Une édition sans formulaire n'affiche ni
  l'invitation ni le bouton « Nous contacter ».
- Choix mémorisé dans `preferences.json` (`registration`, `launch_count`).

Pourquoi une invitation et pas un enregistrement obligatoire : sous AGPL-3.0,
toute restriction supplémentaire peut être retirée par n'importe quel
destinataire (art. 7 et 10). Un blocage ne gênerait que les utilisateurs de
bonne foi.

**Tests** : 713 verts, 1 d'intégration désélectionné.

### Composants embarqués

Relevé de l'environnement de build, 2026-09-22 (PC de build différent de celui
de la v0.6.0 ; pas de relevé pour la v0.7.0).

| Composant | Version | Écart vs v0.6.0 |
|---|---|---|
| Python | 3.14.3 | 3.14.6 |
| gliner | 0.2.28 | = |
| torch | 2.13.0 | = |
| transformers | 5.13.1 | = |
| tokenizers | 0.22.2 | = |
| huggingface_hub | 1.29.0 | 1.25.1 |
| onnxruntime | 1.29.0 | 1.28.0 |
| numpy | 2.5.2 | 2.5.1 |
| PySide6 / shiboken6 | 6.11.2 | 6.11.1 |
| pymupdf | 1.28.2 | 1.28.0 |
| openpyxl | 3.1.5 | = |
| python-docx | 1.2.0 | = |
| python-pptx | 1.0.2 | = |
| xlsxwriter | 3.2.9 | = |
| truststore | 0.10.4 | = |
| PyInstaller | 6.22.2 (hooks-contrib 2026.7) | 6.21.0 (2026.6) |

Modèle inchangé : `urchade/gliner_multi-v2.1`, Apache-2.0, téléchargé au
premier lancement.
