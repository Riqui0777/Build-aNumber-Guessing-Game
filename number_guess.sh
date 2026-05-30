#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

RAND=$(( 1 + $RANDOM % 1001 ))
REGEX="[a-z]+|[A-Z]+"

echo "Enter your username: "
read NAME

NAME_DB=$($PSQL "SELECT * FROM player WHERE username = '$NAME'")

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
    echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses., with $USERNAME"
  done
fi

echo "Guess the secret number between 1 and 1000:"
input_valid

while [[ $NUM != $RAND && $NUM != 9999 ]]
do
  if [[ $NUM > $RAND ]]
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

echo "You guessed it in '$INTENTOS' tries. The secret number was '$RAND'. Nice job!"