# Versions 0.12 — Anonymator

Sections déplacées telles quelles depuis l'historique de `docs/RELEASE.md` lors de
l'installation de la méthode CAP⁴ (2026-12-21) ; seul le titre a pris la forme `## [X.Y.Z]`.

## [0.12.0] — 2026-12-04

Version mineure : **revues de sécurité de tous les écrans** (PR #11 à #22) et
page **« Nouveautés »** dans À propos (PR #23). Le texte destiné aux
utilisateurs est dans `anonymator/nouveautes.md` ; le détail est dans chaque PR.

- **Texte** (PR #11) : résultat recalculé après une coche, chevauchements
  partiels, remise des vrais noms plus stricte, surlignages avec emojis.
- **Fichier** (PR #12, #14, #21) : UTF-16, vignettes et commentaires pptx,
  propriétés personnalisées, graphiques et leur cache, noms de feuilles xlsx,
  table des pseudonymes gardée sur fichier illisible.
- **PDF** (PR #13) : 14 fuites (scans interrogeables, texte hors page, calques
  masqués, pièces jointes, liens, arbre de structure, vignettes, JavaScript…).
- **Image** (PR #15, #16) : bord des lettres, images couchées ou penchées,
  propagation, transparence, images multipages refusées.
- **Réglages** (PR #18) : modèle GLiNER entièrement hors ligne après
  téléchargement (~1,1 Go au lieu de 2,2), types coupés signalés, réglages
  abîmés mis de côté.
- **Règles** (PR #19) : variantes pliées, regex catastrophiques bornées, règles
  invalides signalées. Changement de comportement : en mode simple, `*` ne
  couvre plus les espaces.
- **À propos** (PR #20, #23) : mentions légales AGPL/LGPL, garde-fou de version
  au build, page « Nouveautés » des 5 dernières versions avec lien vers leur tag.
- **Exemples** (PR #17, #22) : un fichier par point du mémo de contrôle ;
  contrat, bulletin de paie et FEC de démonstration.

**Composants embarqués** : à relever au build (`pip list --format=freeze`).
