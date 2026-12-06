#!/bin/bash
db_dir="databases"
source gui_lib.sh

function create_database {

    echo "===== Create Database ====="
    db_name=$(gui_input "Enter database name:") || return

    if [[ -z "$db_name" ]]; then
        gui_error "Error: Database name cannot be empty."
        return 1
    fi

    if [[ ! "$db_name" =~ ^[a-zA-Z][a-zA-Z0-9_]*$ ]]; then
        gui_error "Error: Invalid database name.
Name must start with a letter and contain only letters, numbers, and underscores."
        return 1
    fi

    if [[ -d "$db_dir/$db_name" ]]; then
        gui_error "Error: Database '$db_name' already exists."
        return 1
    fi

    mkdir -p "$db_dir/$db_name"

    if [[ $? -eq 0 ]]; then
        gui_info "Database '$db_name' created successfully."
    else
        gui_error "Error: Failed to create database."
        return 1
    fi
}

create_database
