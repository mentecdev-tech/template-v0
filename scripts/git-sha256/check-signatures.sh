#!/usr/bin/env bash
# E2-01 Phase 1, T2 (docs/specs/template-v0-sha256-ready.md): I-04a, I-04b, I-04c, I-05.
# A person runs it in Git Bash from the repo root (RN-12): bash scripts/git-sha256/check-signatures.sh 2>&1 | tee "$(mktemp)"
# Uses only test keys generated in a mktemp -d directory. Never the spec_approval key, the real allowed signers,
# the record mode or a write to the real ledger. The real repo is only read (RN-05, RN-11).
set -u

R=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "ERROR: run from inside the repository"; exit 1; }
HOOK_REL=.claude/hooks/spec-approval.mjs
LEDGER="$R/docs/specs/approvals.jsonl"
REAL_SIGNERS="$HOME/.claude/spec-allowed-signers"
W=$(mktemp -d) || { echo "ERROR: mktemp -d failed"; exit 1; }
JUNCTION=""

cleanup() {
  if [ -n "$JUNCTION" ] && [ -e "$JUNCTION" ]; then node.exe -e "require('fs').rmdirSync(process.argv[1])" "$(cygpath -w "$JUNCTION")" >/dev/null 2>&1; fi
  if [ -n "$JUNCTION" ] && [ -e "$JUNCTION" ]; then
    echo "CLEANUP: junction $JUNCTION could not be removed; $W left in place, remove it by hand"
    return
  fi
  rm -rf "$W" 2>/dev/null
  if [ -e "$W" ]; then echo "CLEANUP: could not remove $W (test keys inside)"; else echo "CLEANUP: $W removed (test keys included)"; fi
}
trap cleanup EXIT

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
digest() { if [ -f "$1" ]; then sha256sum "$1" | cut -d' ' -f1; else echo missing; fi; }
exitclass() { if [ "$1" -eq 0 ]; then echo 0; else echo '!=0'; fi; }
check() { # id, case, expected, observed
  local verdict="DEVIATION"
  [ "$3" = "$4" ] && verdict="MATCH"
  printf '[%s] %s | expected: %s | observed: %s | %s\n' "$1" "$2" "$3" "$4" "$verdict"
}
section() { printf '\n===== %s =====\n' "$1"; }

STATUS_BEFORE=$(status_real)
LEDGER_BEFORE=$(digest "$LEDGER")
SIGNERS_BEFORE=$(digest "$REAL_SIGNERS")

section "Environment"
echo "date (UTC): $(date -u +%Y-%m-%dT%H:%M:%SZ)"
echo "git: $(git --version)"
echo "ssh-keygen: $(command -v ssh-keygen)"
echo "os: $(uname -srm)"
echo "node: $(node.exe --version)"
echo "scratch: $W"

section "Test keys (generated here, removed at the end)"
echo '$ ssh-keygen -t ed25519 -N "" -f "$W/k" -C test'
ssh-keygen -q -t ed25519 -N '' -f "$W/k" -C test || { echo "ERROR: key generation failed"; exit 1; }
ssh-keygen -q -t ed25519 -N '' -f "$W/k2" -C other || { echo "ERROR: key generation failed"; exit 1; }
echo "test key fingerprint: $(ssh-keygen -lf "$W/k.pub")"
printf 'approver namespaces="spec-approval" %s\n' "$(cat "$W/k.pub")" > "$W/signers"

# Disposable copy of the repo: the hook prints the statement of a fictitious spec there, never of a real one.
git clone -q --no-hardlinks "$R" "$W/repo" || { echo "ERROR: clone of the repo failed"; exit 1; }
cat > "$W/repo/docs/specs/sha256-fake.md" <<'EOF'
# Fictitious spec for I-04a

- Estado: borrador
- Fase actual: Fase 1

## Plan de tareas

- [ ] T1 placeholder
EOF

section "I-04a SSH signature of an approval statement"
echo "\$ node.exe $HOOK_REL statement docs/specs/sha256-fake.md   (in the disposable copy)"
(cd "$W/repo" && echo '{}' | node.exe "$HOOK_REL" statement docs/specs/sha256-fake.md) > "$W/stmt"
RC=$?
echo "exit=$RC"
echo "statement (root line shows the disposable copy):"
cat "$W/stmt"
if [ "$RC" -ne 0 ] || [ ! -s "$W/stmt" ]; then
  echo "ERROR: no statement; I-04a cannot continue"
else
  echo '$ ssh-keygen -Y sign -f "$W/k" -n spec-approval "$W/stmt"'
  ssh-keygen -Y sign -f "$W/k" -n spec-approval "$W/stmt" 2>&1
  echo '$ ssh-keygen -Y verify -f "$W/signers" -I approver -n spec-approval -s "$W/stmt.sig" < "$W/stmt"'
  ssh-keygen -Y verify -f "$W/signers" -I approver -n spec-approval -s "$W/stmt.sig" < "$W/stmt" 2>&1
  RC=$?
  echo "exit=$RC"
  check I-04a "intact statement verifies" 0 "$(exitclass "$RC")"
  # Negative: one byte changed (first character of the hash line flipped).
  cp "$W/stmt" "$W/stmt.bad"
  sed -i '4s/^./x/' "$W/stmt.bad"
  echo "\$ cmp \"\$W/stmt\" \"\$W/stmt.bad\"   (altered copy)"
  cmp "$W/stmt" "$W/stmt.bad"
  echo '$ ssh-keygen -Y verify -f "$W/signers" -I approver -n spec-approval -s "$W/stmt.sig" < "$W/stmt.bad"'
  ssh-keygen -Y verify -f "$W/signers" -I approver -n spec-approval -s "$W/stmt.sig" < "$W/stmt.bad" 2>&1
  RC=$?
  echo "exit=$RC"
  check I-04a "altered statement fails" '!=0' "$(exitclass "$RC")"
fi

section "I-04b SSH signature of commits (sha256 repo)"
G="$W/s"
git init -q --object-format=sha256 "$G"
printf 'audit@example.invalid namespaces="git" %s\n' "$(cat "$W/k.pub")" > "$W/gsigners"
printf 'audit@example.invalid namespaces="git" %s\n' "$(cat "$W/k2.pub")" > "$W/gsigners-other"
echo '$ git config gpg.format ssh && git config user.signingkey "$W/k.pub" && git config gpg.ssh.allowedSignersFile "$W/gsigners"'
git -C "$G" config gpg.format ssh
git -C "$G" config user.signingkey "$W/k.pub"
git -C "$G" config gpg.ssh.allowedSignersFile "$W/gsigners"
echo '$ git commit -S --allow-empty -m s && git verify-commit HEAD'
git -C "$G" commit -q -S --allow-empty -m s 2>&1
echo "commit: $(git -C "$G" rev-parse HEAD) (length $(git -C "$G" rev-parse HEAD | tr -d '\n' | wc -c))"
git -C "$G" verify-commit HEAD 2>&1
RC=$?
echo "exit=$RC"
check I-04b "signed commit verifies" 0 "$(exitclass "$RC")"
echo '$ git -c gpg.ssh.allowedSignersFile="$W/gsigners-other" verify-commit HEAD   (signing key absent)'
git -C "$G" -c gpg.ssh.allowedSignersFile="$W/gsigners-other" verify-commit HEAD 2>&1
RC=$?
echo "exit=$RC"
check I-04b "verification without the key fails" '!=0' "$(exitclass "$RC")"

section "I-04c SSH signature of tags (same repo)"
echo '$ git tag -s v-test -m t && git verify-tag v-test'
git -C "$G" tag -s v-test -m t 2>&1
git -C "$G" verify-tag v-test 2>&1
RC=$?
echo "exit=$RC"
check I-04c "signed tag verifies" 0 "$(exitclass "$RC")"
echo '$ git tag -a v-unsigned -m u && git verify-tag v-unsigned'
git -C "$G" tag -a v-unsigned -m u 2>&1
git -C "$G" verify-tag v-unsigned 2>&1
RC=$?
echo "exit=$RC"
check I-04c "unsigned tag fails verification" '!=0' "$(exitclass "$RC")"

section "I-05 approvals ledger (real: read-only; tests: disposable copy)"
echo '$ node.exe -e "<parse each line; print keys and length of hex fields>" docs/specs/approvals.jsonl'
node.exe -e '
  const fs = require("fs");
  const lines = fs.readFileSync(process.argv[1], "utf8").split(/\r?\n/).filter(Boolean);
  let bad = 0, forty = 0;
  lines.forEach((line, i) => {
    let entry;
    try { entry = JSON.parse(line); } catch { bad++; console.log(`line ${i + 1}: INVALID JSON`); return; }
    const hex = Object.entries(entry)
      .filter(([, v]) => typeof v === "string" && /^[0-9a-f]{32,}$/i.test(v))
      .map(([k, v]) => { if (v.length === 40) forty++; return `${k}:${v.length}`; });
    console.log(`line ${i + 1}: keys=[${Object.keys(entry).join(",")}] hex=[${hex.join(",")}]`);
  });
  console.log(`lines=${lines.length} invalid=${bad} hexFieldsOfLength40=${forty}`);
  process.exit(bad ? 1 : 0);' "$(cygpath -m "$LEDGER")"
RC=$?
echo "exit=$RC"
check I-05 "every ledger line is valid JSON" 0 "$(exitclass "$RC")"

echo
echo '$ npx vitest run .claude/hooks   (in the disposable copy; node_modules linked read-only, caches off)'
JUNCTION="$W/repo/node_modules"
node.exe -e "require('fs').symlinkSync(process.argv[1], process.argv[2], 'junction')" "$(cygpath -w "$R/node_modules")" "$(cygpath -w "$JUNCTION")" || { echo "ERROR: node_modules junction failed"; JUNCTION=""; }
(cd "$W/repo" && npx vitest run .claude/hooks --cache=false --fsModuleCache=false 2>&1 | tail -n 15; exit "${PIPESTATUS[0]}")
RC=$?
echo "exit=$RC"
check I-05 "hook tests (cover the ledger)" 0 "$(exitclass "$RC")"

section "Real repo, ledger and allowed signers unchanged (AC-10, AC-13)"
STATUS_AFTER=$(status_real)
echo "git status --porcelain before:"
printf '%s\n' "${STATUS_BEFORE:-<clean>}"
echo "git status --porcelain after:"
printf '%s\n' "${STATUS_AFTER:-<clean>}"
check RN-05 "real repo status unchanged" yes "$( [ "$STATUS_BEFORE" = "$STATUS_AFTER" ] && echo yes || echo no)"
check AC-10 "docs/specs/approvals.jsonl sha256 unchanged" "$LEDGER_BEFORE" "$(digest "$LEDGER")"
check AC-10 "~/.claude/spec-allowed-signers sha256 unchanged" "$SIGNERS_BEFORE" "$(digest "$REAL_SIGNERS")"
