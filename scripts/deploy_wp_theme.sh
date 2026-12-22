#!/usr/bin/env bash
# Uploads the WordPress theme over explicit, certificate-verified FTPS.
# The FTP account must be restricted to wp-content/themes/harika.
# Never deletes files on the server.
set -euo pipefail

THEME_DIR="${THEME_DIR:-wordpress/themes/harika}"
DRY_RUN="${DRY_RUN:-true}"
FTP_PORT="${FTP_PORT:-21}"

for name in FTP_HOST FTP_USER LFTP_PASSWORD; do
  if [[ -z "${!name:-}" ]]; then
    echo "::error::$name is missing. See wordpress/README.md."
    exit 1
  fi
done
test -f "$THEME_DIR/style.css"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

ftps() {
  lftp -e "set cmd:fail-exit true;
    set ftp:ssl-force true; set ftp:ssl-protect-data true;
    set ssl:verify-certificate true; set ssl:check-hostname true;
    set net:max-retries 2; set net:timeout 25;
    open --env-password -u $FTP_USER -p $FTP_PORT ftp://$FTP_HOST;
    $1; bye"
}

# Guard: the login folder must be empty or already hold this theme.
ftps "cls -1 -a" > "$work/listing"
entries=$(sed -e 's#/$##' -e 's#^\./##' "$work/listing" | grep -vxE '\.|\.\.|\.ftpquota|' || true)
if [[ -n "$entries" ]]; then
  if ! grep -qx 'style.css' <<<"$entries"; then
    echo "::error::The FTP folder is not empty and does not contain the Harika theme. Check the folder of the FTP account."
    exit 1
  fi
  ftps "get style.css -o $work/remote.css"
  if ! grep -qE '^Theme Name: Harika\s*$' "$work/remote.css"; then
    echo "::error::The FTP folder contains a different theme. Nothing was uploaded."
    exit 1
  fi
fi

if [[ "$DRY_RUN" == "true" ]]; then
  ftps "mirror --reverse --dry-run --verbose --no-perms $THEME_DIR ."
  echo "Connection works. Dry run only, nothing was uploaded."
else
  ftps "mirror --reverse --verbose --no-perms $THEME_DIR ."
  echo "Theme uploaded."
fi
