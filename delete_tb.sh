#!/bin/bash
db_dir="databases"
tb_pth="$db_dir/$db_name/$tb_name/${tb_name}"
meta_file="$db_dir/$db_name/$tb_name/.${tb_name}_metadata"
source getmeta_tb.sh

function delete_table 
{

    if [[ -n "$(ls "$db_dir/$db_name"/)" ]]
    then
         echo "=====Choose the table you want to Delete from====="
        ls -1 "$db_dir"/"$db_name"
        read -rp "Enter table name: " tb_name
        if [[ -z "$tb_name" ]]
        then
            echo "Error: No table was selected"
        elif [[ ! -d "$db_dir/$db_name/$tb_name" ]]
        then
            echo "Table $tb_name doesnt exist"
        else
            currdata=$(sed -n '2,$p' "$db_dir/$db_name/$tb_name/${tb_name}")
            if [[ -z "$currdata" ]]
            then    
                echo table is empty
            else
                delete_opt
            fi
        fi
    else
        echo "there are no tables now"
    fi
    
}
delete_table

function choose 
{
    local PS3="$1 (1-$(($# - 1))): " opt
    shift
    select opt in "$@"
    do
        [[ -n $opt ]] && { choice=$REPLY; return 0; }
        echo "Invalid Selection"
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

function delete_opt 
{
    local choice idx col type op val confirm new_data line count=0
    local -a row ops

    echo "select from the options to delete from the table"
    choose "Please select an option" "Delete the whole table" "Delete with filter" "Cancel Deletion" || return
    case $choice in
        1)
            read -rp "Are you sure? (y/n): " confirm
            if [[ $confirm =~ ^[yY]$ ]]
            then
                sed -i '2,$d' "$tb_pth" && echo "All records deleted";
            else
                echo "Deletion Canceled"
            fi
            return ;;
        3) return ;;
    esac

    getmeta_tb
    choose "Select which column to filter with" "${col_names[@]}" || return
    idx=$((choice - 1))
    col=${col_names[idx]}
    type=${col_types[idx]}

    if [[ $type == int* ]]
    then
        ops=("=" "!=" ">" ">=" "<" "<=")
    else 
        ops=("=" "!=" "LIKE")
    fi
    choose "Choose the operator" "${ops[@]}" || return
    op=${ops[choice - 1]}

    while true
    do
        read -rp "Enter Value : " val || return
        [[ $type != int* || $val =~ ^-?[0-9]+$ ]] && break
        echo "Invalid int value"
    done

    read -rp "Delete records matching ($col $op $val)? (y/n): " confirm
    [[ $confirm =~ ^[yY]$ ]] || { echo "Deletion canceled"; return; }

    new_data=$(head -n 1 "$tb_pth")$'\n'
    while IFS= read -r line || [[ -n $line ]]
    do
        line=${line%$'\r'}
        IFS=: read -ra row <<< "$line:"     
        if row_matches "${row[idx]}"
        then
            ((++count))
        else
            new_data+="$line"$'\n'
        fi
    done < <(tail -n +2 "$tb_pth")

    if printf '%s' "$new_data" > "$tb_pth"
    then
        echo "Deletion completed successfully"
        echo "Deleted records: $count"
    else
        echo "Deletion failed"
    fi
}
