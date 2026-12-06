#!/bin/bash
db_dir="databases"
source gui_lib.sh

function connect_database {

    if [[ -z $(ls -1 $db_dir) ]]
    then
        gui_info "There are no database to connect to"
    else
        echo "===== Choose Database you want to connect to====="
        db_name=$(ls -1 "$db_dir" | gui_list "Choose Database you want to connect to") || return

        if [[ -z "$db_name" ]]
        then
            gui_error "Error: No Database was selected"
        elif [[ ! -d "$db_dir/$db_name" ]]
        then
            gui_error "Database $db_name doesnt exist"
        else
            source open_db.sh  
        fi    
    fi
}

connect_database
