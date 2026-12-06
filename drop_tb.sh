#!/bin/bash
db_dir="databases"

function drop_table {

    if [[ -n "$(ls "$db_dir/$db_name"/)" ]]
    then
         echo "=====Choose the table you want to Drop====="
        tb_name=$(ls -1 "$db_dir"/"$db_name" | gui_list "Choose the table you want to Drop") || return
        if [[ -z "$tb_name" ]]
        then
            gui_error "Error: No table was selected"
        elif [[ ! -d "$db_dir/$db_name"/"$tb_name" ]]
        then
            gui_error "Table $tb_name doesnt exist"
        else
            rm  -r "$db_dir/$db_name"/"$tb_name"
            gui_info "$tb_name was successfully dropped"
        fi
    else
        gui_info "there are no tabless now"
    fi
    
}
drop_table
