#!/usr/bin/env bash

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$(dirname -- "$SCRIPT_DIR")/.number_guesser_config.sh"

if [[ ! -f "$CONFIG_FILE" ]]; then
  echo "Missing config file: $CONFIG_FILE" >&2
  exit 1
fi

source "$CONFIG_FILE"

RESET() {
  RESET_TABLES=$($PSQL "TRUNCATE TABLE user_info RESTART IDENTITY")
}

RESET
