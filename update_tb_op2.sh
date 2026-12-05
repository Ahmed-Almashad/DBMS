#!/bin/bash
db_dir="databases"
source getmeta_tb.sh
tb_pth="$db_dir/$db_name/$tb_name/${tb_name}"
meta_file="$db_dir/$db_name/$tb_name/.${tb_name}_metadata"

function choose {
    local PS3="$1 (1-$(($# - 1))): " opt
    shift
    select opt in "$@"
    do
        [[ -n $opt ]] && { choice=$REPLY; return 0; }
        echo "Invalid Selection"
    done
    return 1
}

function read_value 
{
    while read -rp "$1" value; do
        if [[ $2 == int* && ! $value =~ ^-?[0-9]+$ ]]
        then
            echo "Invalid integer value"
        elif [[ $value == *:* ]]
        then
            echo "':' is not allowed (it is the field separator)"
        else
            return 0
        fi
    done
    return 1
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
            "LIKE") local p=${val//%/*}; p=${p//_/?}; [[ $v == $p ]] ;;
        esac
    fi
}

function update_table 
{
    local choice idx col new_value value confirm pk=0 filter_idx="" type op val new_data line count=0
    local -a row ops

    if [[ -z "$(ls "$db_dir/$db_name"/)" ]]
    then
        echo "there are no tables now"
        return
    fi

    echo "===== Choose the table you want to Update ====="
    ls -1 "$db_dir/$db_name"
    read -rp "Enter table name: " tb_name || return
    if [[ -z $tb_name || ! -d "$db_dir/$db_name/$tb_name" ]]
    then
        echo "Error: Table '$tb_name' doesn't exist"
        return 1
    fi

    if [[ ! -f $tb_pth || ! -f $meta_file ]]
    then
        echo "Error: Table '$tb_name' is missing its data or metadata file"
        return 1
    fi
    if [[ -z "$(sed -n '2,$p' "$tb_pth")" ]]
    then
        echo "table is empty"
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
        read_value "Enter new value for $col: " "${col_types[idx]}" || return
        new_value=$value
        [[ -z $new_value && $pk == 1 ]] || break
        echo "Primary Key cannot be empty"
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
            read_value "Enter value for ${col_names[filter_idx]}: " "$type" || return
            val=$value
            ;;
        3)
            echo "Update cancelled"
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
            line=$(IFS=:; echo "${row[*]}")
        elif (( pk )) && [[ ${row[idx]} == "$new_value" ]]
        then
            echo "Error: New value already exists in Primary Key"
            return 1
        fi
        new_data+="$line"$'\n'
    done < <(tail -n +2 "$tb_pth")

    if (( count == 0 ))
    then
        echo "No records matched"
        return
    fi
    if (( pk && count > 1 ))
    then
        echo "Error: Cannot assign the same PK value to multiple records"
        return 1
    fi
    read -rp "Update $count record(s)? (y/n): " confirm
    [[ $confirm =~ ^[Yy]$ ]] || { echo "Update cancelled"; return; }
    printf '%s' "$new_data" > "$tb_pth" && echo "Update completed successfully ($count record(s))"
}

update_table
