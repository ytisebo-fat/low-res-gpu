#!/bin/bash
# Low Res GPU - character switcher (macOS).
# Keeps a saved Jagex login per character and starts the development client with the one you pick.
#
# Saving a character (once per character):
#   1. In the Jagex Launcher, select the character and click Play with RuneLite. Wait for the login screen.
#   2. Double-click this file and choose S. It reads the login from that RuneLite (like
#      capture-jagex-login.command) and saves it under the character's name.
# Switching: double-click this file and choose the character's number.
#
# The saved logins are keys to your account: never share them. They live in ~/.runelite/logins
cd "$(dirname "$0")" || exit 1

RL="$HOME/.runelite"
STORE="$RL/logins"
CUR="$RL/jagex-login.env"
mkdir -p "$STORE"
chmod 700 "$STORE"

display_name() {
	grep '^export JX_DISPLAY_NAME=' "$1" | head -1 | sed -E "s/^export JX_DISPLAY_NAME=//; s/^'(.*)'$/\1/"
}

save_character() {
	# Read the login from the RuneLite that the Jagex Launcher started
	if ! bash ./capture-jagex-login.command; then
		return
	fi
	[ -f "$CUR" ] || return
	name="$(display_name "$CUR")"
	echo
	if [ -n "$name" ]; then
		read -r -p "Save as '$name'? Press Enter, or type another name: " other
		[ -n "$other" ] && name="$other"
	else
		read -r -p "Name for this character: " name
	fi
	name="${name//\//}"
	[ -z "$name" ] && return
	cp "$CUR" "$STORE/$name.env"
	chmod 600 "$STORE/$name.env"
	echo "Saved $name."
	read -r -p "Press Enter to continue..."
}

delete_character() {
	echo
	read -r -p "Number of the character to delete: " d
	if [[ "$d" =~ ^[0-9]+$ ]] && [ "$d" -ge 1 ] && [ "$d" -le ${#files[@]} ]; then
		f="${files[$((d - 1))]}"
		n="$(basename "$f" .env)"
		read -r -p "Delete $n? (y/n): " yes
		if [ "$yes" = "y" ] || [ "$yes" = "Y" ]; then
			rm -f "$f" && echo "Deleted $n."
			read -r -p "Press Enter to continue..."
		fi
	fi
}

while true; do
	clear
	echo "Low Res GPU - character switcher"
	echo
	files=()
	for f in "$STORE"/*.env; do
		[ -e "$f" ] || continue
		files+=("$f")
	done
	i=0
	for f in "${files[@]}"; do
		i=$((i + 1))
		echo "  $i. $(basename "$f" .env)"
	done
	[ ${#files[@]} -eq 0 ] && echo "  (no saved characters yet - choose S to save one)"
	echo
	echo "  S. Save the character that's open in RuneLite now (started by the Jagex Launcher)"
	echo "  D. Delete a saved character"
	echo "  Q. Quit"
	echo
	read -r -p "Choose: " c
	case "$c" in
		[Qq]) exit 0 ;;
		[Ss]) save_character ;;
		[Dd]) delete_character ;;
		*)
			if [[ "$c" =~ ^[0-9]+$ ]] && [ "$c" -ge 1 ] && [ "$c" -le ${#files[@]} ]; then
				sel="${files[$((c - 1))]}"
				cp "$sel" "$CUR"
				chmod 600 "$CUR"
				echo "Switched to $(basename "$sel" .env). Starting the game..."
				echo
				exec bash ./run.command
			fi
			;;
	esac
done
