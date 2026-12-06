# Bash DBMS

A small database management system written entirely in Bash, with a graphical interface built on [Zenity](https://help.gnome.org/users/zenity/stable/) dialogs.

Databases are directories, tables are subdirectories, and rows are lines of `:`-separated text. You can create databases and tables, then insert, select, update and delete rows, all from dialog windows.

## Features

- **Databases**: create, list, connect to, and drop.
- **Tables**: create, list, and drop. Each table has typed columns (`int` or `str`) and an optional primary key.
- **Insert**: values are checked against the column type. Primary keys must be unique and non-empty, and integers are stored in plain form (`007` is stored as `7`).
- **Select**: show all records, or filter by a column with `=`, `!=` (plus `>`, `<`, `>=`, `<=` for `int` columns). Results appear in a table, with empty fields shown as `null`.
- **Delete**: delete all records (after confirmation), or only the records matching a filter. String columns also support `LIKE` with `%` (any run of characters) and `_` (any one character).
- **Update**: set a column to a new value for all records or for filtered ones, without letting a primary key end up duplicated.
- **Input checks**: database, table and column names must start with a letter and contain only letters, digits and `_`. Values cannot contain `:`, since that is the field separator.

## Requirements

- Bash 4 or later
- Zenity (`sudo apt install zenity` on Debian/Ubuntu)
- Standard tools: `awk`, `sed`, `grep`, `cut`
- A graphical session (on WSL, WSLg provides one)

## Getting started

```bash
git clone https://github.com/Ahmed-Almashad/DBMS.git
```

```bash
cd DBMS
```

```bash
./main_menu.sh
```

`main_menu.sh` can be run from any directory: it switches into its own folder, so databases are always stored in `DBMS/databases/`.

## Usage

### Main menu

| Option | What it does |
| --- | --- |
| Create Database | Asks for a name and creates `databases/<name>/` |
| List Databases | Shows all existing databases |
| Connect To Database | Opens the table menu for the selected database |
| Drop Database | Deletes the selected database and all of its tables |
| Exit | Quits the program |

### Table menu (after connecting)

| Option | What it does |
| --- | --- |
| Create Table | Asks for the table name, the number of columns, and each column's name, type and whether it is the primary key |
| List Tables | Shows the tables in the current database |
| Drop Table | Deletes the selected table |
| Insert into Table | Asks for a value for each column and appends the row |
| Select From Table | Shows all rows, or only the rows matching a condition |
| Delete From Table | Deletes all rows, or only the rows matching a condition |
| Update Table | Changes a column's value in all rows, or only in the rows matching a condition |
| Disconnect | Returns to the main menu |

Pressing **Cancel** in any dialog goes back one step.

## Storage format

```
databases/
└── company/                    # database
    └── employees/              # table
        ├── .employees_metadata # column definitions (hidden file)
        └── employees_data      # header line + one row per line
```

**Metadata**: one line per column, written as `name:type[:PK]`:

```
id:int:PK
name:str
salary:int
```

**Data**: the first line holds the column names, and each following line is one record:

```
id:name:salary
1:Ali:5000
2:Omar:7000
```

## Project structure

| File | Purpose |
| --- | --- |
| `main_menu.sh` | Entry point and main menu |
| `gui_lib.sh` | Zenity helpers: `gui_input`, `gui_menu`, `gui_list`, `gui_table`, `gui_question`, `gui_info`, `gui_error` |
| `create_db.sh`, `list_db.sh`, `connect_db.sh`, `drop_db.sh` | Database operations |
| `open_db.sh` | Table menu shown after connecting to a database |
| `create_tb.sh`, `list_tb.sh`, `drop_tb.sh` | Table operations |
| `insert_tb.sh`, `select_tb.sh`, `delete_tb.sh`, `update_tb.sh` | Record operations |
| `getmeta_tb.sh` | Reads a table's metadata into the `col_names`, `col_types` and `col_constraints` arrays |

## Limitations

- `:` cannot appear in names or values, because it separates fields.
- Each table has at most one primary key column; tables don't have to have one.
