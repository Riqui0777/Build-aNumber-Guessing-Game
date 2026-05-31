#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"
RAND=$(( 1 + $RANDOM % 1001 ))
REGEX="[a-z]+|[A-Z]+"
BEST=0
EXIT=0
GAMES=0

echo "Enter your username: "
read NAME

NAME_DB=$($PSQL "SELECT user_id, username, games_played, best_game FROM player WHERE username = '$NAME';")

input_valid() {
  read NUM
  if [[ $NUM =~  $REGEX ]]
  then
    echo "That is not an integer, guess again:"
    input_valid
  fi
}

if [[ -z $NAME_DB ]]
then
  echo "Welcome, $NAME! It looks like this is your first time here."
else
  echo $NAME_DB | while IFS='|' read ID_USER USERNAME GAMES_PLAYED BEST_GAME;
  do
    echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  done
  BEST=$($PSQL "SELECT best_game FROM player WHERE username = '$NAME'")
  GAMES=$($PSQL "SELECT games_played FROM player WHERE username = '$NAME'")
  EXIT=1
fi

echo "Guess the secret number between 1 and 1000:"
input_valid

INTENTOS=1

while [[ $NUM != $RAND && $NUM != 9999 ]]
do
  if [[ $NUM -gt $RAND ]]
  then
    INTENTOS=$(( INTENTOS + 1 ))
    echo "It's lower than that, guess again:"
    input_valid
  else
    INTENTOS=$(( INTENTOS + 1 ))
    echo "It's higher than that, guess again:"
    input_valid
  fi
done

GAMES=$(( GAMES + 1 ))

if [[ $INTENTOS -lt $BEST || $EXIT -eq 0 ]]
then
  BEST=$INTENTOS
fi

if [[ $EXIT -eq 0 ]]
then
  ADD=$($PSQL "INSERT INTO player(username, games_played, best_game) VALUES ('$NAME', '$GAMES', '$BEST');")
else
  UPDATE=$($PSQL "UPDATE player SET games_played = '$GAMES', best_game = '$BEST' WHERE username = '$NAME';")
fi

echo "You guessed it in $INTENTOS tries. The secret number was $RAND. Nice job!"