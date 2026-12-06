#!/bin/bash

if ! command -v zenity >/dev/null 2>&1; then
    echo "Error: zenity is not installed (try: sudo apt install zenity)." >&2
    exit 1
fi

GUI_TITLE="Bash DBMS"
GUI_WIDTH=600
GUI_HEIGHT=450

function _gui_escape {
    local s=${1//'&'/'&amp;'}
    s=${s//'<'/'&lt;'}
    printf '%s' "${s//'>'/'&gt;'}"
}

function gui_input {
    zenity --entry --title="$GUI_TITLE" --text="$1" --width=$GUI_WIDTH 2>/dev/null
}

function gui_menu {
    local text choice i
    text=$(_gui_escape "$1"); shift
    while true; do
        choice=$(printf '%s\n' "$@" | zenity --list --title="$GUI_TITLE" --text="$text" \
            --column="Option" --hide-header --width=$GUI_WIDTH --height=$GUI_HEIGHT 2>/dev/null) || return 1
        for ((i = 1; i <= $#; i++)); do
            [[ ${!i} == "$choice" ]] && { echo "$i"; return 0; }
        done
    done
}

function gui_list {
    zenity --list --title="$GUI_TITLE" --text="$(_gui_escape "$1")" \
        --column="Name" --hide-header --width=$GUI_WIDTH --height=$GUI_HEIGHT 2>/dev/null
}

function gui_table {
    local line i
    local -a cols args=() fields
    IFS= read -r line || return 1
    IFS=$'\t' read -ra cols <<< "$line"
    for i in "${cols[@]}"; do args+=(--column="$i"); done
    while IFS= read -r line; do
        IFS=$'\t' read -ra fields <<< "$line"
        for ((i = 0; i < ${#cols[@]}; i++)); do printf '%s\n' "${fields[i]-}"; done
    done | zenity --list --title="$GUI_TITLE" --text="$(_gui_escape "$1")" "${args[@]}" \
        --width=$GUI_WIDTH --height=$GUI_HEIGHT >/dev/null 2>&1
    return 0
}

function gui_question {
    zenity --question --title="$GUI_TITLE" --no-markup --text="$1" --width=$GUI_WIDTH 2>/dev/null
}

function gui_info {
    zenity --info --title="$GUI_TITLE" --no-markup --text="$1" --width=$GUI_WIDTH 2>/dev/null
    return 0
}

function gui_error {
    zenity --error --title="$GUI_TITLE" --no-markup --text="$1" --width=$GUI_WIDTH 2>/dev/null
    return 0
}
