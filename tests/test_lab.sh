#!/bin/sh
# Checks that a lesson can never touch the learner's own project. Run: sh tests/test_lab.sh
set -eu
LAB_SH=$(cd "$(dirname "$0")/.." && pwd)/skills/what-i-built/scripts/lab.sh
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export TMPDIR="$work/tmp"
mkdir "$TMPDIR"

ok() { echo "ok - $1"; }
bad() { echo "FAILED - $1" >&2; exit 1; }
check() { name=$1; shift; if "$@"; then ok "$name"; else bad "$name"; fi; }
refuses() { name=$1; shift; if "$@" >/dev/null 2>&1; then bad "$name"; else ok "$name"; fi; }
commit() { git -C "$1" add -A -f; git -C "$1" -c user.name=t -c user.email=t@t -c commit.gpgsign=false commit -q -m x; }
# Every file, .git included, with its contents
snapshot() { (cd "$1" && find . -type f -exec cksum {} + | sort); }

app="$work/my app 100%"
git init -q "$app"
echo one >"$app/a.txt"
echo SECRET=1 >"$app/.env"
echo SECRET= >"$app/.env.example"
printf '#!/bin/sh\ntouch "%s/hook-ran"\n' "$work" >"$app/.git/hooks/post-checkout"
chmod +x "$app/.git/hooks/post-checkout"
echo "PASSWORD=old-secret" >"$app/old.txt"
commit "$app"
rm "$app/old.txt"
mkdir "$app/sub"
ln -s "$app/a.txt" "$app/absolute-link"
ln -s "../../../my app 100%/a.txt" "$app/sub/climbing-link"
ln -s ../a.txt "$app/sub/good-link"
ln -s .. "$app/sub/up"
# Looks like it points to deep/home, but going through "top" climbs out of the copy.
mkdir -p "$app/deep/er" "$app/deep/home" "$app/shallow"
echo decoy >"$app/deep/home/x"
echo x >"$app/shallow/x"
ln -s ../../shallow "$app/deep/er/top"
ln -s top/../../home/x "$app/deep/er/sneaky-link"
echo gone >"$app/deleted.txt"
commit "$app"
rm "$app/deleted.txt"
echo staged >"$app/staged.txt"
git -C "$app" add staged.txt
echo two >>"$app/a.txt"
echo new >"$app/untracked.txt"
before=$(snapshot "$app")

out=$(sh "$LAB_SH" start "$app")
lab=$(echo "$out" | sed -n 's/^Lab: //p')
copy="$lab/project"

check "uncommitted edits are in the copy" grep -q two "$copy/a.txt"
check ".env is left out" test ! -e "$copy/.env"
check ".env.example is kept" test -e "$copy/.env.example"
check "untracked files are left out" test ! -e "$copy/untracked.txt"
check "untracked files are listed" sh -c 'echo "$1" | grep -q untracked.txt' _ "$out"
check "staged files are in the copy" grep -q staged "$copy/staged.txt"
check "deleted files stay deleted" test ! -e "$copy/deleted.txt"
check "old commits are not in the copy" test "$(git -C "$copy" rev-list --all --count)" = 1
check "links back to the project are removed" sh -c '! [ -L "$1/absolute-link" ] && ! [ -L "$1/sub/climbing-link" ]' _ "$copy"
check "links that climb out through another link are removed" test ! -L "$copy/deep/er/sneaky-link"
check "links inside the project still work" grep -q one "$copy/sub/good-link"
check "the copy has no remote" test -z "$(git -C "$copy" remote)"
check "the copy starts clean" test -z "$(git -C "$copy" status --porcelain)"
check "the project's hooks do not run" test ! -e "$work/hook-ran"

seen=$(MY_API_KEY=hunter2 sh "$LAB_SH" online "$lab" env)
check "shell keys are not passed on" sh -c '! echo "$1" | grep -q hunter2' _ "$seen"
check "the real home folder is not used" sh -c 'echo "$1" | grep -qx "HOME=$2/home"' _ "$seen" "$lab"
check "commands run inside the copy" test "$(sh "$LAB_SH" online "$lab" pwd -P)" = "$copy"

# The internet must be blocked, or the command must not run at all.
if sh "$LAB_SH" run "$lab" true 2>/dev/null; then
  refuses "run blocks the internet" sh "$LAB_SH" run "$lab" curl -sS -m 5 https://example.com
  check "run still allows this computer" sh "$LAB_SH" run "$lab" python3 -c '
import socket, threading
s = socket.create_server(("127.0.0.1", 0))
threading.Thread(target=lambda: s.accept()[0].sendall(b"hi"), daemon=True).start()
assert socket.create_connection(s.getsockname(), 5).recv(2) == b"hi"'
  check "run does not act as the root user" test "$(sh "$LAB_SH" run "$lab" id -u)" = "$(id -u)"
elif [ -n "${REQUIRE_OFFLINE:-}" ]; then
  bad "this computer should be able to block the internet"
else
  echo "skipped - this computer cannot block the internet, so run refuses"
fi
check "online passes on the exit code too" sh -c 'c=0; sh "$1" online "$2" sh -c "exit 5" || c=$?; [ $c = 5 ]' _ "$LAB_SH" "$lab"
check "online hides shell keys too" sh -c '! MY_API_KEY=hunter2 sh "$1" online "$2" env | grep -q hunter2' _ "$LAB_SH" "$lab"
mkdir "$work/nobin"
for tool in sh git cat dirname; do ln -s "$(command -v $tool)" "$work/nobin/$tool"; done
refuses "run refuses when the internet cannot be blocked" env PATH="$work/nobin" sh "$LAB_SH" run "$lab" sh -c 'exit 0'

echo broken >"$copy/a.txt"
commit "$copy"
check "breaking the copy leaves the project and its .git unchanged" test "$before" = "$(snapshot "$app")"

refuses "stop refuses the real project" sh "$LAB_SH" stop "$app"
refuses "stop refuses an empty path" sh "$LAB_SH" stop ""
mkdir "$work/fake"; cp "$lab/.what-i-built-lab" "$work/fake/"
refuses "stop refuses a folder with a copied marker" sh "$LAB_SH" stop "$work/fake"
ln -s "$lab" "$work/link"
refuses "stop refuses a link" sh "$LAB_SH" stop "$work/link"
mkdir "$lab/home/ro"; touch "$lab/home/ro/f"; chmod a-w "$lab/home/ro"
sh "$LAB_SH" stop "$lab" >/dev/null
check "stop deletes the copy" test ! -e "$lab"
check "the project is still unchanged" test "$before" = "$(snapshot "$app")"

# Git sets these when it runs a hook or an alias.
lab=$(GIT_DIR="$app/.git" GIT_INDEX_FILE="$app/.git/index" sh "$LAB_SH" start "$app" | sed -n 's/^Lab: //p')
check "starting from a git hook leaves the project unchanged" test "$before" = "$(snapshot "$app")"
sh "$LAB_SH" stop "$lab" >/dev/null

edits="$work/edits"
git init -q "$edits"
git -C "$edits" config core.autocrlf true
printf 'one\r\n' >"$edits/windows.txt"
printf 'old\r\n' >"$edits/gone.txt"
commit "$edits"
printf 'two\r\n' >>"$edits/windows.txt"
rm "$edits/gone.txt"
mkdir "$edits/new folder"
echo new >"$edits/new folder/new file.txt"
ln -s windows.txt "$edits/new-link"
git -C "$edits" add -N . 2>/dev/null
before=$(snapshot "$edits")
printf '[core]\n\tautocrlf = true\n\tsafecrlf = true\n' >"$work/gitconfig"
lab=$(GIT_CONFIG_GLOBAL="$work/gitconfig" sh "$LAB_SH" start "$edits" | sed -n 's/^Lab: //p') || true
check "edits to files with Windows line endings are in the copy" cmp "$edits/windows.txt" "$lab/project/windows.txt"
check "files added with git add -N are in the copy" cmp "$edits/new folder/new file.txt" "$lab/project/new folder/new file.txt"
check "links added with git add -N are in the copy" test "$(readlink "$lab/project/new-link")" = windows.txt
check "deleted files stay deleted next to new ones" test ! -e "$lab/project/gone.txt"
check "copying edits leaves the project unchanged" test "$before" = "$(snapshot "$edits")"
sh "$LAB_SH" stop "$lab" >/dev/null

mkdir "$work/plain"
refuses "a folder without git is refused" sh "$LAB_SH" start "$work/plain"
check "and the reason is clear" sh -c 'sh "$1" start "$2" 2>&1 | grep -q "does not use git yet"' _ "$LAB_SH" "$work/plain"
echo garbage >"$work/plain/.git"
check "other git problems are not called a missing git" sh -c 'sh "$1" start "$2" 2>&1 | grep -q "could not open"' _ "$LAB_SH" "$work/plain"
git init -q "$work/empty"
refuses "a project with no tracked files is refused" sh "$LAB_SH" start "$work/empty"
git init -q "$work/sub"
git -C "$work/sub" update-index --add --cacheinfo "160000,$(git -C "$app" rev-parse HEAD),lib"
git -C "$work/sub" -c user.name=t -c user.email=t@t -c commit.gpgsign=false commit -q -m x
refuses "submodules are refused" sh "$LAB_SH" start "$work/sub"
check "refused starts leave nothing behind" test -z "$(ls -A "$TMPDIR")"
echo "All checks passed."
