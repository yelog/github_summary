#!/usr/bin/env sh

set -eu
if set -o pipefail 2>/dev/null; then
  :
fi

repeat_char() {
  count=$1
  char=$2
  if [ "$count" -le 0 ]; then
    printf ''
    return
  fi
  # shellcheck disable=SC2059
  printf '%*s' "$count" '' | tr ' ' "$char"
}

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
rows=""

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
      total_stars=$((total_stars + stars))
      total_forks=$((total_forks + forks))
      rows="${rows}${rows:+$newline}${name}${tab_char}${stars}${tab_char}${forks}"
    done <<EOF
$sorted_repo_data
EOF
  fi

  page=$((page + 1))
done

header_repo='Repository'
header_star='Stars'
header_fork='Forks'
total_label='Total'
total_stars_str=$(printf '%s' "$total_stars")
total_forks_str=$(printf '%s' "$total_forks")

name_width=${#header_repo}
star_width=${#header_star}
fork_width=${#header_fork}

if [ ${#total_label} -gt "$name_width" ]; then
  name_width=${#total_label}
fi
if [ ${#total_stars_str} -gt "$star_width" ]; then
  star_width=${#total_stars_str}
fi
if [ ${#total_forks_str} -gt "$fork_width" ]; then
  fork_width=${#total_forks_str}
fi

if [ -n "$rows" ]; then
  while IFS="$tab_char" read -r name stars forks; do
    if [ ${#name} -gt "$name_width" ]; then
      name_width=${#name}
    fi
    if [ ${#stars} -gt "$star_width" ]; then
      star_width=${#stars}
    fi
    if [ ${#forks} -gt "$fork_width" ]; then
      fork_width=${#forks}
    fi
  done <<EOF
$rows
EOF
fi

name_border_width=$((name_width + 2))
star_border_width=$((star_width + 2))
fork_border_width=$((fork_width + 2))

border_line="+$(repeat_char "$name_border_width" '-')+$(repeat_char "$star_border_width" '-')+$(repeat_char "$fork_border_width" '-')+"

printf '%s\n' "$border_line"
printf '| %-*s | %*s | %*s |\n' "$name_width" "$header_repo" "$star_width" "$header_star" "$fork_width" "$header_fork"
printf '%s\n' "$border_line"

if [ -n "$rows" ]; then
  while IFS="$tab_char" read -r name stars forks; do
    printf '| %-*s | %*s | %*s |\n' "$name_width" "$name" "$star_width" "$stars" "$fork_width" "$forks"
  done <<EOF
$rows
EOF
  printf '%s\n' "$border_line"
else
  printf '%s\n' "$border_line"
fi

printf '| %-*s | %*s | %*s |\n' "$name_width" "$total_label" "$star_width" "$total_stars_str" "$fork_width" "$total_forks_str"
printf '%s\n' "$border_line"
