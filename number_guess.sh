#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

RAND=$(( 1 + $RANDOM % 1001 ))

echo "Enter your username: "
read NAME

NAME_DB=$($PSQL "SELECT * FROM player WHERE username = '$NAME'")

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
read NUM

INTENTOS=0

while [[ $NUM != $RAND && $NUM != 9999 ]]
do
  if [[ $NUM > $RAND ]]
  then
    INTENTOS=$(( INTENTOS + 1 ))
    echo "It's lower than that, guess again:"
    read NUM
  else
    INTENTOS=$(( INTENTOS + 1 ))
    echo "It's higher than that, guess again:"
    read NUM
  fi
done

echo "You guessed it in '$INTENTOS' tries. The secret number was '$RAND'. Nice job!"