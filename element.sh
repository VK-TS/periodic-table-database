#!/bin/bash

if [[ -z $1 ]]; then
  echo "Please provide an element as an argument."
  exit
fi

# Query the database for the element
RESULT=$(psql --username=freecodecamp --dbname=periodic_table -t -c "
SELECT 
  e.atomic_number,
  e.name,
  e.symbol,
  t.type,
  p.atomic_mass,
  p.melting_point_celsius,
  p.boiling_point_celsius
FROM elements e
JOIN properties p ON e.atomic_number = p.atomic_number
JOIN types t ON p.type_id = t.type_id
WHERE e.atomic_number::text = '$1' 
  OR e.symbol = '$1' 
  OR e.name = '$1'
" 2>/dev/null)

if [[ -z $RESULT ]]; then
  echo "I could not find that element in the database."
else
  IFS='|' read -r atomic_number name symbol type atomic_mass melting_point boiling_point <<< "$RESULT"
  
  # Trim whitespace
  atomic_number=$(echo "$atomic_number" | xargs)
  name=$(echo "$name" | xargs)
  symbol=$(echo "$symbol" | xargs)
  type=$(echo "$type" | xargs)
  atomic_mass=$(echo "$atomic_mass" | xargs)
  melting_point=$(echo "$melting_point" | xargs)
  boiling_point=$(echo "$boiling_point" | xargs)
  
  # Remove trailing zeros from atomic_mass
  atomic_mass=$(echo "$atomic_mass" | sed 's/\.0*$//' | sed 's/\([0-9]\)\.\([0-9]*[1-9]\)0*$/\1.\2/')
  
  echo "The element with atomic number $atomic_number is $name ($symbol). It's a $type, with a mass of $atomic_mass amu. $name has a melting point of $melting_point celsius and a boiling point of $boiling_point celsius."
fi
