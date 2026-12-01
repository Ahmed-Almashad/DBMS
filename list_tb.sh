#!/bin/bash
db_dir="databases"

function list_tables {
    echo "===== Available tables ====="

    if [[ -n "$(ls "$db_dir/$db_name"/)" ]]
    then
        ls -1 "$db_dir/$db_name"
    else
        echo "there are no tabless now"
    fi
}
list_tables