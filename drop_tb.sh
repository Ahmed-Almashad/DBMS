#!/bin/bash
db_dir="databases"

function drop_table {
    
    echo "=====Choose the table you want to Drop====="
    ls "$db_dir"/"$db_name"
    read -rp "Enter table name: " tb_name

    if [[ -z "$tb_name" ]]
    then
        echo "Error: No table was selected"
    elif [[ ! -f "$db_dir/$db_name"/"$tb_name" ]]
    then
        echo "Table $tb_name doesnt exist"
    else
        rm  "$db_dir/$db_name"/"$tb_name"
        echo "$tb_name was successfully dropped"
    fi
}

drop_table
