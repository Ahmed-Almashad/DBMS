#!/bin/bash
db_dir="databases"
connect_db="connect_db.sh"

function create_table() {
    local tb_name no_col col_name col_type check_pk line meta=""
    local -a exist_col=()
    local pk=0 
    local data_file meta_file

    echo "===== Create Table ====="
    tb_name=$(gui_input "Please enter the table name:") || return
    if [[ -z "$tb_name" ]]; then
        gui_error "Error: Table name cannot be empty."
        return 1
    fi
    if [[ ! "$tb_name" =~ ^[a-zA-Z][a-zA-Z0-9_]*$ ]]; then
        gui_error "Error: Invalid table name.
Name must start with a letter and contain only letters, numbers, and underscores."
        return 1
    fi
    if [[ -d "$db_dir/$db_name/$tb_name" ]]; then
        gui_error "Error: Table '$tb_name' already exists."
        return 1
    fi

    no_col=$(gui_input "Enter number of columns:") || return
    if [[ ! "$no_col" =~ ^[1-9][0-9]*$ ]]; then
        gui_error "Error: Invalid number of columns."
        return 1
    fi

    for ((i = 1; i <= no_col; i++)); do
        line=""
        while true; do
            col_name=$(gui_input "Enter column $i name:") || return
            if [[ ! "$col_name" =~ ^[a-zA-Z][a-zA-Z0-9_]*$ ]]; then
                gui_error "Error: Invalid column name."
            elif [[ " ${exist_col[*]} " == *" $col_name "* ]]; then
                gui_error "Error: Duplicate column name."
            else
                break
            fi
        done
        exist_col+=("$col_name")
        line="$col_name"

        while true; do
            col_type=$(gui_input "Enter column $i data type (int/str):") || return
            [[ "$col_type" =~ ^(int|str)$ ]] && break
            gui_error "Error: Type must be int or str."
        done
        line+=":$col_type"

        if [[ $pk -eq 0 ]]; then
            while true; do
                gui_question "Is column '$col_name' the primary key (PK)?" && check_pk=y || check_pk=n
                case "$check_pk" in
                    [yY]|[yY][eE][sS])
                        line+=":PK"
                        pk=1
                        break
                        ;;
                    [nN]|[nN][oO])
                        break
                        ;;
                    *)
                        echo "Error: Please answer y or n."
                        ;;
                esac
            done
        fi

        meta+="$line"$'\n'
    done

    mkdir -p "$db_dir/$db_name/$tb_name"
    data_file="$db_dir/$db_name/$tb_name/${tb_name}_data"
    meta_file="$db_dir/$db_name/$tb_name/.${tb_name}_metadata"

    echo -n "$meta" > "$meta_file"

    if [[ $? -ne 0 ]]; then
        gui_error "Error: Failed to create table metadata."
        return 1
    fi

    local header
    header=$(IFS=:; echo "${exist_col[*]}")
    echo "$header" > "$data_file"

    if [[ $? -eq 0 ]]; then
        gui_info "Table '$tb_name' created successfully."
    else
        gui_error "Error: Failed to create table data file."
        rm -f "$meta_file"
        return 1
    fi
}
create_table