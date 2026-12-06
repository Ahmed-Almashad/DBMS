#!/bin/bash
db_dir="databases"

function delete_table {

    if [[ -n "$(ls "$db_dir/$db_name"/)" ]]
    then
         echo "=====Choose the table you want to Delete from====="
        tb_name=$(ls -1 "$db_dir"/"$db_name" | gui_list "Choose the table you want to Delete from") || return
        if [[ -z "$tb_name" ]]
        then
            gui_error "Error: No table was selected"
        elif [[ ! -d "$db_dir/$db_name/$tb_name" ]]
        then
            gui_error "Table $tb_name doesnt exist"
        else
            currdata=$(sed -n '2,$p' "$db_dir/$db_name/$tb_name/${tb_name}_data")
            if [[ -z "$currdata" ]]
            then
                gui_info "table is empty"
            else
                source delete_tb_op.sh
            fi
        fi
    else
        gui_info "there are no tables now"
    fi
    
}
delete_table