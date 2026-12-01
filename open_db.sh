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
PS3="Please select an option (1-${#options[@]}): "
select option in "${options[@]}"
do
    case $REPLY in
    1)
        echo create table
        ;;
    2)
        source list_tb.sh
        ;;
    3)
        source drop_tb.sh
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