#!/usr/bin/env sh

set -eu
if set -o pipefail 2>/dev/null; then
  :
fi

if [ "$#" -ne 1 ]; then
  echo "Usage: $0 <github-username>" >&2
  exit 1
fi

for cmd in curl jq; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Error: command $cmd is required. Please install it first." >&2
    exit 1
  fi
done

username="$1"
page=1
per_page=100
total_stars=0
total_forks=0

printf "%-40s %10s %10s\n" "Repository" "Stars" "Forks"

newline='
'
tab_char=$(printf '\t')

while :; do
  response="$(curl -sS -H "Accept: application/vnd.github+json" \
    -H "User-Agent: github-stats-script" \
    "https://api.github.com/users/${username}/repos?per_page=${per_page}&page=${page}" \
    -w '\n%{http_code}')"

  http_status=${response##*$newline}
  body=${response%$newline$http_status}

  if [ "$http_status" != "200" ]; then
    message="$(printf '%s' "$body" | jq -r '.message // empty')"
    if [ -n "$message" ]; then
      echo "Request failed: ${message}" >&2
    else
      echo "Request failed, HTTP status code: ${http_status}" >&2
    fi
    exit 1
  fi

  repo_count="$(printf '%s' "$body" | jq 'length')"
  if [ "$repo_count" -eq 0 ]; then
    break
  fi

  repo_data="$(printf '%s' "$body" | jq -r '.[] | [.name, .stargazers_count, .forks_count] | @tsv')"

  if [ -n "$repo_data" ]; then
    sorted_repo_data="$(printf '%s\n' "$repo_data" | sort -t"$tab_char" -k2,2nr)"
    if [ -z "$sorted_repo_data" ]; then
      continue
    fi
    while IFS="$tab_char" read -r name stars forks; do
      printf "%-40s %10s %10s\n" "$name" "$stars" "$forks"
      total_stars=$((total_stars + stars))
      total_forks=$((total_forks + forks))
    done <<EOF
$sorted_repo_data
EOF
  fi

  page=$((page + 1))
done

printf "%-40s %10s %10s\n" "总计" "$total_stars" "$total_forks"
