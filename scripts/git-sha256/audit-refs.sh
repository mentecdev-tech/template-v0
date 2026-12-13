#!/usr/bin/env bash
# E2-01 Phase 1, T1 (docs/specs/template-v0-sha256-ready.md): I-01, I-02, I-03a, I-03b, I-03c; reconfirms HF-01 and HF-04.
# A person runs it in Git Bash from the repo root (RN-12): bash scripts/git-sha256/audit-refs.sh 2>&1 | tee "$(mktemp)"
# The real repo is only read. Everything else happens in a mktemp -d directory that is removed at the end (RN-05, RN-11).
# The script prints observations and compares them with the expected evidence; the item state is recorded in the evidence file.
set -u

R=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "ERROR: run from inside the repository"; exit 1; }
HOOK_REL=.claude/hooks/spec-approval.mjs
W=$(mktemp -d) || { echo "ERROR: mktemp -d failed"; exit 1; }
JUNCTION=""

cleanup() {
  if [ -n "$JUNCTION" ] && [ -e "$JUNCTION" ]; then node.exe -e "require('fs').rmdirSync(process.argv[1])" "$(cygpath -w "$JUNCTION")" >/dev/null 2>&1; fi
  if [ -n "$JUNCTION" ] && [ -e "$JUNCTION" ]; then
    echo "CLEANUP: junction $JUNCTION could not be removed; $W left in place, remove it by hand"
    return
  fi
  rm -rf "$W" 2>/dev/null
  if [ -e "$W" ]; then echo "CLEANUP: could not remove $W"; else echo "CLEANUP: $W removed"; fi
}
trap cleanup EXIT

# Isolated Git config: no global or system settings (signing keys, hooks, credential helpers) reach the test repos.
cat > "$W/gitconfig" <<'EOF'
[user]
	name = SHA256 Audit
	email = audit@example.invalid
[init]
	defaultBranch = main
[commit]
	gpgsign = false
[tag]
	gpgsign = false
[core]
	autocrlf = false
EOF
export GIT_CONFIG_GLOBAL="$W/gitconfig" GIT_CONFIG_NOSYSTEM=1
unset CLAUDE_PROJECT_DIR

status_real() { git -C "$R" --no-optional-locks status --porcelain; }
exitclass() { if [ "$1" -eq 0 ]; then echo 0; else echo '!=0'; fi; }
check() { # id, case, expected, observed
  local verdict="DEVIATION"
  [ "$3" = "$4" ] && verdict="MATCH"
  printf '[%s] %s | expected: %s | observed: %s | %s\n' "$1" "$2" "$3" "$4" "$verdict"
}
section() { printf '\n===== %s =====\n' "$1"; }

STATUS_BEFORE=$(status_real)

section "Environment"
echo "date (UTC): $(date -u +%Y-%m-%dT%H:%M:%SZ)"
echo "git: $(git --version)"
echo "os: $(uname -srm)"
echo "node: $(node.exe --version)"
echo "scratch: $W"

section "HF-01 object format of the real repo (read-only)"
echo '$ git rev-parse --show-object-format'
FMT=$(git -C "$R" rev-parse --show-object-format)
echo "$FMT"
check HF-01 "object format" sha256 "$FMT"

section "HF-04 40-hex or sha1 in tracked code (read-only)"
echo "$ git grep -nEi '\\b[0-9a-f]{40}\\b|sha-?1' -- ':!package-lock.json' ':!docs/specs'"
git -C "$R" grep -nEi '\b[0-9a-f]{40}\b|sha-?1' -- ':!package-lock.json' ':!docs/specs'
RC=$?
echo "exit=$RC (1 = no results)"

section "I-01 references of 40 and 64 characters"
echo '$ git init --object-format=sha256 "$W/a" && git commit --allow-empty -m t && git rev-parse HEAD'
git init -q --object-format=sha256 "$W/a" && git -C "$W/a" commit -q --allow-empty -m t
V64=$(git -C "$W/a" rev-parse HEAD)
echo "$V64"
check I-01 "HEAD length in sha256 repo" 64 "${#V64}"
echo '$ git init --object-format=sha1 "$W/b" && git commit --allow-empty -m t && git rev-parse HEAD'
git init -q --object-format=sha1 "$W/b" && git -C "$W/b" commit -q --allow-empty -m t
B40=$(git -C "$W/b" rev-parse HEAD)
echo "$B40"
check I-01 "HEAD length in sha1 repo" 40 "${#B40}"
Z40=$(printf '0%.0s' $(seq 40))
echo "\$ git rev-parse --verify \"$Z40^{commit}\"   (in the sha256 repo)"
git -C "$W/a" rev-parse --verify "$Z40^{commit}"
RC=$?
echo "exit=$RC"
check I-01 "40-character reference in sha256 repo" '!=0' "$(exitclass "$RC")"

section "I-02 hooks and SDD/ODD agents (read-only)"
echo "$ git grep -nEi '[0-9a-f]{40}|sha-?1|hash-object|rev-parse --short|\\.length *(===|==) *(40|64)' -- .claude AGENTS.md CLAUDE.md docs/SETUP.md"
git -C "$R" grep -nEi '[0-9a-f]{40}|sha-?1|hash-object|rev-parse --short|\.length *(===|==) *(40|64)' -- .claude AGENTS.md CLAUDE.md docs/SETUP.md
RC=$?
echo "exit=$RC (1 = no results)"
echo '$ git ls-files .claude/agents .claude/settings.json   (files covered by the search)'
git -C "$R" ls-files .claude/agents .claude/settings.json

# Disposable copy of the repo for the hook: committed HEAD of the current branch, no hardlinks to the real objects.
section "Disposable copy for the hook"
git clone -q --no-hardlinks "$R" "$W/repo" || { echo "ERROR: clone of the repo failed"; exit 1; }
echo "copy: $W/repo ($(git -C "$W/repo" rev-parse --show-object-format), HEAD $(git -C "$W/repo" rev-parse HEAD))"

section "I-03a REV validator: syntactic layer (relay, agent product)"
A7=${V64:0:7}
A12=${V64:0:12}
I40=$(printf 'deadbeef%.0s' 1 2 3 4 5)
N64=$(printf 'deadbeef%.0s' 1 2 3 4 5 6 7 8)
relay_case() { # name, rev, expected ("0", "!=0" or "record")
  local json out rc
  json=$(printf '{"agent_type":"product","tool_name":"Bash","tool_input":{"command":"git show --no-ext-diff --no-textconv %s"}}' "$2")
  echo "\$ printf '%s' '$json' | node.exe $HOOK_REL relay; echo \"exit=\$?\""
  out=$(cd "$W/repo" && printf '%s' "$json" | node.exe "$HOOK_REL" relay 2>&1)
  rc=$?
  echo "exit=$rc"
  [ -n "$out" ] && echo "output: $(printf '%s' "$out" | head -c 300 | tr '\n' ' ')"
  if [ "$3" = record ]; then
    printf '[I-03a] %s (%s) | recorded: %s\n' "$1" "$2" "$( [ "$rc" -eq 0 ] && echo admitted || echo denied)"
  else
    check I-03a "$1 ($2)" "$3" "$(exitclass "$rc")"
  fi
}
relay_case V64 "$V64" 0
relay_case A7 "$A7" 0
relay_case A12 "$A12" 0
relay_case I40 "$I40" record
relay_case N64 "$N64" record
relay_case X1 'HEAD@{1}' '!=0'
relay_case X2 'HEAD..HEAD~1' '!=0'
relay_case X3 '-p' '!=0'

echo
echo '$ npx vitest run .claude/hooks   (in the disposable copy; node_modules linked read-only, caches off)'
JUNCTION="$W/repo/node_modules"
node.exe -e "require('fs').symlinkSync(process.argv[1], process.argv[2], 'junction')" "$(cygpath -w "$R/node_modules")" "$(cygpath -w "$JUNCTION")" || { echo "ERROR: node_modules junction failed"; JUNCTION=""; }
(cd "$W/repo" && npx vitest run .claude/hooks --cache=false --fsModuleCache=false 2>&1 | tail -n 15; exit "${PIPESTATUS[0]}")
RC=$?
echo "exit=$RC"
check I-03a "hook tests" 0 "$(exitclass "$RC")"

section "I-03b REV validator: format assumption in the pattern (read-only)"
echo "\$ grep -n 'const REV\\|const rev\\|REV.test' $HOOK_REL"
grep -n 'const REV\|const rev\|REV.test' "$R/$HOOK_REL"
echo "\$ grep -nE 'git (log|show|diff|blame)[^\"]*[0-9a-fA-F]{7,}|REV' .claude/hooks/spec-approval.test.mjs"
grep -nE 'git (log|show|diff|blame)[^"]*[0-9a-fA-F]{7,}|REV' "$R/.claude/hooks/spec-approval.test.mjs"
echo "exit=$? (1 = no test names a hex id or REV)"
EXPECTED_REV='const REV = /^(?:HEAD|[0-9a-fA-F]{7,40}|[A-Za-z0-9_][A-Za-z0-9._/-]*)(?:[~^]\d{0,3})*$/;'
LITERAL=$(grep -m1 '^const REV' "$R/$HOOK_REL" | tr -d '\r')
if [ "$LITERAL" = "$EXPECTED_REV" ]; then
  echo "pattern literal unchanged; alternative that admits each case:"
  for pair in "V64 $V64" "A7 $A7" "A12 $A12" "I40 $I40" "N64 $N64"; do
    name=${pair%% *}
    value=${pair#* }
    alt=$(node.exe -e '
      const v = process.argv[1];
      if (/^HEAD$/.test(v)) console.log("HEAD");
      else if (/^[0-9a-fA-F]{7,40}$/.test(v)) console.log("hex {7,40}");
      else if (/^[A-Za-z0-9_][A-Za-z0-9._\/-]*$/.test(v)) console.log("generic ref name");
      else console.log("none");' "$value")
    printf '[I-03b] %s (length %s) -> %s\n' "$name" "${#value}" "$alt"
  done
else
  echo "DEVIATION: the REV line differs from the reviewed literal; per-case classification skipped"
  echo "found: $LITERAL"
fi

section "I-03c effective resolution by Git"
resolve_case() { # repo, name, rev, expected
  local out rc
  echo "\$ git rev-parse --verify \"$3^{commit}\"   (in $(basename "$1"))"
  out=$(git -C "$1" rev-parse --verify "$3^{commit}" 2>&1)
  rc=$?
  echo "$out"
  echo "exit=$rc"
  if [ "$4" = 0 ]; then
    check I-03c "$2 resolves to the full id" "$V64_OR_B40" "$out"
  else
    check I-03c "$2 does not resolve" '!=0' "$(exitclass "$rc")"
  fi
}
V64_OR_B40=$V64
resolve_case "$W/a" V64 "$V64" 0
resolve_case "$W/a" A7 "$A7" 0
resolve_case "$W/a" A12 "$A12" 0
resolve_case "$W/a" I40 "$I40" '!=0'
resolve_case "$W/a" N64 "$N64" '!=0'
V64_OR_B40=$B40
resolve_case "$W/b" "sha1 HEAD (40)" "$B40" 0

section "Real repo unchanged (RN-05, RN-11)"
STATUS_AFTER=$(status_real)
echo "git status --porcelain before:"
printf '%s\n' "${STATUS_BEFORE:-<clean>}"
echo "git status --porcelain after:"
printf '%s\n' "${STATUS_AFTER:-<clean>}"
check RN-05 "real repo status unchanged" yes "$( [ "$STATUS_BEFORE" = "$STATUS_AFTER" ] && echo yes || echo no)"
