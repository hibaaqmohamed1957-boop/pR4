#!/bin/bash

PSQL="psql -X --username=freecodecamp --dbname=periodic_table -t --no-align -c"

if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
else
  if [[ $1 =~ ^[0-9]+$ ]]
  then
    ATOMIC_NUMBER_CHECK=$($PSQL "SELECT atomic_number FROM elements WHERE atomic_number=$1")
  else
    ATOMIC_NUMBER_CHECK=$($PSQL "SELECT atomic_number FROM elements WHERE name='$1' OR symbol='$1'")
  fi

  if [[ -z $ATOMIC_NUMBER_CHECK ]]
  then
    echo "I could not find that element in the database."
  else
    ELEMENT_INFO=$($PSQL "SELECT elements.atomic_number, name, symbol, type, atomic_mass, melting_point_celsius, boiling_point_celsius FROM elements
    INNER JOIN properties USING(atomic_number)
    INNER JOIN types USING(type_id)
    WHERE elements.atomic_number=$ATOMIC_NUMBER_CHECK")

    ATOMIC_NUMBER=$(echo $ELEMENT_INFO | cut -d '|' -f 1 | sed 's/^ *//;s/ *$//')
    NAME=$(echo $ELEMENT_INFO | cut -d '|' -f 2 | sed 's/^ *//;s/ *$//')
    SYMBOL=$(echo $ELEMENT_INFO | cut -d '|' -f 3 | sed 's/^ *//;s/ *$//')
    TYPE=$(echo $ELEMENT_INFO | cut -d '|' -f 4 | sed 's/^ *//;s/ *$//')
    MASS=$(echo $ELEMENT_INFO | cut -d '|' -f 5 | sed 's/^ *//;s/ *$//')
    MELTING_POINT_CELSIUS=$(echo $ELEMENT_INFO | cut -d '|' -f 6 | sed 's/^ *//;s/ *$//')
    BOILING_POINT_CELSIUS=$(echo $ELEMENT_INFO | cut -d '|' -f 7 | sed 's/^ *//;s/ *$//')

    echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING_POINT_CELSIUS celsius and a boiling point of $BOILING_POINT_CELSIUS celsius."
  fi
fi

# Script to look up element info by atomic number, symbol, or name
# fixed atomic mass decimal trimming logic
# refactored sed commands for trimming whitespace
# tested with hydrogen, output confirmed correct
