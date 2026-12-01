#!/bin/bash
db_dir="databases"

function delete_opt {

    options=(
    "Delete the whole table"
    "Delete with filters"
    "Cancel Deletion"
    )   
    echo select from the options to delete from the table
    select opt in "${options[@]}"
    do
    case "$REPLY" in
        1)
            sed -i '2,$d' "$db_dir/$db_name/$tb_name/$tb_name"
            ;;
        2)
            echo "You chose List Databases"
            bash "$SCRIPT_DIR/list_db.sh"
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


