#!/bin/bash
db_dir="databases"
tb_pth="$db_dir/$db_name/$tb_name/${tb_name}_data"
meta_file="$db_dir/$db_name/$tb_name/.${tb_name}_metadata"
source getmeta_tb.sh

function row_matches {
    local v=$1
    if [[ $type == int* ]]; then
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

function delete_opt {
    local choice idx col type op val new_data line count=0
    local -a row ops

    choice=$(gui_menu "Select from the options to delete from $tb_name" \
        "Delete the whole table" "Delete with filter" "Cancel Deletion") || return
    case $choice in
        1)
            if gui_question "Are you sure you want to delete all records from $tb_name?"; then
                sed -i '2,$d' "$tb_pth" && gui_info "All records deleted"
            else
                gui_info "Deletion canceled"
            fi
            return ;;
        3) return ;;
    esac

    getmeta_tb
    choice=$(gui_menu "Select which column to filter with" "${col_names[@]}") || return
    idx=$((choice - 1))
    col=${col_names[idx]}
    type=${col_types[idx]}

    if [[ $type == int* ]]; then ops=("=" "!=" ">" ">=" "<" "<="); else ops=("=" "!=" "LIKE"); fi
    choice=$(gui_menu "Choose the operator for $col ($type)" "${ops[@]}") || return
    op=${ops[choice - 1]}

    while true; do
        val=$(gui_input "Enter value for $col:") || return
        [[ $type != int* || $val =~ ^-?[0-9]+$ ]] && break
        gui_error "Invalid int value"
    done

    gui_question "Delete records matching ($col $op $val)?" || { gui_info "Deletion canceled"; return; }

    new_data=$(head -n 1 "$tb_pth")$'\n'
    while IFS= read -r line || [[ -n $line ]]; do
        line=${line%$'\r'}
        IFS=: read -ra row <<< "$line:"
        if row_matches "${row[idx]}"; then
            ((++count))
        else
            new_data+="$line"$'\n'
        fi
    done < <(tail -n +2 "$tb_pth")

    if printf '%s' "$new_data" > "$tb_pth"; then
        gui_info "Deletion completed successfully
Deleted records: $count"
    else
        gui_error "Deletion failed"
    fi
}
delete_opt
