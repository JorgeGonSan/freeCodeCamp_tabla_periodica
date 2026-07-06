

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

if [[ -z $1 ]]
then
  echo Please provide an element as an argument.
  exit
fi  

#comprobamos si el argumento es un numero (id):
if [[ $1 =~ ^[0-9]+$ ]]  
then
  #si es el id recuperamos symbolo y nombre
  RESULTADO=$($PSQL "SELECT atomic_number, symbol, name FROM elements WHERE atomic_number=$1")   
#Si no es numero miramos si es symbolo o name  
else
  #si no es el id comprobamos si es el simbolo
  RESULTADO=$($PSQL "SELECT atomic_number,symbol,name FROM elements WHERE symbol ILIKE '$1' OR name ILIKE '$1'")
fi
#Comprobamos si hay valor
if [[ -z $RESULTADO ]]  
then
  # si esta vacio no existe  
  echo "I could not find that element in the database."
else
  #Si hay datos desempaqueetamos la variable resultado en id,symbol y name
  IFS='|' read ATOMIC_NUMBER SYMBOL NAME <<< $RESULTADO
    

  #Obtenemos las propiedades del elemento para poder imprimir el msg
  GET_PROPERTIES=$($PSQL "SELECT t.type,p.atomic_mass,p.melting_point_celsius,p.boiling_point_celsius FROM elements JOIN properties AS p USING(atomic_number) JOIN types AS t USING(type_id) WHERE $ATOMIC_NUMBER=atomic_number")
  IFS='|' read TYPE AM MPC BPC <<< $GET_PROPERTIES
  echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $AM amu. $NAME has a melting point of $MPC celsius and a boiling point of $BPC celsius."
fi