# Avancement — Anonymator

**Ce fichier ne porte que l'état courant.** Budget : **250 lignes non vides**, tenu par le contrôle 4
du garde-fou. Ce qui est livré est dans `docs/VERSIONS.md` et dans git ; le récit d'une version est
dans son plan daté. Il n'y a pas de section « Fait » ici, et c'est délibéré : chez `forge`, un
« Faites (vX.Y.Z) » ouvert à chaque version a porté ce fichier à 624 Ko, dont 1 950 lignes avant son
premier titre — et sa « prochaine action » décrivait une version cinq versions en arrière.

> **Le format du premier paragraphe n'est pas décoratif.** Le contrôle 3 du garde-fou lit le bloc
> qui commence par `- **Version courante**` et s'arrête à la puce `- **` suivante. Les affirmations
> d'état de production s'y écrivent **en gras** — `**non poussée**`, `**en ligne**` — et une
> rédaction *citée* entre guillemets français, sans gras : c'est ce qui évite au garde-fou de
> prendre une citation pour une affirmation. Détail dans `docs/SETUP.md` §6.
>
> **Et cet état se LIT, il ne s'écrit pas de mémoire** : `git show origin/main:pyproject.toml` et
> `git rev-list --count origin/main..HEAD`.

- **Version courante** : 0.13.1 — 2026-12-13 — correctifs macOS (seconde fenêtre, notice) et
  termes « Ne jamais masquer » embarqués. **En ligne** : `origin/main` porte 0.13.1 (lu le
  2026-12-21), tag `v0.13.1` posé, zips Windows et macOS buildés, déposée sur pCloud le 2026-12-19.
- **Avant elle** : 0.13.0 — détection plus juste, nom du fichier produit masqué. Le reste de la
  lignée dans `docs/VERSIONS.md`.
- **Sur `main` depuis 0.13.1** : PR #42 (boutons secondaires posés sur la grille dessinés comme des
  boutons), pas encore versionnée ; penser à son entrée « À venir » de `anonymator/nouveautes.md`.

## État des briques CAP⁴

| Brique | État |
|---|---|
| BSP | Specs et plans datés sous `docs/superpowers/` depuis 2026-06-29 ; repris tels quels. |
| AVEC | Installé le 2026-12-21 (kit v3.11.0) ; ce fichier remplace `docs/ETAT-PROJET.md`, archivé. |
| D² | Les deux fichiers existent, **vides** au 2026-12-21 : la référence utilisateur à jour est la doc Notion, `docs/DOCUMENTATION.md` est resté en 0.5.1. |
| TRS | T : `pytest` hors `integration` ; R : `/code-review` à la release ; S : registre local, grille écrite le 2026-12-21. Check de version (mode `installation`) **pas encore passé**. |

## 🔜 Prochaine action

Passer le check de version en mode `installation` (`/cap4:appli-check-version`, lecture seule) :
tableau dans `docs/audits/`, vulnérabilités au registre, actions retenues ici.

## 🚧 En cours

- Landing CAP'nonyme et doc Notion : mise à jour « pseudonymisation » demandée le 2026-12-19, fil
  dédié (la landing est désormais un site Astro tenu dans un autre projet ; ici on produit des
  consignes `.md`).

## Reste à faire, par ordre de valeur

1. **Validation manuelle des exes des deux marques** : scénario GLiNER « zéro friction » (démarrage
   sans modèle → mode dégradé → téléchargement guidé) sur `dist/…/*.exe`, et verrou de thème
   (sélecteur masqué).
2. **Test d'intégration GLiNER** jamais lancé :
   `.venv/Scripts/python -m pytest tests/test_ner_integration.py -m integration -v` (vrai modèle
   `urchade/gliner_multi-v2.1`, ~2,2 Go ; `gliner`, `transformers` et `torch` ont bougé depuis
   l'écriture du test). Marche à suivre : `docs/installation-gliner.md`. Avec lui, les points du
   mémo de contrôle à valider avec le vrai modèle (point 19, villes sur `exemples/texte_demo.txt`).
3. **Exposer le rapport d'audit** : `report/audit.py` est prêt et alimenté, aucun écran ne l'exporte.
   Décider où, et prévenir qu'il contient les **valeurs d'origine en clair**.
4. **Branches fusionnées à supprimer** sur `origin` (le cloud ne peut pas supprimer de branche) :
   `feat/pseudonymes-reversibles` et `claude/project-thread-orr4rd`, sans commit hors de `main`
   au 2026-12-21.
5. **Bug de la landing Cum'Anonyme** (`html/index.html`) : le `<span class="mark">` du `<h1>` est en
   `white-space:nowrap` et déborde sous ~400 px de large. Corriger sans casser le surlignage.
6. **Écrire les deux documentations D²** depuis le code livré (point 3 de l'état des briques).

## Dettes techniques et docs en retard

- **`docs/DOCUMENTATION.md` est resté en `v0.5.1`** (ni mode Image, ni 0.6 → 0.13). La doc Notion
  est la référence utilisateur à jour.
- **La doc Notion dit l'URL désactivée par défaut** : faux depuis la `v0.9.0`. Même erreur dans la
  docstring de `Referential.forceable_codes()` (`anonymator/referential.py`).
- **Builds non reproductibles** : `requirements.txt` n'a que des `>=` ; `constraints.txt` fige la pile
  de la 0.8.0. Piste : un `requirements.lock`.
- **API `fitz` dépréciée** : PyMuPDF émet un `FutureWarning` à chaque import ; migrer vers
  `import pymupdf` avant une montée de version.
- **Banc de mesure du rappel OCR** sur images réelles (tâche 1 du plan image) : non fait, attend
  8 images (2 captures, 2 scans, 2 photos, 2 graphiques).
- **Fins de ligne** : des blobs poussés en CRLF font paraître des fichiers modifiés ; nettoyer d'un
  coup avec `git add --renormalize .`, dans un commit à part.

## 🟡 Idées non tranchées

- OCR des pages scannées pour lever le refus des PDF scannés → coût et fiabilité à mesurer d'abord.

## Tranché, pour mémoire

- **2026-12-03** — Installeur Windows (ex-« Plan 5 » : `setup.exe`, signature de code) abandonné →
  pas de certificat payé ; SmartScreen reste, la doc explique comment le passer.
- **2026-12-03** — PDF : OCR des images posées dans les pages plutôt que retrait ou refus.
- **2026-12-06** — Guillaume ne lance pas lui-même tag ni build : le tag se pose depuis le PC par
  Remote Control.
- **2026-12-21** — Méthode CAP⁴ v3.11.0 installée ; historique déplacé de `docs/RELEASE.md` vers
  `docs/VERSIONS.md` et `docs/archives/VERSIONS-v*.md`.

<!-- Ce que ce fichier ne contient PAS : l'historique des versions (docs/VERSIONS.md), la carte du
     code (CLAUDE.md, source unique), les diagnostics (docs/EVENEMENTS.md), le récit d'une version
     (son plan daté sous docs/superpowers/). Un fait, un propriétaire. -->
