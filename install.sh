#!/bin/sh
# Install (or remove) Bolha UI in a Mastodon source tree.
#
# Usage: ./install.sh [--dry-run] [--uninstall] <mastodon-dir>
#   <mastodon-dir>  the Mastodon checkout, e.g. /home/mastodon/live
#   --dry-run       only print what would change
#   --uninstall     remove the files and the themes.yml entries this script added
#
# It copies the theme into <mastodon-dir> (styles, fonts, theme names) and adds its two entries
# (bolha-ui and bolha-ui-expanded) to config/themes.yml, replacing the ones of Bolha UI 1.x. Nothing else in the tree is touched. Afterwards, rebuild the assets and
# restart Mastodon (the script prints how).
set -eu

here=$(cd "$(dirname "$0")" && pwd)
dry=0
uninstall=0
while [ $# -gt 0 ]; do
	case "$1" in
	--dry-run) dry=1; shift ;;
	--uninstall) uninstall=1; shift ;;
	-h | --help) sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
	-*) echo "unknown option: $1 (see --help)" >&2; exit 2 ;;
	*) break ;;
	esac
done
[ $# -eq 1 ] || { echo "usage: $0 [--dry-run] [--uninstall] <mastodon-dir>" >&2; exit 2; }
dest=$(cd "$1" && pwd)

if [ ! -f "$dest/config/themes.yml" ] || [ ! -f "$dest/app/javascript/styles/application.scss" ]; then
	echo "$dest does not look like a Mastodon source tree (no config/themes.yml or app/javascript/styles/application.scss)" >&2
	exit 1
fi

# Mastodon 5 lists the colours of each theme; 4.x doesn't know how to read such an entry.
if [ "$uninstall" -eq 0 ] && ! grep -q available_theme_colors "$dest/app/lib/themes.rb" 2>/dev/null; then
	echo "$dest is not Mastodon 5. For Mastodon 4.6 and 4.7, use Bolha UI 1.2:" >&2
	echo "https://gitlab.gutocarvalho.net/open/bolha/mastodon-bolha-ui/-/tree/v1.2.0" >&2
	exit 1
fi

run() {
	if [ "$dry" -eq 1 ]; then echo "would: $*"; else "$@"; fi
}

# The files the theme owns, relative to the Mastodon tree.
files="app/javascript/styles/bolha-ui.scss
app/javascript/styles/bolha-ui-expanded.scss
app/javascript/styles/bolha-ui
app/javascript/fonts/bolha-ui
config/locales/bolha-ui.yml"
# The files only Bolha UI 1.x had.
old_files="app/javascript/styles/bolha-ui-gcn.scss
app/javascript/styles/bolha-ui/_gcn.scss"
entry="bolha-ui:
  path: styles/bolha-ui.scss
  colors:
    - yellow
    - orange
    - red
    - cherry
    - purple
    - lagoon
    - green
    - graphite
bolha-ui-expanded:
  path: styles/bolha-ui-expanded.scss
  colors:
    - yellow
    - orange
    - red
    - cherry
    - purple
    - lagoon
    - green
    - graphite"

# themes.yml without our entries: the lines that start with bolha-ui (and 1.x's bolha-ui-gcn) and the indented ones after them.
other_themes() {
	awk '/^bolha-ui(-gcn|-expanded)?:/ { skip = 1; next } /^[^ ]/ { skip = 0 } !skip' "$dest/config/themes.yml"
}

# Replace themes.yml with what comes from stdin, keeping the file's owner and mode.
write_themes() {
	tmp=$(mktemp)
	cat > "$tmp"
	cat "$tmp" > "$dest/config/themes.yml"
	rm -f "$tmp"
}

if [ "$uninstall" -eq 1 ]; then
	for f in $files $old_files; do
		[ -e "$dest/$f" ] && run rm -rf "$dest/$f"
	done
	if grep -q '^bolha-ui' "$dest/config/themes.yml"; then
		if [ "$dry" -eq 1 ]; then
			echo "would: remove bolha-ui and bolha-ui-expanded from config/themes.yml"
		else
			other_themes | write_themes
		fi
	fi
	echo "Bolha UI removed from $dest. Users who had it fall back to the site's default theme."
else
	for f in $old_files; do
		[ -e "$dest/$f" ] && run rm -f "$dest/$f"
	done
	for f in $files; do
		if [ -d "$here/src/$f" ]; then
			# Copy the directory's contents, so a reinstall updates it instead of nesting it.
			run mkdir -p "$dest/$f"
			run cp -R "$here/src/$f/." "$dest/$f/"
		else
			run mkdir -p "$(dirname "$dest/$f")"
			run cp "$here/src/$f" "$dest/$f"
		fi
	done
	themes=$(other_themes; echo "$entry")
	if [ "$themes" = "$(cat "$dest/config/themes.yml")" ]; then
		echo "themes.yml already has bolha-ui and bolha-ui-expanded"
	elif [ "$dry" -eq 1 ]; then
		echo "would: add bolha-ui, bolha-ui-expanded and their colours to config/themes.yml"
	else
		echo "$themes" | write_themes
	fi
	echo "$(sed -n 's/.*"\(Bolha UI [^"]*\)".*/\1/p' "$here/src/app/javascript/styles/bolha-ui/_version.scss") installed in $dest."
fi

cat <<EOF

Next steps:
  1. Rebuild the assets (as the mastodon user, in $dest):
       RAILS_ENV=production bundle exec rails assets:precompile
     Docker: build your own image from this tree (see the README).
  2. Restart Mastodon:
       sudo systemctl restart mastodon-web mastodon-sidekiq mastodon-streaming
  3. Users pick "Bolha UI" (or "Bolha UI Expanded", with more room between the columns of
     the advanced interface) and its colour in Preferences > Appearance; admins can make
     either the site default in Administration > Server settings > Appearance.
  4. Coming from Bolha UI 1.x? See "Upgrading from 1.x" in the README.
EOF
