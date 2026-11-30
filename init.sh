#!/usr/bin/env bash
# Fills in the template placeholders in every tracked file, renames files named
# after the example top module, then deletes itself. Run once after creating a
# repository from the template; review the result with `git status` and `git diff`.
#
#   ./init.sh                                   ask for every value
#   ./init.sh --package my-ip --top my_ip ...   see --help
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO_ROOT"

usage() {
    cat <<EOF
Usage: $0 [options]

  --package NAME      Bender package name (lowercase, digits, - and _)
  --top NAME          top module name (SystemVerilog identifier)
  --description TEXT  one-line package description
  --author TEXT       "Full Name <email>"
  --owner TEXT        copyright holder
  --year YYYY         copyright year (default: current year)
  --url URL           git URL dependents use (default: origin remote)
  -y, --yes           use defaults for missing values, do not ask for confirmation

Missing values are asked for interactively.
EOF
}

PACKAGE="" TOP="" DESCRIPTION="" AUTHOR="" OWNER="" YEAR="" URL="" YES=0
while [ $# -gt 0 ]; do
    case "$1" in
        --package)     PACKAGE="$2"; shift 2 ;;
        --top)         TOP="$2"; shift 2 ;;
        --description) DESCRIPTION="$2"; shift 2 ;;
        --author)      AUTHOR="$2"; shift 2 ;;
        --owner)       OWNER="$2"; shift 2 ;;
        --year)        YEAR="$2"; shift 2 ;;
        --url)         URL="$2"; shift 2 ;;
        -y|--yes)      YES=1; shift ;;
        -h|--help)     usage; exit 0 ;;
        *)             echo "unknown option: $1" >&2; usage >&2; exit 1 ;;
    esac
done

if ! grep -q 'name-of-your-package' Bender.yml; then
    echo "Bender.yml has no placeholders left, the template is already initialized." >&2
    exit 1
fi

# ask VAR "prompt" "default"
ask() {
    local var="$1" prompt="$2" default="${3:-}" value
    if [ -n "${!var}" ]; then return; fi
    if [ "$YES" -eq 1 ] && [ -n "$default" ]; then
        printf -v "$var" '%s' "$default"
        return
    fi
    if [ -n "$default" ]; then
        read -r -p "$prompt [$default]: " value
        value="${value:-$default}"
    else
        read -r -p "$prompt: " value
    fi
    printf -v "$var" '%s' "$value"
}

git_name="$(git config user.name 2>/dev/null || true)"
git_email="$(git config user.email 2>/dev/null || true)"
default_author=""
[ -n "$git_name" ] && default_author="$git_name${git_email:+ <$git_email>}"
default_url="$(git remote get-url origin 2>/dev/null || true)"
case "$default_url" in
    git@github.com:*) default_url="https://github.com/${default_url#git@github.com:}" ;;
esac

ask PACKAGE     "Bender package name" "$(basename "$REPO_ROOT")"
ask TOP         "Top module name" "${PACKAGE//-/_}"
ask DESCRIPTION "One-line description"
ask AUTHOR      "Author (Full Name <email>)" "$default_author"
ask OWNER       "Copyright holder" "$git_name"
ask YEAR        "Copyright year" "$(date +%Y)"
ask URL         "Git URL for dependents" "${default_url:-https://github.com/<owner>/$PACKAGE.git}"

[[ "$PACKAGE" =~ ^[a-z0-9][a-z0-9_-]*$ ]] || { echo "invalid package name: $PACKAGE" >&2; exit 1; }
[[ "$TOP" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]] || { echo "invalid module name: $TOP" >&2; exit 1; }
[[ "$YEAR" =~ ^[0-9]{4}$ ]] || { echo "invalid year: $YEAR" >&2; exit 1; }
for v in DESCRIPTION AUTHOR OWNER; do
    [ -n "${!v}" ] || { echo "${v,,} must not be empty" >&2; exit 1; }
    # Values end up inside YAML and Nix strings
    [[ "${!v}" != *[\"\\]* ]] || { echo "${v,,} must not contain \" or \\" >&2; exit 1; }
done

cat <<EOF

  package      $PACKAGE
  top module   $TOP
  description  $DESCRIPTION
  author       $AUTHOR
  copyright    $YEAR $OWNER
  git URL      $URL

EOF
if [ "$YES" -ne 1 ]; then
    read -r -p "Apply? [y/N] " answer
    [[ "$answer" =~ ^[Yy]$ ]] || { echo "Aborted."; exit 1; }
fi

# Escape a string for use as a sed replacement with | as delimiter
esc() { printf '%s' "$1" | sed -e 's/[\\|&]/\\&/g'; }

mapfile -t files < <(git ls-files | grep -vE '^(LICENSE|flake\.lock|Bender\.lock|init\.sh)$')

for f in "${files[@]}"; do
    [ -f "$f" ] || continue
    sed -i \
        -e "s|https://github.com/<owner>/name-of-your-package.git|$(esc "$URL")|g" \
        -e "s|name-of-your-package|$(esc "$PACKAGE")|g" \
        -e "s|A short description of your package|$(esc "$DESCRIPTION")|g" \
        -e "s|Your Name <your.email@example.com>|$(esc "$AUTHOR")|g" \
        -e "s|\[yyyy\]|$(esc "$YEAR")|g" \
        -e "s|\[name of copyright owner\]|$(esc "$OWNER")|g" \
        -e "s|\[name of project\]|$(esc "$PACKAGE")|g" \
        -e "s|module_top|$(esc "$TOP")|g" \
        "$f"
done

for f in "${files[@]}"; do
    case "$f" in
        *module_top*) git mv "$f" "${f//module_top/$TOP}" ;;
    esac
done

# Drop the template instructions from the README
sed -i '/<!-- TEMPLATE-START -->/,/<!-- TEMPLATE-END -->/d' README.md
sed -i '/^$/N;/^\n$/D' README.md

git rm -q --cached init.sh 2>/dev/null || true
rm -f init.sh

echo "Done. Review with 'git status' and 'git diff', then commit."
