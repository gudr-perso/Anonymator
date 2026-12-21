# Versions 0.11 — Anonymator

Sections déplacées telles quelles depuis l'historique de `docs/RELEASE.md` lors de
l'installation de la méthode CAP⁴ (2026-12-21) ; seul le titre a pris la forme `## [X.Y.Z]`.

## [0.11.0] — 2026-12-03

Version mineure : **pseudonymes numérotés et remise des vrais noms**
(spec `docs/superpowers/specs/2026-12-03-pseudonymes-reversibles-design.md`).

- Écrans **Texte, Fichier (txt, csv, xlsx, docx, pptx) et PDF** : chaque nom
  distinct reçoit son propre pseudonyme, `[PERSONNE_1]`, `[PERSONNE_2]`,
  `[ORG_1]`, `[TEL_1]`… Les variantes sûres d'un même nom (casse, accents,
  prénom ou nom seul, initiale, forme juridique d'une société) partagent le
  numéro ; un homonyme (« Mme Martin » face à deux Martin) reçoit le sien,
  marqué « à vérifier », avec « Même personne que… » dans l'écran Texte.
- Nouvelle page **« Réponse de l'IA »** : on colle un texte écrit avec ces
  balises, l'application y remet les vrais noms. Formes déformées reconnues
  (`[Personne_2]`, `PERSONNE 2`), balises inconnues laissées et listées.
- **Une seule table** en mémoire, celle du dernier document ; jamais
  enregistrée. Effacée par la Remise à zéro (tout écran), le chargement d'un
  nouveau document et la fermeture (confirmation si elle n'est pas vide).
- **PDF caviardé** : la zone devient claire et porte la balise (police
  réduite, puis forme courte `P3`, puis zone sans texte). Le texte d'origine
  est toujours détruit ; les zones manuelles restent noires.
- Interrupteur **« Pseudonymes numérotés »** (préférence, activé par défaut) :
  coupé, retour à `[PERSONNE]` pour tous. L'écran Image n'est pas concerné.

> **Pseudonymisation.** Tant que la table existe, un texte pseudonymisé reste
> une donnée personnelle au sens du RGPD. La doc utilisateur et la landing
> doivent le dire.
