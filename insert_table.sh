
function insert_into_table() {
    local table_name data_file meta_file num n ans
    local col_name col_type col_pk entry=""
    local re='^-?[0-9]+$'

    echo "===== Insert Into Table ====="

    if [[ -z "$db_name" || ! -d "$db_dir/$db_name" ]]; then
        echo "Error: No database selected."
        return 1
    fi

    ls -1 "$db_dir/$db_name"
    read -rp "Enter table name: " table_name

    if [[ ! "$table_name" =~ ^[a-zA-Z][a-zA-Z0-9_]*$ ]]; then
        echo "Error: Invalid table name."
        return 1
    fi

    data_file="$db_dir/$db_name/$table_name/${table_name}_data"
    meta_file="$db_dir/$db_name/$table_name/${table_name}_metadata"

    if [[ ! -d "$db_dir/$db_name/$table_name" ]]; then
        echo "Error: Table '$table_name' doesn't exist."
        return 1
    fi

    num=$(wc -l < "$meta_file")

    for ((n = 1; n <= num; n++)); do
        col_name=$(awk -F: 'NR == '"$n"' {print $1}' "$meta_file")
        col_type=$(awk -F: 'NR == '"$n"' {print $2}' "$meta_file")
        col_pk=$(awk -F: 'NR == '"$n"' {print $3}' "$meta_file")

        while true; do
            read -rp "Enter $col_name ($col_type): " ans

            if [[ "$ans" == *:* ]]; then
                echo "Error: Value cannot contain ':'."
            elif [[ "$col_type" == "int" && ! "$ans" =~ $re ]]; then
                echo "Error: Entry needs to be an integer."
            elif [[ "$col_pk" == "PK" && -z "$ans" ]]; then
                echo "Error: Primary key cannot be empty."
            elif [[ "$col_pk" == "PK" ]] && tail -n +2 "$data_file" | cut -d: -f"$n" | grep -Fxq "$ans"; then
                echo "Error: Duplicate primary key '$ans'."
            else
                break
            fi
        done

        if [[ $n -eq 1 ]]; then
            entry="$ans"
        else
            entry+=":$ans"
        fi
    done

    echo "$entry" >> "$data_file"

    if [[ $? -eq 0 ]]; then
        echo "Row inserted successfully."
    else
        echo "Error: Failed to insert row."
        return 1
    fi
}
insert_into_table
