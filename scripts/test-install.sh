#!/bin/sh
# Test install.sh against a throwaway fake Mastodon tree: install, reinstall (idempotent),
# dry-run (no changes) and uninstall (back to the original files).
set -eu
cd "$(dirname "$0")/.."
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
mkdir -p "$t/config/locales" "$t/app/javascript/styles" "$t/app/lib"
printf 'default:\n  path: styles/application.scss\n  colors:\n    - indigo\n' > "$t/config/themes.yml"
echo 'def available_theme_colors(theme)' > "$t/app/lib/themes.rb"
echo "// stub" > "$t/app/javascript/styles/application.scss"
orig=$(cd "$t" && find . -type f | sort; cat config/themes.yml)

fail() { echo "FAIL: $*" >&2; exit 1; }

./install.sh --dry-run "$t" > /dev/null
[ "$(cd "$t" && find . -type f | sort; cat config/themes.yml)" = "$orig" ] || fail "dry-run changed files"

./install.sh "$t" | grep -q "^Bolha UI $(cat VERSION)-" || fail "install.sh does not print the version"
./install.sh "$t" > /dev/null # twice: must not duplicate anything
[ "$(grep -c '^bolha-ui:' "$t/config/themes.yml")" = 1 ] || fail "bolha-ui not added exactly once"
[ "$(grep -c '^bolha-ui-expanded:$' "$t/config/themes.yml")" = 1 ] || fail "bolha-ui-expanded not added exactly once"
[ "$(grep -c '^    - cherry$' "$t/config/themes.yml")" = 2 ] || fail "colours not added exactly once per theme"
[ "$(grep -c '^    - indigo$' "$t/config/themes.yml")" = 1 ] || fail "the default theme changed"
for f in app/javascript/styles/bolha-ui.scss app/javascript/styles/bolha-ui-expanded.scss \
	app/javascript/styles/bolha-ui/_expanded.scss app/javascript/styles/bolha-ui/_palette.scss \
	app/javascript/styles/bolha-ui/_theme.scss app/javascript/styles/bolha-ui/_version.scss app/javascript/fonts/bolha-ui/ubuntu-latin-400-normal.woff2 \
	app/javascript/fonts/bolha-ui/LICENCE.txt config/locales/bolha-ui.yml; do
	[ -f "$t/$f" ] || fail "missing $f"
done
[ ! -e "$t/app/javascript/styles/bolha-ui/bolha-ui" ] || fail "reinstall nested the styles directory"

./install.sh --uninstall "$t" > /dev/null
[ "$(cd "$t" && find . -type f | sort; cat config/themes.yml)" = "$orig" ] || fail "uninstall left changes"

# Over a 1.x install: its entries and files go away, another theme's stay.
printf 'bolha-ui: styles/bolha-ui.scss\nbolha-ui-gcn: styles/bolha-ui-gcn.scss\nother: styles/other.scss' >> "$t/config/themes.yml"
mkdir -p "$t/app/javascript/styles/bolha-ui"
touch "$t/app/javascript/styles/bolha-ui-gcn.scss" "$t/app/javascript/styles/bolha-ui/_gcn.scss"
./install.sh "$t" > /dev/null
grep -q gcn "$t/config/themes.yml" && fail "the 1.x entry is still there"
grep -q '^other: styles/other.scss$' "$t/config/themes.yml" || fail "another theme was lost"
[ "$(grep -c '^bolha-ui:$' "$t/config/themes.yml")" = 1 ] || fail "bolha-ui not added over 1.x"
[ -z "$(find "$t" -name '*gcn*')" ] || fail "1.x files are still there"

# Mastodon 4: refuses and changes nothing.
rm "$t/app/lib/themes.rb"
before=$(cd "$t" && find . -type f | sort; cat config/themes.yml)
if ./install.sh "$t" > /dev/null 2>&1; then fail "installed on Mastodon 4"; fi
[ "$(cd "$t" && find . -type f | sort; cat config/themes.yml)" = "$before" ] || fail "Mastodon 4 tree changed"
echo "install.sh: ok"
