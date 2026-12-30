#!/bin/sh
# Makes a temporary copy of a project, so a lesson can break things without touching the original.
#
#   sh lab.sh start [project]     make the copy and print its folder
#   sh lab.sh run <lab> <cmd...>  run a command inside the copy, without your keys or logins
#   sh lab.sh stop <lab>          delete the copy
#
# This is a safe copy, not a sandbox: code in it can still use the network.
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
  [ -f "$real/$MARKER" ] && [ "$(cat "$real/$MARKER")" = "$real" ] || fail "not a lab folder: $1"
  echo "$real"
}

# Git without the user's hooks, and without refreshing files inside the original .git.
quiet_git() {
  GIT_OPTIONAL_LOCKS=0 git -c core.hooksPath=/dev/null -c core.fsmonitor=false "$@"
}

start() {
  top=$(git -C "$1" rev-parse --show-toplevel 2>/dev/null) || fail "this project does not use git yet, so there is no safe way to copy it"
  git -C "$top" rev-parse -q --verify HEAD >/dev/null || fail "this project has no commits yet"
  if quiet_git -C "$top" ls-files -s | grep -q '^160000'; then
    fail "projects with git submodules are not supported"
  fi

  # /tmp is often kept in memory on Linux, and installing packages can fill it.
  lab=$(mktemp -d "${TMPDIR:-/var/tmp}/what-i-built.XXXXXX" 2>/dev/null) ||
    lab=$(mktemp -d /tmp/what-i-built.XXXXXX) || fail "could not create a temporary folder"
  lab=$(cd "$lab" && pwd -P)
  trap 'rm -rf -- "$lab"' EXIT
  trap 'exit 1' HUP INT TERM
  mkdir "$lab/home" "$lab/tmp"
  copy=$lab/project

  quiet_git clone -q --shared --no-tags --template= -- "$top" "$copy"
  git -C "$copy" remote remove origin

  # Bring over edits that are not committed yet, so the copy matches what the learner sees.
  quiet_git -C "$top" -c diff.noprefix=false -c diff.mnemonicPrefix=false \
    diff HEAD --binary --no-ext-diff --no-textconv --no-color >"$lab/edits.patch"
  if [ -s "$lab/edits.patch" ]; then
    quiet_git -C "$copy" apply --whitespace=nowarn "$lab/edits.patch"
    echo "Included your uncommitted edits."
  fi
  rm "$lab/edits.patch"

  find "$copy" -path "$copy/.git" -prune -o \( -name '.env' -o -name '.env.*' -o -name '.envrc' \) \
    ! -name '*.example' ! -name '*.sample' ! -name '*.template' \( -type f -o -type l \) -exec rm -f {} +

  # A starting point, so "git diff" in the copy shows only what the lesson removed.
  quiet_git -C "$copy" add -A
  quiet_git -C "$copy" -c user.name=lab -c user.email=lab@localhost -c commit.gpgsign=false \
    commit -q --allow-empty -m "Lesson starting point"

  missing=$(quiet_git -C "$top" ls-files --others --exclude-standard)
  if [ -n "$missing" ]; then
    echo "Not copied, because git does not track them:"
    echo "$missing" | sed 's/^/  /'
  fi

  echo "$lab" >"$lab/$MARKER"
  trap - EXIT HUP INT TERM
  echo "Lab: $lab"
  echo "Project copy: $copy"
}

run() {
  lab=$(lab_path "$1")
  shift
  [ $# -gt 0 ] || fail "nothing to run"
  cd "$lab/project"
  exec env -i PATH="$PATH" HOME="$lab/home" TMPDIR="$lab/tmp" LANG="${LANG:-C}" TERM="${TERM:-dumb}" CI=1 "$@"
}

stop() {
  lab=$(lab_path "$1")
  chmod -R u+w "$lab" # some package caches are read-only
  rm -rf -- "$lab"
  echo "Deleted the copy. Your project was not changed."
}

case "${1:-}" in
  start) start "${2:-.}" ;;
  run) [ $# -ge 2 ] || fail "which lab?"; shift; run "$@" ;;
  stop) stop "${2:-}" ;;
  *) sed -n '2,8s/^# \{0,1\}//p' "$0"; exit 1 ;;
esac
