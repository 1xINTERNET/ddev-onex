#!/usr/bin/env bash

## #ddev-generated
#
# Shared helper library for 1x DDEV host commands.
# Source this from any 1x-* command with:
#   source "${BASH_SOURCE%/*}/1x-lib.sh"
#
# No ## Usage: header, so DDEV will not register this as a command.

# Colors for printing messages.
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BROWN='\033[0;33m'
NC='\033[0m' # No Color

# Cross-platform "sed"
sed_compat() {
  case "$OSTYPE" in
    darwin*)
      # BSD sed (macOS) needs '' after -i
      local args=()
      for arg in "$@"; do
        if [[ "$arg" == "-i" ]]; then
          args+=("-i" "")
        else
          args+=("$arg")
        fi
      done
      sed "${args[@]}"
      ;;
    linux*)
      sed "$@"
      ;;
    *)
      echo "sed_compat: unsupported platform: $OSTYPE" >&2
      return 1
      ;;
  esac
}

# npm token for the 1xINTERNET GitLab registries. The key on /api/v4/ is more specific than
# the //git.1xinternet.de/ key in the Onyx theme's .npmrc, so npm uses it there too (#76).
NPM_TOKEN_KEY='//git.1xinternet.de/api/v4/:_authToken'

# Prints the GitLab token of an .npmrc: the /api/v4/ key first, then the old host-wide key.
npmrc_get_token() {
  local file="$1" key token
  [ -f "$file" ] || return 0
  for key in '//git\.1xinternet\.de/api/v4/:_authToken' '//git\.1xinternet\.de/:_authToken'; do
    token=$(sed -n "s#^${key}[[:space:]]*=[[:space:]]*##p" "$file" | head -n 1)
    case "$token" in
      '' | '${'*) continue ;;
    esac
    printf '%s' "$token"
    return 0
  done
}

# Replaces every git.1xinternet.de token of an .npmrc with the /api/v4/ key. Other lines stay.
npmrc_set_token() {
  local file="$1" token="$2"
  [ -e "$file" ] || (umask 077 && touch "$file")
  sed_compat -i '/^\/\/git\.1xinternet\.de\/.*:_authToken/d' "$file"
  if [ -s "$file" ] && [ -n "$(tail -c 1 "$file")" ]; then
    echo >> "$file"
  fi
  echo "${NPM_TOKEN_KEY}=${token}" >> "$file"
}

# Cross-platform "date"
date_compat() {
  case "$OSTYPE" in
    darwin*)
      # BSD date (macOS) lacks GNU extensions
      if command -v gdate >/dev/null 2>&1; then
        gdate "$@"
      else
        date "$@"
      fi
      ;;
    linux*)
      date "$@"
      ;;
    *)
      echo "date_compat: unsupported platform: $OSTYPE" >&2
      return 1
      ;;
  esac
}

# Cross-platform "open"
open_compat() {
  case "$OSTYPE" in
    darwin*)
      open "$@"
      ;;
    linux*)
      xdg-open "$@"
      ;;
    *)
      echo "open_compat: unsupported platform: $OSTYPE" >&2
      return 1
      ;;
  esac
}

# Cross-platform "jq"
jq_compat() {
  if command -v jq >/dev/null 2>&1; then
    jq "$@"
  elif command -v docker >/dev/null 2>&1; then
    docker run --rm -i ghcr.io/jqlang/jq "$@"
  else
    echo "Error: jq not found and docker is not available. Please install jq or docker." >&2
    return 1
  fi
}