#!/bin/bash
db_dir="databases"
source getmeta_tb.sh

function choose {
    choice=$(gui_menu "$@")
}

function read_value
{
    while value=$(gui_input "$1"); do
        if [[ $2 == int* && ! $value =~ ^-?[0-9]+$ ]]
        then
            gui_error "Invalid integer value"
        elif [[ $value == *:* ]]
        then
            gui_error "':' is not allowed (it is the field separator)"
        else
            # store integers in plain form (007 -> 7, -0 -> 0) so equal numbers compare equal
            if [[ $2 == int* && $value =~ ^(-?)0*([0-9]+)$ ]]; then
                value=${BASH_REMATCH[1]}${BASH_REMATCH[2]}
                [[ $value == -0 ]] && value=0
            fi
            return 0
        fi
    done
    return 1
}

# plain form of an int (007 -> 7, -0 -> 0) so old rows compare correctly; other values unchanged
function plain_value
{
    local v=$1
    if [[ $2 == int* && $v =~ ^(-?)0*([0-9]+)$ ]]; then
        v=${BASH_REMATCH[1]}${BASH_REMATCH[2]}
        [[ $v == -0 ]] && v=0
    fi
    printf '%s' "$v"
}

function row_matches
{
    local v=$1
    if [[ $type == int* ]]
    then
        [[ $v =~ ^-?[0-9]+$ ]] || return 1
        case $op in
            "=")  [ "$v" -eq "$val" ] ;;
            "!=") [ "$v" -ne "$val" ] ;;
            ">")  [ "$v" -gt "$val" ] ;;
            ">=") [ "$v" -ge "$val" ] ;;
            "<")  [ "$v" -lt "$val" ] ;;
            "<=") [ "$v" -le "$val" ] ;;
        esac
    else
        case $op in
            "=")    [[ $v == "$val" ]] ;;
            "!=")   [[ $v != "$val" ]] ;;
            "LIKE")
                # only % and _ are wildcards; every other character is matched literally
                local p="" c i
                for ((i = 0; i < ${#val}; i++)); do
                    c=${val:i:1}
                    case $c in
                        %) p+='*' ;;
                        _) p+='?' ;;
                        *) p+="\\$c" ;;
                    esac
                done
                [[ $v == $p ]] ;;
        esac
    fi
}

function update_table
{
    local choice idx col new_value value pk=0 filter_idx="" type op val new_data line count=0
    local -a row ops

    if [[ -z "$(ls "$db_dir/$db_name"/)" ]]
    then
        gui_info "there are no tables now"
        return
    fi

    echo "===== Choose the table you want to Update ====="
    tb_name=$(ls -1 "$db_dir/$db_name" | gui_list "Choose the table you want to Update") || return
    if [[ -z $tb_name || ! -d "$db_dir/$db_name/$tb_name" ]]
    then
        gui_error "Error: Table '$tb_name' doesn't exist"
        return 1
    fi
    tb_pth="$db_dir/$db_name/$tb_name/${tb_name}_data"
    meta_file="$db_dir/$db_name/$tb_name/.${tb_name}_metadata"

    if [[ ! -f $tb_pth || ! -f $meta_file ]]
    then
        gui_error "Error: Table '$tb_name' is missing its data or metadata file"
        return 1
    fi
    if [[ -z "$(sed -n '2,$p' "$tb_pth")" ]]
    then
        gui_info "table is empty"
        return
    fi

    getmeta_tb
    choose "Select column to update" "${col_names[@]}" || return
    idx=$((choice - 1))
    col=${col_names[idx]}
    [[ ${col_constraints[idx]^^} == PK* ]] && pk=1
    echo "Selected column: $col (${col_types[idx]})"

    while true
    do
        read_value "Enter new value for $col:" "${col_types[idx]}" || return
        new_value=$value
        [[ -z $new_value && $pk == 1 ]] || break
        gui_error "Primary Key cannot be empty"
    done

    choose "Select update option" \
        "Update all records" "Update records with filter" "Cancel Update" || return
    case $choice in
        2)
            choose "Select column to filter with" "${col_names[@]}" || return
            filter_idx=$((choice - 1))
            type=${col_types[filter_idx]}
            if [[ $type == int* ]]
            then
                ops=("=" "!=" ">" ">=" "<" "<=")
            else
                ops=("=" "!=" "LIKE")
            fi
            choose "Choose the operator" "${ops[@]}" || return
            op=${ops[choice - 1]}
            read_value "Enter value for ${col_names[filter_idx]}:" "$type" || return
            val=$value
            ;;
        3)
            gui_info "Update cancelled"
            return
            ;;
    esac

    new_data=$(head -n 1 "$tb_pth")$'\n'
    while IFS= read -r line || [[ -n $line ]]
    do
        line=${line%$'\r'}
        IFS=: read -ra row <<< "$line:"
        if [[ -z $filter_idx ]] || row_matches "${row[filter_idx]}"
        then
            ((++count))
            row[idx]=$new_value
            line=$(IFS=:; printf '%s' "${row[*]}")
        elif (( pk )) && [[ $(plain_value "${row[idx]}" "${col_types[idx]}") == "$new_value" ]]
        then
            gui_error "Error: New value already exists in Primary Key"
            return 1
        fi
        new_data+="$line"$'\n'
    done < <(tail -n +2 "$tb_pth")

    if (( count == 0 ))
    then
        gui_info "No records matched"
        return
    fi
    if (( pk && count > 1 ))
    then
        gui_error "Error: Cannot assign the same PK value to multiple records"
        return 1
    fi
    gui_question "Update $count record(s)?" || { gui_info "Update cancelled"; return; }
    printf '%s' "$new_data" > "$tb_pth" && gui_info "Update completed successfully ($count record(s))"
}

update_table
