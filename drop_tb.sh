#!/bin/bash
db_dir="databases"

function drop_table {

    if [[ -n "$(ls "$db_dir/$db_name"/)" ]]
    then
         echo "=====Choose the table you want to Drop====="
        ls -1 "$db_dir"/"$db_name"
        read -rp "Enter table name: " tb_name
        if [[ -z "$tb_name" ]]
        then
            echo "Error: No table was selected"
        elif [[ ! -d "$db_dir/$db_name"/"$tb_name" ]]
        then
            echo "Table $tb_name doesnt exist"
        else
            rm  -r "$db_dir/$db_name"/"$tb_name"
            echo "$tb_name was successfully dropped"
        fi
    else
        echo "there are no tabless now"
    fi
    
}
drop_table
