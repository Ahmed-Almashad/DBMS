#!/bin/bash
db_dir="databases"
connect_db="connect_db.sh"

function create_table() {
    local table_name no_col col_name col_type check_pk line meta=""
    local -a exist_col=()
    local pk=0 i
    local data_file meta_file

    echo "===== Create Table ====="
    read -rp "Please enter the table name: " table_name

    if [[ -z "$table_name" ]]; then
        echo "Error: Table name cannot be empty."
        return 1
    fi

    if [[ ! "$table_name" =~ ^[a-zA-Z][a-zA-Z0-9_]*$ ]]; then
        echo "Error: Invalid table name."
        echo "Name must start with a letter and contain only letters, numbers, and underscores."
        return 1
    fi

    data_file="$db_dir/$db_name/$table_name"
    meta_file="$db_dir/$db_name/.${table_name}_metadata"

    if [[ -e "$data_file" || -e "$meta_file" ]]; then
        echo "Error: Table '$table_name' already exists."
        return 1
    fi

    read -rp "Enter number of columns: " no_col
    if [[ ! "$no_col" =~ ^[1-9][0-9]*$ ]]; then
        echo "Error: Invalid number of columns."
        return 1
    fi


    for ((i = 1; i <= no_col; i++)); do
        line=""
        while true; do
            read -rp "Enter column $i name: " col_name
            if [[ ! "$col_name" =~ ^[a-zA-Z][a-zA-Z0-9_]*$ ]]; then
                echo "Error: Invalid column name."
            elif [[ " ${exist_col[*]} " == *" $col_name "* ]]; then
                echo "Error: Duplicate column name."
            else
                break
            fi
        done
        exist_col+=("$col_name")
        line="$col_name"

        while true; do
            read -rp "Enter column $i data type (int/str): " col_type
            [[ "$col_type" =~ ^(int|str)$ ]] && break
            echo "Error: Type must be int or str."
        done
        line+=":$col_type"

        if [[ $pk -eq 0 ]]; then
            while true; do
                read -rp "is this column PK (y/n): " check_pk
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

    echo -n "$meta" > "$meta_file"

    if [[ $? -ne 0 ]]; then
        echo "Error: Failed to create table metadata."
        return 1
    fi

    echo -n "$meta" > "$meta_file"

    if [[ $? -ne 0 ]]; then
        echo "Error: Failed to create table metadata."
        return 1
    fi

    local header
    header=$(IFS=:; echo "${exist_col[*]}")
    echo "$header" > "$data_file"

    if [[ $? -eq 0 ]]; then
        echo "Table '$table_name' created successfully."
    else
        echo "Error: Failed to create table data file."
        rm -f "$meta_file"
        return 1
    fi
}

create_table