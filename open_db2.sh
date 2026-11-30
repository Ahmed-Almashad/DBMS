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
    for i in "${!options[@]}"
    do
        echo "$((i + 1))) ${options[$i]}"
    done
    read -rp "Please select an option (1-${#options[@]}): " REPLY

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
    db_name=""
    echo =============================================
    break
    ;;
    esac
done