#!/bin/bash

options=(
    "Create Table"
    "List Tables"
    "Drop Table"
    "Insert into Table"
    "Select From Table"
    "Delete From Table"
    "Update Table"
    "disconnect from database"
)
echo connected to $db_name
echo select the operation you want to make on the database
while true
do
    echo
    for i in "${!options[@]}"
    do
        echo "$((i + 1))) ${options[$i]}"
    done
    read -rp "Please select an option (1-${#options[@]}): " REPLY || break

    case $REPLY in
    1)
        source create_tb.sh
        ;;
    2)
        source list_tb.sh
        ;;
    3)
        source drop_tb.sh
        ;;
    4)
        source insert_tb.sh
        ;;
    5)
        source select_tb.sh
        ;;
    6)
        source delete_tb.sh
        ;;
    7)
        source update_tb.sh
        ;;
    8)
        echo =============================================
        echo disconnected from $db_name
        echo =============================================
        break
        ;;
    *)
        echo "Invalid option ($REPLY). Please enter a number between 1 and ${#options[@]}."
        ;;
    esac
done
db_name=""
