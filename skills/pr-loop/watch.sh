#!/bin/bash
# Prints one line per PR that needs my review: a review request, a head that moved since my last review, or a
# dismissed review, as "<event> <owner/name>#<number> <head sha>". My own PRs are left out, since my replies there count
# as reviews. Pass the repos to watch as owner/name; with none it watches the checkout it runs from. State lives in
# $TMPDIR so a re-armed watch stays quiet, and --fresh clears it so the first poll lists everything already waiting.
set -o pipefail
export LC_ALL=C
fresh=
[ "$1" = --fresh ] && { fresh=1; shift; }
me=$(gh api user --jq .login) || exit 1
repos=("$@")
if [ ${#repos[@]} -eq 0 ]; then
  repos=("$(gh repo view --json nameWithOwner --jq .nameWithOwner)") || exit 1
fi
state="${TMPDIR:-/tmp}/pr-loop-$(IFS=+; echo "${repos[*]}" | tr / -).state"
[ -n "$fresh" ] && rm -f "$state"
touch "$state"
failing=

poll_repo() {
  local repo=$1
  {
    gh pr list -R "$repo" --search "review-requested:@me draft:false" \
      --json number,headRefOid --jq '.[] | "review-requested #\(.number) \(.headRefOid)"' &&
    gh api graphql -f owner="${repo%/*}" -f name="${repo#*/}" -f me="$me" -f query='
      query($owner: String!, $name: String!, $me: String!) { repository(owner: $owner, name: $name) {
        pullRequests(states: OPEN, first: 100, orderBy: {field: UPDATED_AT, direction: DESC}) {
          nodes { number isDraft headRefOid author { login } reviews(last: 1, author: $me) { nodes { state commit { oid } } } } } } }' \
      --jq '.data.repository.pullRequests.nodes[] | select((.isDraft | not) and .author.login != "'"$me"'") | . as $pr | .reviews.nodes[]
        | if .state == "DISMISSED" then "review-dismissed #\($pr.number) \($pr.headRefOid)"
          elif .state != "APPROVED" and .commit.oid != $pr.headRefOid then "moved-since-my-review #\($pr.number) \($pr.headRefOid)"
          else empty end'
  } | sed "s|#|$repo#|"
}

poll() {
  for repo in "${repos[@]}"; do
    poll_repo "$repo" || return 1
  done | sort
}

while true; do
  if cur=$(poll 2>"$state.err"); then
    failing=
    printf '%s' "$cur${cur:+$'\n'}" > "$state.new"
    comm -13 "$state" "$state.new"
    mv "$state.new" "$state"
  elif [ -z "$failing" ]; then
    failing=1
    echo "poll failed: $(head -c 500 "$state.err" | tr '\n' ' ')"
  fi
  sleep 60
done
