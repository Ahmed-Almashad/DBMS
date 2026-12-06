#!/bin/bash
db_dir="databases"

function delete_table {

    if [[ -n "$(ls "$db_dir/$db_name"/)" ]]
    then
         echo "=====Choose the table you want to Delete from====="
        ls -1 "$db_dir"/"$db_name"
        read -rp "Enter table name: " tb_name
        if [[ -z "$tb_name" ]]
        then
            echo "Error: No table was selected"
        elif [[ ! -d "$db_dir/$db_name/$tb_name" ]]
        then
            echo "Table $tb_name doesnt exist"
        else
            currdata=$(sed -n '2,$p' "$db_dir/$db_name/$tb_name/${tb_name}_data")
            if [[ -z "$currdata" ]]
            then    
                echo table is empty
            else
                source delete_tb_op.sh
            fi
        fi
    else
        echo "there are no tables now"
    fi
    
}
delete_table