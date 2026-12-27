#!/usr/bin/env bash
set -euo pipefail

# Standalone cross-model read-only visual blind reviewer (Codex CLI).
# Evaluates screenshot(s)/art matrices against references/art-rubric.md (or custom --rubric).
# Reference anchor is NEVER attached unless --anchor is explicitly supplied.
# Exits 0 ONLY when the last non-empty line is strictly `VERDICT: PASS`.

SKILL_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MATRIX=""
REQ=""
ANCHOR=""
RUBRIC="$SKILL_ROOT/references/art-rubric.md"
OUT_FILE=""
MODEL="${ART_REVIEW_MODEL:-gpt-6.3-astra}"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --matrix) MATRIX="$2"; shift 2 ;;
    --requirements) REQ="$2"; shift 2 ;;
    --anchor) ANCHOR="$2"; shift 2 ;;
    --rubric) RUBRIC="$2"; shift 2 ;;
    --out) OUT_FILE="$2"; shift 2 ;;
    --model) MODEL="$2"; shift 2 ;;
    *) echo "Unknown arg: $1" >&2; exit 2 ;;
  esac
done

if [[ -z "$MATRIX" || ! -f "$MATRIX" ]]; then
  echo "Usage: $0 --matrix <image.png> [--requirements '<text>'] [--rubric <rubric.md>] [--anchor <ref.png>] [--out <report.txt>] [--model <model>]" >&2
  exit 2
fi
if [[ ! -f "$RUBRIC" ]]; then
  echo "FAIL: rubric not found: $RUBRIC" >&2
  exit 2
fi
if [[ -z "$REQ" ]]; then
  REQ="Audit attached artwork/UI strictly against the rubric."
fi
if ! command -v codex >/dev/null 2>&1; then
  echo "FAIL: codex CLI not found in PATH" >&2
  exit 1
fi

abs_path() {
  python3 -c 'import os,sys; print(os.path.abspath(sys.argv[1]))' "$1"
}

MATRIX_ABS="$(abs_path "$MATRIX")"
IMG_ARGS=(-i "$MATRIX_ABS")
if [[ -n "$ANCHOR" ]]; then
  [[ -f "$ANCHOR" ]] || { echo "FAIL: anchor not found: $ANCHOR" >&2; exit 2; }
  IMG_ARGS+=(-i "$(abs_path "$ANCHOR")")
fi

RUBRIC_TEXT="$(cat "$RUBRIC")"
RAW_LOG="$(mktemp)"
FINAL_MSG="$(mktemp)"
EMPTY_CWD="$(mktemp -d)"
trap 'rm -f "$RAW_LOG" "$FINAL_MSG"; rm -rf "$EMPTY_CWD"' EXIT

if ! codex exec -C "$EMPTY_CWD" --skip-git-repo-check --ephemeral --color never -s read-only -m "$MODEL" \
  -o "$FINAL_MSG" "${IMG_ARGS[@]}" - <<PROMPT >"$RAW_LOG" 2>&1
You are a strict, independent, read-only Visual QA & Art Critic. Inspect ONLY the attached image(s) directly. Do NOT run commands or edit files.

Art Rubric:
$RUBRIC_TEXT

Task Requirements / MUST_KEEP:
$REQ

Check specifically:
1. Upper 3 questions (身份 / 手法 / 作用) — PASS or FAIL with 1 crisp sentence each.
2. Lower 4 checks (干净 / 剪影 / 扩展与群像 / 真场景 1:1) — PASS or FAIL with concrete visual evidence.
3. Concrete UI/art bugs: clipping, overlap with system chrome/indicators, wrong reflections/shadows, poor contrast, pixel wobble or non-integer scaling (if pixel art).
4. List at most 3 actionable defects in format: 部位 | 具体问题 | 最小改法.
5. Respect the 1:1 2-second stopping rule: ignore microscopic flaws invisible at target display size unless they break silhouette, symmetry, or readability.
6. Honestly mark anything that static screenshots cannot verify (motion jitter, runtime logic, hidden files).

Output format MUST end with a standalone final line EXACTLY matching one of:
VERDICT: PASS
VERDICT: FAIL
PROMPT
then
  tail -n 30 "$RAW_LOG" >&2 || true
  echo "ART_REVIEW=FAIL reason=codex_exec_error" >&2
  exit 1
fi

if [[ -n "$OUT_FILE" ]]; then
  mkdir -p "$(dirname "$OUT_FILE")"
  cp "$FINAL_MSG" "$OUT_FILE"
fi
cat "$FINAL_MSG"
echo

LAST_LINE="$(grep -v '^[[:space:]]*$' "$FINAL_MSG" | tail -n 1 | tr -d '\r' || true)"
if [[ "$LAST_LINE" == "VERDICT: PASS" ]]; then
  echo "ART_REVIEW=PASS${OUT_FILE:+ report=$OUT_FILE}"
  exit 0
fi
echo "ART_REVIEW=FAIL${OUT_FILE:+ report=$OUT_FILE} verdict=${LAST_LINE:-MISSING}" >&2
exit 1
