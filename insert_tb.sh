#!/bin/bash
source getmeta_tb.sh

function insert_into_table() {
    local tb_name data_file meta_file i value
    local row=""

    echo "===== Insert Into $db_name ====="

    if [[ -z "$(ls "$db_dir/$db_name"/)" ]]; then
        gui_info "there are no tables now"
        return 0
    fi
    tb_name=$(ls -1 "$db_dir/$db_name" | gui_list "Choose the table to insert into") || return

    if [[ ! "$tb_name" =~ ^[a-zA-Z][a-zA-Z0-9_]*$ ]]; then
        gui_error "Error: Invalid table name."
        return 1
    fi

    data_file="$db_dir/$db_name/$tb_name/${tb_name}_data"
    meta_file="$db_dir/$db_name/$tb_name/.${tb_name}_metadata"

    if [[ ! -d "$db_dir/$db_name/$tb_name" ]]; then
        gui_error "Error: Table '$tb_name' doesn't exist."
        return 1
    fi
    if [[ ! -f "$meta_file" || ! -f "$data_file" ]]; then
        gui_error "Error: Table '$tb_name' is missing its data or metadata file."
        return 1
    fi

    getmeta_tb

    for ((i = 0; i < ${#col_names[@]}; i++)); do
        while true; do
            value=$(gui_input "Enter ${col_names[i]} (${col_types[i]}):") || return

            if [[ "${col_types[i]}" == "int" && "$value" =~ ^(-?)0*([0-9]+)$ ]]; then
                value="${BASH_REMATCH[1]}${BASH_REMATCH[2]}"
                [[ "$value" == "-0" ]] && value=0
            fi

            if [[ "$value" == *:* ]]; then
                gui_error "Error: Value cannot contain ':'."
            elif [[ "${col_types[i]}" == "int" && ! "$value" =~ ^-?[0-9]+$ ]]; then
                gui_error "Error: Entry needs to be an integer."
            elif [[ "${col_constraints[i]}" == "PK" && -z "$value" ]]; then
                gui_error "Error: Primary key cannot be empty."
            elif [[ "${col_constraints[i]}" == "PK" ]] && tail -n +2 "$data_file" | cut -d: -f"$((i + 1))" |
                    if [[ "${col_types[i]}" == "int" ]]; then sed -E 's/^(-?)0+([0-9])/\1\2/; s/^-0$/0/'; else cat; fi |   # old rows may hold 07
                    grep -Fxq -- "$value"; then
                gui_error "Error: Duplicate primary key '$value'."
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

    printf '%s\n' "$row" >> "$data_file"

    if [[ $? -eq 0 ]]; then
        gui_info "Row inserted successfully."
    else
        gui_error "Error: Failed to insert row."
        return 1
    fi
}
insert_into_table
