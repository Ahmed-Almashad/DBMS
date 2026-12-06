#!/bin/bash
db_dir="databases"

function list_tables {
    echo "===== Available tables ====="

    if [[ -n "$(ls "$db_dir/$db_name"/)" ]]
    then
        ls -1 "$db_dir/$db_name" | gui_list "Available tables in $db_name" >/dev/null
    else
        gui_info "there are no tabless now"
    fi
}
list_tables