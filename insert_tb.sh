#!/bin/bash
source getmeta_tb.sh

function insert_into_table() {
    local tb_name data_file meta_file i value
    local row=""

    echo "===== Insert Into $db_name ====="

    if [[ -z "$(ls "$db_dir/$db_name"/)" ]]; then
        echo "there are no tables now"
        return 0
    fi
    ls -1 "$db_dir/$db_name"
    read -rp "Enter table name: " tb_name

    if [[ ! "$tb_name" =~ ^[a-zA-Z][a-zA-Z0-9_]*$ ]]; then
        echo "Error: Invalid table name."
        return 1
    fi

    data_file="$db_dir/$db_name/$tb_name/${tb_name}_data"
    meta_file="$db_dir/$db_name/$tb_name/.${tb_name}_metadata"

    if [[ ! -d "$db_dir/$db_name/$tb_name" ]]; then
        echo "Error: Table '$tb_name' doesn't exist."
        return 1
    fi
    if [[ ! -f "$meta_file" || ! -f "$data_file" ]]; then
        echo "Error: Table '$tb_name' is missing its data or metadata file."
        return 1
    fi

    getmeta_tb

    for ((i = 0; i < ${#col_names[@]}; i++)); do
        while true; do
            read -rp "Enter ${col_names[i]} (${col_types[i]}): " value

            if [[ "$value" == *:* ]]; then
                echo "Error: Value cannot contain ':'."
            elif [[ "${col_types[i]}" == "int" && ! "$value" =~ ^-?[0-9]+$ ]]; then
                echo "Error: Entry needs to be an integer."
            elif [[ "${col_constraints[i]}" == "PK" && -z "$value" ]]; then
                echo "Error: Primary key cannot be empty."
            elif [[ "${col_constraints[i]}" == "PK" ]] && tail -n +2 "$data_file" | cut -d: -f"$((i + 1))" | grep -Fxq "$value"; then
                echo "Error: Duplicate primary key '$value'."
            else
                break
            fi
        done

        if [[ $i -eq 0 ]]; then
            row="$value"
        else
            row+=":$value"
        fi
    done

    echo "$row" >> "$data_file"

    if [[ $? -eq 0 ]]; then
        echo "Row inserted successfully."
    else
        echo "Error: Failed to insert row."
        return 1
    fi
}
insert_into_table
