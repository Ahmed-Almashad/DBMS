#!/bin/bash
db_dir="databases"
tb_pth="$db_dir/$db_name/$tb_name/$tb_name"
meta_file="$db_dir/$db_name/$tb_name/.${tb_name}_metadata"
source getmeta_tb.sh

function delete_opt {

    local i j valid_operator valid_value
    local PS3
    local -a row
    local selected_col
    local selected_type
    local operator
    local value
    local column_index
    local current_value match confirm
    local line tmp_file deleted_count
    local opt
    local -a options=(
    "Delete the whole table"
    "Delete with filter"
    "Cancel Deletion"
    )   

    echo select from the options to delete from the table
    PS3="Please select an option (1-${#options[@]}): "
    select opt in "${options[@]}"
    do
    case "$REPLY" in
        1)
             read -rp "Are you sure? (y/n): " confirm

                if [[ "$confirm" =~ ^[yY]$ ]]
                then
                    sed -i '2,$d' "$tb_pth"
                    echo "All records deleted"
                else
                    echo Deletion Canceled
                fi
                break
                ;;
        2)
            getmeta_tb
            PS3="Select which column to filter with (1-${#col_names[@]}): "   
            select col in "${col_names[@]}"
            do
                if [[ -n "$col" ]]
                then
                    i=$((REPLY - 1))
                    selected_col="$col"
                    selected_type="${col_types[$i]}"
                    valid_operator=0
                    while [[  $valid_operator == 0 ]]
                    do
                        read -rp "Enter Operator: " operator    
                        if [[ "$selected_type" == int* ]]
                        then   
                            case "$operator" in
                            "="|"!="|">"|">="|"<"|"<=")
                            valid_operator=1
                            valid_value=0
                            while [[  $valid_value == 0 ]]
                            do
                                read -rp "Enter Value : " value
                                if [[ ! "$value" =~ ^-?[0-9]+$ ]]
                                then
                                    echo Invalid int value
                                else
                                    valid_value=1
                                fi
                            done
                            ;;
                            *)
                            echo Invalid Operator for int type
                            ;;
                            esac
                        elif [[ "$selected_type" == str* ]]
                        then   
                            case "$operator" in
                            "="|"!="|[lL][iI][kK][eE])
                            valid_operator=1
                            read -rp "Enter Value : " value
                            ;;
                            *)
                            echo Invalid Operator for str type
                            ;;
                            esac
                        fi
                    done
                    break
                else
                    echo Invalid Selection
                fi
            done

            for ((j=0; j<${#col_names[@]}; j++))
            do
                if [[ "$selected_col" == "${col_names[$j]}" ]]
                then
                    column_index=$j
                    break
                fi
            done
            
            read -rp "Delete records matching ($selected_col $operator $value)? (y/n): " confirm

            if [[ "$confirm" =~ ^[yY]$ ]]
            then
                tmp_file=$(mktemp "${tb_pth}.tmp.XXXXXX") || {
                    echo "Could not create temporary file"
                    break
                }

                # Preserve the table header
                head -n 1 "$tb_pth" > "$tmp_file" || {
                    rm -f "$tmp_file"
                    echo "Failed to copy header"
                    break
                }

                deleted_count=0

                while IFS= read -r line || [[ -n "$line" ]]
                do
                    line=${line%$'\r'}

                    IFS=: read -r -a row <<< "$line"

                    current_value="${row[$column_index]}"
                    match=0

                case "$selected_type" in
                    int*)
                        case "$operator" in
                            "=")  
                                (( current_value == value )) && match=1 
                                ;;
                            "!=") 
                                (( current_value != value )) && match=1 
                                ;;
                            ">")  
                                (( current_value > value )) && match=1 
                                ;;
                            ">=") 
                                (( current_value >= value )) && match=1 
                                ;;
                            "<")  
                                (( current_value < value )) && match=1 
                                ;;
                            "<=") 
                                (( current_value <= value )) && match=1 
                                ;;
                        esac
                        ;;

                    str*)
                        case "${operator^^}" in
                            "=")  
                                [[ "$current_value" == "$value" ]] && match=1 
                                ;;
                            "!=") 
                                [[ "$current_value" != "$value" ]] && match=1 
                                ;;
                            "LIKE")
                                pattern=${value//%/*}
                                pattern=${pattern//_/\\?}
                                [[ "$current_value" == $pattern ]] && match=1
                                ;;
                        esac
                        ;;
                esac

                    if (( match == 1 ))
                    then
                        deleted_count=$((deleted_count + 1))
                    else
                        printf '%s\n' "$line" >> "$tmp_file"
                    fi

                done < <(tail -n +2 "$tb_pth")

                if chmod --reference="$tb_pth" "$tmp_file" && mv -- "$tmp_file" "$tb_pth"
                then
                    echo "Deletion completed successfully"
                    echo "Deleted records: $deleted_count"
                else
                    rm -f "$tmp_file"
                    echo "Deletion failed"
                fi
            else
                echo "Deletion canceled"
            fi

            break       
            ;;
        3)
            break
            ;;
        *)
            echo "Invalid option ($REPLY). Please enter a number between 1 and ${#options[@]}."
            ;;
    esac

done 

}
delete_opt
