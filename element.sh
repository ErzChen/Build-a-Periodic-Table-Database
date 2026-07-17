#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=periodic_table --tuples-only --no-align -c"

if [[ -z "$1" ]]; then
  echo "Please provide an element as an argument."
  exit 0
fi

if [[ "$1" =~ ^[0-9]+$ ]]; then
  ATOMIC_NUMBER=$1
elif [[ "$1" =~ ^[A-Za-z]{1,2}$ ]]; then
  INPUT_SYMBOL=$(echo "$1" | sed -E 's/^(.)(.*)$/\U\1\L\2/')
  ATOMIC_NUMBER=$($PSQL "SELECT atomic_number FROM elements WHERE symbol='$INPUT_SYMBOL'")
else
  INPUT_NAME=$(echo "$1" | sed -E 's/^(.)(.*)$/\U\1\L\2/')
  ATOMIC_NUMBER=$($PSQL "SELECT atomic_number FROM elements WHERE name='$INPUT_NAME'")
fi

if [[ -z $ATOMIC_NUMBER ]]; then
  echo "I could not find that element in the database."
  exit 0
fi

ELEMENT_DATA=$($PSQL "SELECT atomic_number, name, symbol, type, atomic_mass, melting_point_celsius, boiling_point_celsius FROM elements JOIN properties USING(atomic_number) JOIN types USING(type_id) WHERE atomic_number=$ATOMIC_NUMBER")

echo "$ELEMENT_DATA" | while IFS="|" read -r ATOMIC_NUMBER NAME SYMBOL TYPE ATOMIC_MASS MELTING_POINT_CELSIUS BOILING_POINT_CELSIUS
do
  echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MELTING_POINT_CELSIUS celsius and a boiling point of $BOILING_POINT_CELSIUS celsius."
done
