#!/bin/bash
db_dir="databases"
source gui_lib.sh

function drop_database {

    if [[ -n "$(ls "$db_dir"/)" ]]
    then
        echo "===== Choose Database you want to Drop====="
        db_name=$(ls "$db_dir" | gui_list "Choose Database you want to Drop") || return

        if [[ -z "$db_name" ]]
        then
            gui_error "Error: No Database was selected"
        elif [[ ! -d "$db_dir/$db_name" ]]
        then
            gui_error "Database $db_name doesnt exist"
        else
            rm -r "$db_dir/$db_name"
            gui_info "$db_name was successfully dropped"
        fi
    else
        gui_info "there are no database now"
    fi
}

drop_database
