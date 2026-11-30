#!/bin/bash
db_dir="databases"

function drop_database {
    
    echo "===== Choose Database you want to Drop====="
    ls "$db_dir"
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
}

drop_database
