#!/bin/bash
db_dir="databases"
function connect_database {

    if [[ -z $(ls -1 $db_dir) ]]
    then
        echo "There are no current database to connect to"
    else
        echo "===== Choose Database you want to connect to====="
        source list_db.sh
        read -rp "Enter database name: " db_name

        if [[ -z "$db_name" ]]
        then
            echo "Error: No Database was selected"
        elif [[ ! -d "$db_dir/$db_name" ]]
        then
            echo "Database $db_name doesnt exist"
        else
            source open_db.sh  
        fi
    fi
}

connect_database
