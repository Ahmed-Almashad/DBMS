#!/bin/bash
db_dir="databases"

function drop_database {
    
    if [[ -n "$(ls "$db_dir"/)" ]]
    then
        echo "===== Choose Database you want to Drop====="
        source list_db.sh
        read -rp "Enter database name: " db_name

        if [[ -z "$db_name" ]]
        then
            echo "Error: No Database was selected"
        elif [[ ! -d "$db_dir/$db_name" ]]
        then
            echo "Database $db_name doesnt exist"
        else
            rm -r "$db_dir/$db_name"
            echo "$db_name was successfully dropped"
        fi
    else
        echo "there are no databases now"
    fi
}

drop_database
