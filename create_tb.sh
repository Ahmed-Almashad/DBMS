
#!/bin/bash

function create_table {

read -p "Please enter table name: " tb_name
if [ -e $db_dir/$db_name/$tb_name ]
then
    echo "table is already exist"
else
read -p "please enter columns number to be created: " numCol
pk=0
for ((i=0;i<$numCol;i++))
do
	line=""
	read -p "please enter column name: " colName
	line+=$colName
	read -p "please enter column Datatype (int/str): " colType
	line+=:$colType
	
	if [[ $pk -eq 0 ]]
	then
		read -p "Do you want to make this column pk (y/n): " checkPk
		if [[ "yes" =~ $checkPk ]]
		then
			line+=:PK
			pk=1
		fi	
	fi
	echo $line >> .$tbName"_metadata"
	
done
touch $tbName
echo "table is created successfully"
fi
}

create_table
