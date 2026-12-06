#!/bin/bash
db_dir="databases"
source gui_lib.sh

function list_databases {
    echo "===== Available Databases ====="

    if [[ -d "$db_dir" ]] && [[ -n "$(ls -A "$db_dir")" ]]; then
        ls -1 "$db_dir" | gui_list "Available Databases" >/dev/null
    else
        gui_info "No databases found."
    fi
}
list_databases