#!/usr/bin/env bash
# ============================================================================
# Banc de la CONFIGURATION du garde-fou, propre à Anonymator.
#
#   bash .claude/hooks/banc-config-anonymator.sh .claude/hooks/commit-gate.sh
#
# Pourquoi un second banc. Le banc du kit (`banc-gate.sh`) suppose l'autorité
# `package.json` et les archives dans `docs/archive/` : sur la config de ce
# projet (pyproject.toml + reflet anonymator/__init__.py, archives dans
# `docs/archives/`), ses scénarios de contrôle 2 et 4 rougissent par
# construction. Le banc du kit se passe donc sur une COPIE du hook remise aux
# valeurs par défaut du kit (seul le bloc « À ADAPTER » change), et celui-ci
# éprouve la config réelle : lecture TOML et `__version__`, reflet, rotation.
# Installé le 2026-12-21 avec la méthode CAP⁴ v3.11.0.
# ============================================================================
set -uo pipefail
HOOK=$(cd "$(dirname "$1")" && pwd)/$(basename "$1"); B=$(mktemp -d); T=$(date +%F); r=0
v(){ [ "$2" = "$3" ] && echo "  vert   $1" || { echo "  ROUGE  $1 (attendu $2, obtenu $3)"; r=$((r+1)); }; }
passe(){ printf '{"tool_name":"Bash","tool_input":{"command":"git commit -m x"}}' | bash "$HOOK" >/dev/null 2>&1; echo $?; }
neuf(){ d="$B/$1"; mkdir -p "$d/docs/archives" "$d/anonymator"; cd "$d"; git init -q .; git config user.email b@b; git config user.name B
  printf '[project]\nname = "anonymator"\nversion = "0.13.1"\n' > pyproject.toml
  printf '"""doc"""\n__version__ = "0.13.1"\n' > anonymator/__init__.py
  printf '# reg\n\n### %s — init\n\nx\n' "$T" > docs/SECURITY.md
  printf -- '- **Version courante** : 0.13.1\n' > docs/AVANCEMENT.md
  printf '# V\n\n## [0.13.1] — 2026-12-13\n\n- T — n/a — banc.\n' > docs/VERSIONS.md
  git add -A; git commit -qm init; }
bump(){ sed -i "s/0.13.1/$1/" pyproject.toml; [ "$2" = both ] && sed -i "s/0.13.1/$1/" anonymator/__init__.py; }
pret(){ printf -- '- **Version courante** : 0.13.2\n' > docs/AVANCEMENT.md
  printf '# V\n\n## [0.13.2] — %s\n\n- T — pytest : banc.\n\n## [0.13.1] — 2026-12-13\n' "$T" > docs/VERSIONS.md
  printf '# a\n\n### 2020-01-01 — old\n' > docs/archives/SECURITY-v0.13.2.md
  printf '\n### %s — bump\n\nx\n' "$T" >> docs/SECURITY.md; }
neuf a; bump 0.13.2 both; printf '\n### %s — b\n' "$T" >> docs/SECURITY.md; v "pyproject bumpe sans section VERSIONS : refuse" 2 "$(passe)"
neuf b; bump 0.13.2 one; pret; v "__init__.py en retard sur pyproject : refuse" 2 "$(passe)"
neuf c; bump 0.13.2 both; pret; v "publication 0.13.2 complete : passe" 0 "$(passe)"
neuf d; bump 0.13.2 both; pret; rm docs/archives/SECURITY-v0.13.2.md; v "rotation absente dans docs/archives : refuse" 2 "$(passe)"
neuf e; printf '\n### %s — rien\n' "$T" >> docs/SECURITY.md; echo x > f; v "commit sans changement de version : passe" 0 "$(passe)"
echo "== rouges : $r"; rm -rf "$B"
[ "$r" -eq 0 ]
