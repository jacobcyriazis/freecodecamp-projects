#!/usr/bin/env bash

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$(dirname -- "$SCRIPT_DIR")/.psql_config.sh"

if [[ ! -f "$CONFIG_FILE" ]]; then
  echo "Missing config file: $CONFIG_FILE" >&2
  exit 1
fi

source "$CONFIG_FILE" "$1"

# VARIABLES
ALL_TEAMS=$(mawk -F ',' 'NR > 1 {print $3; print $4}' games.csv | sort -u)


#FUNCTIONS
INSERT_DATA() {

  echo "$ALL_TEAMS" | while read TEAM
  do

  INSERT_TEAM_RESULTS=$($PSQL "INSERT INTO teams(name) VALUES('$TEAM')")

  done

  tail -n +2 games.csv | while IFS=',' read -r YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
  do

  WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$WINNER'")

  OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$OPPONENT'")

  WINNER=$WINNER_ID
  OPPONENT=$OPPONENT_ID

  INSERT_GAME_RESULTS=$($PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($YEAR, '$ROUND', $WINNER_ID, $OPPONENT_ID, $WINNER_GOALS, $OPPONENT_GOALS)")

  done
}

INSERT_DATA
