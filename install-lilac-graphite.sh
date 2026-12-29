#!/bin/sh
# Install into this service's persistent /data volume, then restart just Forgejo.
set -eu
cd "$(dirname "$0")"
theme="theme-lilac-graphite.css"
test -s "$theme"

# Copy only the stylesheet through stdin. Keep app.ini and its backup in /data.
install=$(cat <<'IN_CONTAINER'
set -eu
cd "${GITEA_CUSTOM:-/data/gitea}"
config=conf/app.ini
assets=public/assets/css
test -s "$config"
mkdir -p "$assets"
umask 077
tmp_ini=$(mktemp conf/app.ini.lilac.XXXXXX)
tmp_css=$(mktemp "$assets/.lilac.XXXXXX")
trap 'rm -f "$tmp_ini" "$tmp_css"' EXIT
cat > "$tmp_css"
test -s "$tmp_css"
chmod 644 "$tmp_css"

# Use the installed build's themes when the instance has no explicit list.
builtins=$(forgejo embedded list 'public/assets/css/theme-*.css' |
    sed -n 's|^public/assets/css/theme-\(.*\)\.css$|\1|p' | paste -sd, -)
case ",$builtins," in
    *,forgejo-dark,*) ;;
    *) echo "Could not find Forgejo Dark" >&2; exit 1 ;;
esac
awk -v defaults="$builtins" '
    function add() { print "THEMES = " defaults ",lilac-graphite" }
    /^[[:space:]]*\[/ {
        if (ui && !found) add()
        ui = (tolower($0) ~ /^[[:space:]]*\[ui\][[:space:]]*([;#].*)?$/)
        if (ui && ++seen > 1) exit 2
    }
    ui && toupper($0) ~ /^[[:space:]]*THEMES[[:space:]]*=/ {
        if (++found > 1) exit 2
        value = $0
        sub(/^[^=]*=[[:space:]]*/, "", value)
        sub(/[[:space:]]*([;#].*)?$/, "", value)
        if (value !~ /^[[:alnum:]_., -]*$/) exit 2
        if (value == "") { add(); next }
        if (value !~ /(^|,)[[:space:]]*lilac-graphite[[:space:]]*(,|$)/) {
            start = index($0, "=")
            rest = substr($0, start + 1)
            sub(/^[[:space:]]*/, "", rest)
            print "THEMES = " value ",lilac-graphite" substr(rest, length(value)+1)
            next
        }
    }
    { print }
    END {
        if (!seen) print "\n[ui]"
        if (!seen || (ui && !found)) add()
    }
' "$config" > "$tmp_ini" || { echo "Could not safely update [ui] THEMES" >&2; exit 1; }

mv "$tmp_css" "$assets/theme-lilac-graphite.css"
if ! cmp -s "$config" "$tmp_ini"; then
    backup=$(mktemp conf/app.ini.before-lilac-graphite.XXXXXX)
    cat "$config" > "$backup"
    chmod "$(stat -c %a "$config")" "$tmp_ini"
    mv "$tmp_ini" "$config"
    echo "Saved previous configuration in $PWD/$backup"
fi
IN_CONTAINER
)
podman exec -i --user git forgejo sh -c "$install" < "$theme"
podman restart forgejo

# Wait for the HTTP endpoint, then compare the deployed asset byte for byte.
served=$(mktemp)
trap 'rm -f "$served"' EXIT
curl -fsS --retry 20 --retry-delay 1 --retry-connrefused --max-time 5 \
    "http://127.0.0.1:5000/assets/css/$theme" -o "$served"
cmp "$theme" "$served"
echo "Verified lilac-graphite. Choose it under Settings → Appearance."
