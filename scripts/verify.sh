#!/usr/bin/env bash
set -euo pipefail

TARGET_DIR="${1:-.}"
cd "$TARGET_DIR"

FAILURES=0
CONFIG_FILE=".cline/oh-my-cline.json"
DISABLED_GUARDS=""

if [[ -f "$CONFIG_FILE" ]] && command -v python3 >/dev/null 2>&1; then
  DISABLED_GUARDS="$(python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print(" ".join(d.get("disabledGuards", [])))' "$CONFIG_FILE" 2>/dev/null || true)"
fi

is_disabled() {
  [[ " $DISABLED_GUARDS " == *" $1 "* ]]
}

echo "=== Oh My Cline Verification Gate ($PWD) ==="

if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  ADDED_LINES="$(git diff -U0 -- . ':(exclude)*.md' ':(exclude)*.lock' ':(exclude)package-lock.json' 2>/dev/null | grep -E '^\+[^+]' || true)"

  if ! is_disabled "type-suppression-check"; then
    if echo "$ADDED_LINES" | grep -Eq '(@ts-ignore|@ts-expect-error|\bas any\b)'; then
      echo "[FAIL] Type suppression detected in git diff"
      FAILURES=$((FAILURES + 1))
    else
      echo "[PASS] No type suppressions added"
    fi
  fi

  if ! is_disabled "empty-catch-check"; then
    if echo "$ADDED_LINES" | grep -Eq 'catch[[:space:]]*(\([^)]*\))?[[:space:]]*\{[[:space:]]*\}'; then
      echo "[FAIL] Empty catch block detected in git diff"
      FAILURES=$((FAILURES + 1))
    else
      echo "[PASS] No empty catch blocks added"
    fi
  fi
fi

CUSTOM_RAN=0
if [[ -f "$CONFIG_FILE" ]] && command -v python3 >/dev/null 2>&1; then
  while IFS= read -r cmd; do
    [[ -z "$cmd" ]] && continue
    CUSTOM_RAN=1
    echo "[RUN] $cmd"
    if ! bash -c "$cmd"; then
      echo "[FAIL] $cmd"
      FAILURES=$((FAILURES + 1))
    fi
  done < <(python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print("\n".join(d.get("verifyCommands", [])))' "$CONFIG_FILE" 2>/dev/null || true)
fi

if [[ "$CUSTOM_RAN" -eq 0 ]]; then
  if [[ -f "package.json" ]]; then
    PM="npm"
    [[ -f "bun.lock" || -f "bun.lockb" ]] && command -v bun >/dev/null 2>&1 && PM="bun"
    [[ -f "pnpm-lock.yaml" ]] && command -v pnpm >/dev/null 2>&1 && PM="pnpm"
    [[ -f "yarn.lock" ]] && command -v yarn >/dev/null 2>&1 && PM="yarn"
    for script in typecheck lint test build; do
      if command -v python3 >/dev/null 2>&1 && python3 -c "import json,sys; s=json.load(open('package.json')).get('scripts',{}); sys.exit(0 if sys.argv[1] in s else 1)" "$script" 2>/dev/null; then
        echo "[RUN] $PM run $script"
        $PM run "$script" || FAILURES=$((FAILURES + 1))
      fi
    done
  fi
  if [[ -f "Cargo.toml" ]] && command -v cargo >/dev/null 2>&1; then
    echo "[RUN] cargo test"
    cargo test || FAILURES=$((FAILURES + 1))
  fi
  if [[ -f "go.mod" ]] && command -v go >/dev/null 2>&1; then
    echo "[RUN] go test ./..."
    go test ./... || FAILURES=$((FAILURES + 1))
  fi
  if [[ -f "pyproject.toml" || -f "pytest.ini" ]] && command -v pytest >/dev/null 2>&1; then
    echo "[RUN] pytest"
    pytest || FAILURES=$((FAILURES + 1))
  fi
fi

if [[ "$FAILURES" -gt 0 ]]; then
  echo "=== Verification FAILED ($FAILURES issue(s)) ==="
  exit 1
fi
echo "=== Verification PASSED ==="
