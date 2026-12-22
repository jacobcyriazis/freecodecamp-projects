#!/usr/bin/env bash

# ~~~~~ NUMBER GUESSING GAME ~~~~~

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$(dirname -- "$SCRIPT_DIR")/.number_guesser_config.sh"

if [[ ! -f "$CONFIG_FILE" ]]; then
  echo "Missing config file: $CONFIG_FILE" >&2
  exit 1
fi

source "$CONFIG_FILE"

SECRET_NUMBER=( $(( (RANDOM % 1000) + 1 )) )

# FUNCTIONS
USERNAME_CHECK() {

  echo -e "\nEnter your username:\n"

  read USERNAME
  declare -g USERNAME=$USERNAME

  if [[ $USERNAME == $($PSQL "SELECT username FROM user_info WHERE username = '$USERNAME'") ]]; then

    USER_INFO=$($PSQL "SELECT * FROM user_info WHERE username = '$USERNAME'")

    echo "$USER_INFO" | while IFS="|" read -r USER_ID USERNAME GAMES_PLAYED BEST_GAME; do

      echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
      FIRST_TIME=FALSE
    
    done

  else

    ENTER_USERNAME=$($PSQL "INSERT INTO user_info (username) VALUES ('$USERNAME')")

    echo -e "\nWelcome, $USERNAME! It looks like this is your first time here."

    FIRST_TIME=TRUE

  fi

}



GUESSING_GAME() {

  echo -e "\nGuess the secret number between 1 and 1000:\n"

    read GUESS

    TRIES=1

      until [[ $GUESS == $SECRET_NUMBER ]]; do

        if ! [[ $GUESS =~ ^[0-9]+$ ]]; then
          echo "That is not an integer, guess again:"

        elif (( $GUESS < $SECRET_NUMBER )); then
          ((TRIES++))
          echo "It's higher than that, guess again:"

        elif (( $GUESS > $SECRET_NUMBER )); then
          ((TRIES++))
          echo "It's lower than that, guess again:"

        fi

        read GUESS

      done

  echo -e "\nYou guessed it in $TRIES tries. The secret number was $SECRET_NUMBER. Nice job!"

  if [[ "$FIRST_TIME" == "TRUE" ]]; then

    NEW_INFO=$($PSQL "UPDATE user_info SET games_played = 1, best_game = $TRIES WHERE username = '$USERNAME'")

  else 

    UPDATE_GAMES=$($PSQL "UPDATE user_info SET games_played = games_played + 1 WHERE username = '$USERNAME'")

    BEST_GAME=$($PSQL "SELECT best_game FROM user_info WHERE username = '$USERNAME'")
    if ! [[ $BEST_GAME < $TRIES ]]; then

      UPDATE_BEST=$($PSQL "UPDATE user_info SET best_game = $TRIES WHERE username = '$USERNAME'")

    fi

  fi

}

# MAIN SCRIPT LOGIC
USERNAME_CHECK
GUESSING_GAME
