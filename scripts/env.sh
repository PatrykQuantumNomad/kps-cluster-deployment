#!/usr/bin/env bash

# Bash safeties: exit on error, no unset variables, pipelines can't hide errors
set -o errexit
set -o nounset
set -o pipefail

config_option=$1
path_to_env_file=$2

declare -A vars

# shellcheck disable=SC2002
# shellcheck disable=SC2046
while IFS='=' read -r key value; do
  vars[$key]=$value
done < <(awk '!/^\s*#/' "$path_to_env_file" | awk '!/^\s*$/')

# Validate the $config_option parameter and echo the corresponding variable value
case "$config_option" in
  SA_NAME|SA_KEY_PATH|PROJECT_ID|REGION|ZONE)
    echo "${vars[$config_option]:-}"
    ;;
  *)
    echo "Invalid option" >&2
    exit 1
    ;;
esac
