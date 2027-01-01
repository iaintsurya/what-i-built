#!/bin/sh
# Makes a temporary copy of a project, so a lesson can break things without touching the original.
#
#   sh lab.sh start [project]        make the copy and print its folder
#   sh lab.sh run <lab> <cmd...>     run a command in the copy, with the internet blocked
#   sh lab.sh online <lab> <cmd...>  the same with internet, for installing packages
#   sh lab.sh stop <lab>             delete the copy
#
# Commands don't get your keys or logins, but they still run as you and can read your files.
set -eu

MARKER=.what-i-built-lab

fail() {
  echo "lab: $*" >&2
  exit 1
}

# Prints the real path of a lab, or stops if this script did not make it.
lab_path() {
  [ -n "$1" ] && [ -d "$1" ] && [ ! -L "$1" ] || fail "not a lab folder: $1"
  real=$(cd "$1" && pwd -P)
  case "${real##*/}" in what-i-built.*) ;; *) fail "not a lab folder: $1" ;; esac
  [ -f "$real/$MARKER" ] && [ "$(cat "$real/$MARKER")" = "$real" ] || fail "not a lab folder: $1"
  echo "$real"
}

# Git without hooks or large-file downloads, and without refreshing files inside the original .git.
quiet_git() {
  GIT_OPTIONAL_LOCKS=0 GIT_LFS_SKIP_SMUDGE=1 git -c core.hooksPath=/dev/null -c core.fsmonitor=false \
    -c core.splitIndex=false -c core.safecrlf=false "$@"
}

# A link that leads out of the copy could let a lesson change the original project.
remove_outside_links() {
  find "$1" -path "$1/.git" -prune -o -type l -exec sh -c '
    root=$1; shift
    for link; do
      target=$(readlink "$link")
      case "$target" in
        /*) inside= ;;
        *) inside=$(cd "$(dirname "$link")" && cd -P "$(dirname "$target")" 2>/dev/null && pwd -P) || inside= ;;
      esac
      case "$inside/" in
        "$root"/*) [ "${target##*/}" != ".." ] || rm -f "$link" ;;
        *) rm -f "$link" ;;
      esac
    done' _ "$1" {} +
}

start() {
  command -v git >/dev/null || fail "git is not installed"
  # Git hooks and aliases set GIT_DIR, which would send the commit below to the original project.
  for name in $(git rev-parse --local-env-vars); do unset "$name"; done
  top=$(LC_ALL=C git -C "$1" rev-parse --show-toplevel 2>&1) || case "$top" in
    *"not a git repository"*) fail "this project does not use git yet, so there is no safe way to copy it" ;;
    *) fail "git could not open this project: $top" ;;
  esac
  tracked=$(quiet_git -C "$top" ls-files -s)
  [ -n "$tracked" ] || fail "git is not tracking any files in this project yet"
  if echo "$tracked" | grep -q '^160000'; then
    fail "projects with git submodules are not supported"
  fi
  [ -z "$(quiet_git -C "$top" ls-files -u)" ] || fail "this project is in the middle of a merge. Finish it first"

  # /tmp is often kept in memory on Linux, and installing packages can fill it.
  lab=$(mktemp -d "${TMPDIR:-/var/tmp}/what-i-built.XXXXXX" 2>/dev/null) ||
    lab=$(mktemp -d /tmp/what-i-built.XXXXXX) || fail "could not create a temporary folder"
  lab=$(cd "$lab" && pwd -P)
  trap 'rm -rf -- "$lab"' EXIT
  trap 'exit 1' HUP INT TERM
  copy=$lab/project
  mkdir "$lab/home" "$lab/tmp" "$copy"

  # Files with edits that are not saved in git yet. "edited" leaves out the deleted ones.
  quiet_git -C "$top" diff --name-only --no-renames -z >"$lab/changed"
  quiet_git -C "$top" diff --name-only --no-renames --diff-filter=d -z >"$lab/edited"

  # Copy the files only. Old commits can hold passwords that were deleted later.
  (
    cd "$top"
    cp "$(git rev-parse --git-path index)" "$lab/index"
    export GIT_INDEX_FILE="$lab/index"
    quiet_git update-index -z --force-remove --stdin <"$lab/changed"
    quiet_git checkout-index -a --prefix="$copy/"
  )
  quiet_git -C "$copy" init -q --template=

  # Copy edited files as they are, so the copy matches what the learner sees.
  # A patch would fail on Windows line endings and on files added with "git add -N".
  (
    cd "$top"
    xargs -0 sh -ec '
      copy=$1; shift
      for file; do
        new=$copy/$file
        [ -d "${new%/*}" ] || mkdir -p "${new%/*}"
        if [ -L "./$file" ]; then cp -RP "./$file" "$new"; else cp "./$file" "$new"; fi
      done' _ "$copy" <"$lab/edited"
  )
  rm "$lab/changed" "$lab/edited" "$lab/index"

  find "$copy" -path "$copy/.git" -prune -o \
    \( -name '.env' -o -name '.env.*' -o -name '.envrc' -o -name '.dev.vars' -o -name '.netrc' -o -name '.pgpass' \) \
    ! -name '*.example' ! -name '*.sample' ! -name '*.template' \( -type f -o -type l \) -exec rm -f {} +
  remove_outside_links "$copy"

  # A starting point, so "git diff" in the copy shows only what the lesson removed.
  quiet_git -C "$copy" add -A -f
  quiet_git -C "$copy" -c user.name=lab -c user.email=lab@localhost -c commit.gpgsign=false \
    commit -q --allow-empty -m "Lesson starting point"

  missing=$(quiet_git -C "$top" ls-files --others --exclude-standard)
  if [ -n "$missing" ]; then
    echo "Not copied, because git does not track them:"
    echo "$missing" | sed -n -e 's/^/  /' -e '1,20p' -e '21s/.*/  and more/p'
  fi

  echo "$lab" >"$lab/$MARKER"
  trap - EXIT HUP INT TERM
  echo "Lab: $lab"
  echo "Project copy: $copy"
}

# Runs a command with only the settings it needs, so keys in the terminal are not passed on.
clean() {
  cd "$lab/project"
  exec env -i PATH="$PATH" HOME="$lab/home" TMPDIR="$lab/tmp" LANG="${LANG:-C}" TERM="${TERM:-dumb}" CI=1 "$@"
}

run() {
  mac_rules='(version 1)(allow default)(deny network-outbound (remote ip))(allow network-outbound (remote ip "localhost:*"))'
  if bwrap --dev-bind / / --unshare-net true 2>/dev/null; then
    clean bwrap --dev-bind / / --unshare-net --die-with-parent -- "$@"
  elif unshare --map-current-user --net --keep-caps sh -c 'ip link set lo up' 2>/dev/null; then
    clean unshare --map-current-user --net --keep-caps sh -c 'ip link set lo up; exec "$@"' _ "$@"
  elif [ "$(uname)" = Darwin ] && sandbox-exec -p "$mac_rules" true 2>/dev/null; then
    clean sandbox-exec -p "$mac_rules" "$@"
  fi
  fail "cannot block the internet on this computer, so nothing was run"
}

stop() {
  lab=$(lab_path "$1")
  chmod -R u+w "$lab" # some package caches are read-only
  rm -rf -- "$lab"
  echo "Deleted the copy."
}

action=${1:-}
case "$action" in
  start) start "${2:-.}" ;;
  run | online)
    [ $# -ge 3 ] || fail "usage: lab.sh $action <lab> <command>"
    lab=$(lab_path "$2")
    shift 2
    if [ "$action" = run ]; then run "$@"; else clean "$@"; fi
    ;;
  stop) stop "${2:-}" ;;
  *) sed -n '2,9s/^# \{0,1\}//p' "$0"; exit 1 ;;
esac
