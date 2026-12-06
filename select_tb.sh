#!/bin/bash
db_dir="databases"
source getmeta_tb.sh

function index_of {
    local word=$1 item i=1
    for item in "${@:2}"; do       
        [[ $item == "$word" ]] && { echo "$i"; return 0; }
        ((i++))
    done
    return 1
}

function select_from_table {
    local PS3 tb_name tb_dir data_file meta_file name result
    local col=0 type="" op="" value=""

    echo "===== Select From $db_name ====="
    if [[ -z "$(ls "$db_dir/$db_name"/)" ]]; then
        gui_info "there are no tables now"
        return 0
    fi
    tb_name=$(ls -1 "$db_dir/$db_name" | gui_list "Choose the table to select from") || return

    tb_dir="$db_dir/$db_name/$tb_name"
    data_file="$tb_dir/${tb_name}_data"
    meta_file="$tb_dir/.${tb_name}_metadata"

    if [[ ! "$tb_name" =~ ^[a-zA-Z][a-zA-Z0-9_]*$ ]]; then
        gui_error "Error: Invalid table name."
        return 1
    fi
    if [[ ! -d "$tb_dir" ]]; then
        gui_error "Error: Table '$tb_name' doesn't exist."
        return 1
    fi
    if [[ -z "$(sed -n '2,$p' "$data_file")" ]]; then
        gui_info "table is empty"
        return 0
    fi

    while true; do
        REPLY=$(gui_menu "Select from $tb_name" "Select all records" "Select with condition" "Back") || return
        case $REPLY in
            1) break ;;
            2) break ;;
            3) return ;;
            *) echo "Invalid option ($REPLY). Please enter a number between 1 and 3." ;;
        esac
    done

    if [[ $REPLY == 2 ]]; then
        getmeta_tb
        echo "Columns: ${col_names[*]}"
        while true; do
            name=$(printf '%s\n' "${col_names[@]}" | gui_list "Choose the column") || return 1
            col=$(index_of "$name" "${col_names[@]}") && break
            gui_error "Error: Column '$name' doesn't exist."
        done
        type=${col_types[col - 1]}

        local ops=("=" "!=")
        [[ $type == int ]] && ops+=(">" "<" ">=" "<=")
        while true; do
            op=$(printf '%s\n' "${ops[@]}" | gui_list "Choose the operator") || return 1
            [[ -n $op ]] && break
            gui_error "Invalid option. Please choose an operator."
        done

        while true; do
            value=$(gui_input "Enter value:") || return 1
            [[ $type != int || $value =~ ^-?[0-9]+$ ]] && break
            gui_error "Value must be an integer"
        done
    fi
    result=$(SELECT_VALUE=$value awk -v col="$col" -v type="$type" -v op="$op" '
        BEGIN {
            value = ENVIRON["SELECT_VALUE"]
            FS  = ":"
            OFS = "\t"
            count = 0
        }
        function matches(a, b) {
            if (type == "int") { a = int(a); b = int(b) }
            else               { a = a ""; b = b "" }
            return (op == "="  && a == b) || (op == "!=" && a != b) ||
                   (op == ">"  && a >  b) || (op == "<"  && a <  b) ||
                   (op == ">=" && a >= b) || (op == "<=" && a <= b)
        }
        {
            keep = (col == 0 || matches($col, value))   
            $1 = $1
            for (i = 1; i <= NF; i++) if ($i == "") $i = "null"
        }
        NR == 1                        { print; next }
        keep                           { print; count++ }
        END { print "Selected records: " count + 0 }
    ' "$data_file")
    gui_table "${result##*$'\n'}" <<< "${result%$'\n'*}"
}
select_from_table
