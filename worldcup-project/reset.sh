#!/usr/bin/env bash

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$(dirname -- "$SCRIPT_DIR")/.worldcup_config.sh"
source "$CONFIG_FILE" "$1"

PSQL="$PSQL_TEST_OR_PROD"

RESET() {
  RESET_TABLES=$($PSQL "TRUNCATE TABLE teams, games")
  RESET_TEAM_IDS=$($PSQL "ALTER SEQUENCE teams_team_id_seq RESTART WITH 1;")
  RESET_GAME_IDS=$($PSQL "ALTER SEQUENCE games_game_id_seq RESTART WITH 1;")
}

RESET
