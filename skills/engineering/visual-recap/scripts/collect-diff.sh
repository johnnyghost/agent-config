#!/usr/bin/env bash
# collect-diff.sh — gather the raw facts a visual recap is built from.
#
# Usage:
#   collect-diff.sh                 # merge-base of HEAD with origin/main|main|origin/master|master
#   collect-diff.sh <base-branch>   # e.g. develop
#   collect-diff.sh <a>..<b>        # explicit range
#   collect-diff.sh <commit>        # a single commit
#   collect-diff.sh --uncommitted   # staged + unstaged changes vs HEAD, plus untracked files
#   collect-diff.sh --pr <number>   # GitHub PR (requires gh)
#
# Prints labelled sections (SCOPE, STAT, NAME-STATUS, NUMSTAT, COMMITS) to stdout.
# Read the full patch afterwards with the DIFF_CMD printed in the SCOPE section.

set -euo pipefail

die() { echo "error: $*" >&2; exit 1; }

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || die "not inside a git repository"

mode="range"
arg="${1:-}"

if [ "$arg" = "--pr" ]; then
  [ $# -ge 2 ] || die "--pr requires a number"
  command -v gh >/dev/null 2>&1 || die "gh CLI not found"
  pr="$2"
  echo "== SCOPE =="
  gh pr view "$pr" --json number,title,headRefName,baseRefName,url,author \
    --template '{{.title}} (#{{.number}}) by {{.author.login}}{{"\n"}}{{.headRefName}} -> {{.baseRefName}}{{"\n"}}{{.url}}{{"\n"}}'
  echo "DIFF_CMD: gh pr diff $pr"
  echo
  echo "== FILES (status: read the diff headers) =="
  gh pr diff "$pr" --name-only
  echo
  echo "== NUMSTAT =="
  gh pr view "$pr" --json files --template '{{range .files}}{{.additions}}{{"\t"}}{{.deletions}}{{"\t"}}{{.path}}{{"\n"}}{{end}}'
  echo
  echo "== COMMITS =="
  gh pr view "$pr" --json commits --template '{{range .commits}}{{.oid | printf "%.7s"}} {{.messageHeadline}}{{"\n"}}{{end}}'
  exit 0
fi

if [ "$arg" = "--uncommitted" ]; then
  range="HEAD"
  label="uncommitted changes (staged + unstaged + untracked) vs HEAD"
  log_range=""
elif [ -z "$arg" ]; then
  base=""
  for ref in origin/main main origin/master master; do
    if git rev-parse --verify --quiet "$ref" >/dev/null; then base="$ref"; break; fi
  done
  [ -n "$base" ] || die "no base found (tried origin/main, main, origin/master, master); pass one explicitly"
  range="$base...HEAD"
  label="$(git rev-parse --abbrev-ref HEAD) vs $base (merge-base)"
  log_range="$base..HEAD"
elif [[ "$arg" == *..* ]]; then
  range="$arg"
  label="range $arg"
  log_range="${arg/.../..}"
elif git rev-parse --verify --quiet "refs/heads/$arg" >/dev/null || git rev-parse --verify --quiet "refs/remotes/$arg" >/dev/null; then
  range="$arg...HEAD"
  label="$(git rev-parse --abbrev-ref HEAD) vs $arg (merge-base)"
  log_range="$arg..HEAD"
elif git rev-parse --verify --quiet "$arg^{commit}" >/dev/null; then
  mode="commit"
  range="$arg^!"
  label="commit $(git rev-parse --short "$arg")"
  log_range="$arg^!"
else
  die "cannot resolve '$arg' as a branch, range, or commit"
fi

echo "== SCOPE =="
echo "$label"
echo "repo: $(basename "$(git rev-parse --show-toplevel)")"
if [ "$mode" = "commit" ]; then
  echo "DIFF_CMD: git show $arg"
else
  echo "DIFF_CMD: git diff $range"
fi
echo
echo "== STAT =="
git diff --stat $range
echo
echo "== NAME-STATUS =="
git diff --name-status -M $range
echo
echo "== NUMSTAT =="
git diff --numstat -M $range
if [ -n "$log_range" ]; then
  echo
  echo "== COMMITS =="
  git log --oneline --no-decorate $log_range
fi
if [ "$arg" = "--uncommitted" ]; then
  untracked="$(git ls-files --others --exclude-standard)"
  if [ -n "$untracked" ]; then
    echo
    echo "== UNTRACKED (added; numstat and per-file DIFF_CMD) =="
    while IFS= read -r f; do
      printf '%s\t0\t%s\n' "$(wc -l < "$f" | tr -d ' ')" "$f"
    done <<< "$untracked"
    while IFS= read -r f; do
      echo "DIFF_CMD: git diff --no-index /dev/null $f"
    done <<< "$untracked"
  fi
fi
