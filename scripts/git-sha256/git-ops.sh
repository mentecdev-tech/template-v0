#!/usr/bin/env bash
# E2-01 Phase 1, T3 (docs/specs/template-v0-sha256-ready.md): I-11, I-12, I-16; reconfirms HF-05.
# A person runs it in Git Bash from the repo root (RN-12): bash scripts/git-sha256/git-ops.sh 2>&1 | tee "$(mktemp)"
# Every repository is disposable and local, under a mktemp -d directory removed at the end. No remote is contacted.
# The synthetic secret of I-16 is random, belongs to no service and is never printed (RN-10).
set -u

R=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "ERROR: run from inside the repository"; exit 1; }
W=$(mktemp -d) || { echo "ERROR: mktemp -d failed"; exit 1; }

cleanup() {
  rm -rf "$W" 2>/dev/null
  if [ -e "$W" ]; then echo "CLEANUP: could not remove $W (synthetic secret inside)"; else echo "CLEANUP: $W removed (synthetic secret included)"; fi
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
[pull]
	ff = only
EOF
export GIT_CONFIG_GLOBAL="$W/gitconfig" GIT_CONFIG_NOSYSTEM=1

status_real() { git -C "$R" --no-optional-locks status --porcelain; }
exitclass() { if [ "$1" -eq 0 ]; then echo 0; else echo '!=0'; fi; }
check() { # id, case, expected, observed
  local verdict="DEVIATION"
  [ "$3" = "$4" ] && verdict="MATCH"
  printf '[%s] %s | expected: %s | observed: %s | %s\n' "$1" "$2" "$3" "$4" "$verdict"
}
section() { printf '\n===== %s =====\n' "$1"; }
# Runs a git command, prints it and its exit code, and checks that it succeeded.
op() { # id, label, command...
  local id=$1 label=$2 rc
  shift 2
  echo "\$ $*"
  "$@" 2>&1
  rc=$?
  echo "exit=$rc"
  check "$id" "$label" 0 "$(exitclass "$rc")"
}

STATUS_BEFORE=$(status_real)

section "Environment"
echo "date (UTC): $(date -u +%Y-%m-%dT%H:%M:%SZ)"
echo "git: $(git --version)"
echo "os: $(uname -srm)"
echo "scratch: $W"

section "I-11 clone, pull, push, merge, worktrees and tags (local sha256 bare)"
A="$W/a"
git init -q --object-format=sha256 "$A"
git -C "$A" commit -q --allow-empty -m base
op I-11 "init bare sha256" git init -q --bare --object-format=sha256 "$W/r.git"
git -C "$A" remote add origin "$W/r.git"
op I-11 "push" git -C "$A" push -q -u origin main
op I-11 "clone" git clone -q "$W/r.git" "$W/c"
echo '$ git -C "$W/c" rev-parse --show-object-format'
FMT=$(git -C "$W/c" rev-parse --show-object-format)
echo "$FMT"
check I-11 "clone object format" sha256 "$FMT"
git -C "$W/c" switch -q -c feat
git -C "$W/c" commit -q --allow-empty -m feat
git -C "$W/c" switch -q main
op I-11 "merge --no-ff" git -C "$W/c" merge -q --no-ff feat -m "merge feat"
op I-11 "push of the merge" git -C "$W/c" push -q origin main
op I-11 "pull" git -C "$A" pull -q
echo "HEAD after pull: $(git -C "$A" rev-parse HEAD) (length $(git -C "$A" rev-parse HEAD | tr -d '\n' | wc -c))"
op I-11 "worktree add" git -C "$A" worktree add -q "$W/wt" -b w
op I-11 "worktree list" git -C "$A" worktree list
op I-11 "annotated tag" git -C "$A" tag -a v1 -m t
op I-11 "push --tags" git -C "$A" push -q --tags
echo '$ git ls-remote "$W/r.git"'
git ls-remote "$W/r.git"
RC=$?
echo "exit=$RC"
check I-11 "ls-remote" 0 "$(exitclass "$RC")"
LENGTHS=$(git ls-remote "$W/r.git" | awk '{print length($1)}' | sort -u | tr '\n' ' ' | sed 's/ $//')
check I-11 "ls-remote id lengths" 64 "$LENGTHS"
echo '$ git init --bare --object-format=sha1 "$W/r1.git" && git push "$W/r1.git" main'
git init -q --bare --object-format=sha1 "$W/r1.git"
git -C "$A" push "$W/r1.git" main 2>&1
RC=$?
echo "exit=$RC"
check I-11 "push to sha1 bare rejected" '!=0' "$(exitclass "$RC")"

section "I-12 backup with git clone --mirror, restore and integrity"
op I-12 "mirror" git clone -q --mirror --no-hardlinks "$A" "$W/m.git"
op I-12 "fsck mirror" git -C "$W/m.git" fsck --full --strict
op I-12 "restore from mirror" git clone -q "$W/m.git" "$W/rest"
op I-12 "fsck restore" git -C "$W/rest" fsck --full --strict
echo "format: mirror $(git -C "$W/m.git" rev-parse --show-object-format), restore $(git -C "$W/rest" rev-parse --show-object-format)"
check I-12 "mirror object format" sha256 "$(git -C "$W/m.git" rev-parse --show-object-format)"
check I-12 "restore object format" sha256 "$(git -C "$W/rest" rev-parse --show-object-format)"
H_A=$(git -C "$A" rev-parse HEAD)
H_M=$(git -C "$W/m.git" rev-parse HEAD)
H_R=$(git -C "$W/rest" rev-parse HEAD)
echo "HEAD original: $H_A"
echo "HEAD mirror:   $H_M"
echo "HEAD restore:  $H_R"
check I-12 "HEAD mirror = original" "$H_A" "$H_M"
check I-12 "HEAD restore = original" "$H_A" "$H_R"
echo "\$ git for-each-ref --format='%(refname) %(objectname)'   (original and mirror)"
git -C "$A" for-each-ref --format='%(refname) %(objectname)' > "$W/refs-a"
git -C "$W/m.git" for-each-ref --format='%(refname) %(objectname)' > "$W/refs-m"
cat "$W/refs-m"
check I-12 "references mirror = original" yes "$(cmp -s "$W/refs-a" "$W/refs-m" && echo yes || echo no)"
# Negative: a second disposable mirror; flip one byte of a loose object and let fsck find it.
git clone -q --mirror --no-hardlinks "$A" "$W/m2.git"
OBJ=$(find "$W/m2.git/objects" -type f -path '*/objects/[0-9a-f][0-9a-f]/*' | head -n 1)
if [ -z "$OBJ" ]; then
  echo "DEVIATION: no loose object in the second mirror; corruption test not run"
else
  echo "corrupted object: ${OBJ#"$W"/}"
  chmod u+w "$OBJ"
  ORIG=$(od -An -tu1 -j 10 -N 1 "$OBJ" | tr -d ' ')
  NEW=$(( (ORIG + 1) % 256 ))
  printf "$(printf '\\%03o' "$NEW")" | dd of="$OBJ" bs=1 seek=10 conv=notrunc 2>/dev/null
  echo "byte 10: $ORIG -> $NEW"
  echo '$ git -C "$W/m2.git" fsck --full --strict'
  git -C "$W/m2.git" fsck --full --strict 2>&1
  RC=$?
  echo "exit=$RC"
  check I-12 "corrupted object detected by fsck" '!=0' "$(exitclass "$RC")"
fi

section "HF-05 and I-16 gitleaks with sha256"
if ! command -v gitleaks >/dev/null 2>&1; then
  echo "gitleaks not installed: HF-05 reconfirmation and I-16 NOT RUN"
else
  echo '$ gitleaks version'
  VERSION=$(gitleaks version 2>&1)
  echo "$VERSION"
  check HF-05 "gitleaks version" 8.30.1 "$(printf '%s' "$VERSION" | sed 's/^v//')"
  G="$W/g"
  git init -q --object-format=sha256 "$G"
  printf 'clean file\n' > "$G/README.md"
  git -C "$G" add README.md
  git -C "$G" commit -q -m clean
  echo '$ gitleaks git --no-banner --redact -v "$W/g"   (clean repo)'
  gitleaks git --no-banner --redact -v "$G" 2>&1
  RC=$?
  echo "exit=$RC"
  check I-16 "gitleaks git on clean repo" 0 "$(exitclass "$RC")"
  echo '$ gitleaks dir --no-banner --redact "$W/g"   (clean tree)'
  gitleaks dir --no-banner --redact "$G" 2>&1
  RC=$?
  echo "exit=$RC"
  check I-16 "gitleaks dir on clean tree" 0 "$(exitclass "$RC")"
  # Synthetic secret: random, shaped like a GitHub classic token, belongs to no account. Never echoed.
  SECRET="ghp_$(LC_ALL=C tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 36)"
  printf 'token = "%s"\n' "$SECRET" > "$G/config.txt"
  git -C "$G" add config.txt
  git -C "$G" commit -q -m "add synthetic secret"
  SECRET_COMMIT=$(git -C "$G" rev-parse HEAD)
  echo "commit with the synthetic secret: $SECRET_COMMIT (length ${#SECRET_COMMIT})"
  echo '$ gitleaks git --no-banner --redact -v "$W/g"   (with the synthetic secret)'
  OUT=$(gitleaks git --no-banner --redact -v "$G" 2>&1)
  RC=$?
  printf '%s\n' "$OUT" | grep -vF "$SECRET"
  echo "exit=$RC"
  check I-16 "gitleaks git detects the secret" '!=0' "$(exitclass "$RC")"
  FOUND=$(printf '%s\n' "$OUT" | grep -oE 'Commit: *[0-9a-f]+' | head -n 1 | grep -oE '[0-9a-f]+$')
  check I-16 "finding cites the 64-character commit" "$SECRET_COMMIT" "${FOUND:-none}"
  check I-16 "secret redacted in the output" no "$(printf '%s' "$OUT" | grep -qF "$SECRET" && echo yes || echo no)"
  echo '$ gitleaks dir --no-banner --redact "$W/g"   (tree with the synthetic secret)'
  OUT=$(gitleaks dir --no-banner --redact "$G" 2>&1)
  RC=$?
  printf '%s\n' "$OUT" | grep -vF "$SECRET"
  echo "exit=$RC"
  check I-16 "gitleaks dir detects the secret" '!=0' "$(exitclass "$RC")"
  unset SECRET OUT
fi

section "Real repo unchanged (RN-05, RN-11)"
STATUS_AFTER=$(status_real)
echo "git status --porcelain before:"
printf '%s\n' "${STATUS_BEFORE:-<clean>}"
echo "git status --porcelain after:"
printf '%s\n' "${STATUS_AFTER:-<clean>}"
check RN-05 "real repo status unchanged" yes "$( [ "$STATUS_BEFORE" = "$STATUS_AFTER" ] && echo yes || echo no)"
