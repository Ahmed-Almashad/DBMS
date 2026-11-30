#!/bin/bash
db_dir="databases"

function connect_database {

    echo "===== Choose Database you want to connect to====="
    read -rp "Enter database name: " db_name

    if [[ -z "$db_name" ]]
    then
        echo "Error: No Database was selected"
    elif [[ ! -d "$db_dir/$db_name" ]]
    then
        echo "Database $db_name doesnt exist"
    else
        source open_db2.sh      
    fi
}

connect_database
