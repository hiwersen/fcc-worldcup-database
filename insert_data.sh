#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

$PSQL "TRUNCATE TABLE teams, games RESTART IDENTITY CASCADE;" > /dev/null

declare -A TEAMS
IS_HEADER=true

while IFS=',' read -r YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do

  # Skip the header
  if $IS_HEADER
  then
    IS_HEADER=false
    continue
  fi

  if [[ ! " ${!TEAMS[@]} " =~ " $WINNER " ]]
  then
    WINNER_ID=$($PSQL "WITH inserted AS (INSERT INTO teams(name) VALUES('$WINNER') RETURNING team_id) SELECT team_id FROM inserted;")
    TEAMS["$WINNER"]=$WINNER_ID
  fi

  if [[ ! " ${!TEAMS[@]} " =~ " $OPPONENT " ]]
  then
    OPPONENT_ID=$($PSQL "WITH inserted AS (INSERT INTO teams(name) VALUES('$OPPONENT') RETURNING team_id) SELECT team_id FROM inserted;")
    TEAMS["$OPPONENT"]=$OPPONENT_ID
  fi

  $PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($YEAR, '$ROUND', ${TEAMS["$WINNER"]}, ${TEAMS["$OPPONENT"]}, $WINNER_GOALS, $OPPONENT_GOALS);" > /dev/null

done < games.csv
