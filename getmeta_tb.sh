#!/bin/bash
declare -a col_names=()
declare -a col_types=()
declare -a col_constraints=()

function getmeta_tb 
{
col_names=()
col_types=()
col_constraints=()
while IFS=: read -r col_name col_type constraint || [[ -n "$col_name" ]]
do
    col_names+=("$col_name")
    col_types+=("$col_type")
    col_constraints+=("$constraint")
done < "$meta_file"
}