# WordPress-Theme „Harika"

Der Code in `themes/harika/` wird per GitHub Actions nach
`public_html/wp-content/themes/harika` bei Turhost übertragen. Das Hochladen
aktiviert das Theme nicht, die sichtbare Website bleibt unverändert.

## Einmalige Einrichtung

1. **cPanel → FTP-Konten:** neues Konto anlegen, z. B. `wptheme`, Verzeichnis
   `public_html/wp-content/themes/harika`. Nur dieser Ordner, nicht `public_html`.
2. **GitHub → Settings → Secrets and variables → Actions:** zwei Secrets anlegen:
   - `TURHOST_WP_FTP_USER`: vollständiger Benutzername, z. B. `wptheme@harikaseylerdukkani.com`
   - `TURHOST_WP_FTP_PASSWORD`: Passwort dieses Kontos
   
   `TURHOST_FTP_HOST` existiert bereits und wird mitbenutzt.
3. **Actions → Deploy WordPress theme to Turhost (FTPS):** erst mit `dry_run` testen,
   danach ohne `dry_run` hochladen.
4. Automatisch bei jeder Änderung auf `main`: Variable `TURHOST_WP_DEPLOY_ENABLED=true` setzen.

Passwörter gehören nie in den Code oder in einen Chat. Dieses Repository ist öffentlich.

Dateien werden auf dem Server nie gelöscht. Ist der Zielordner nicht leer und enthält
kein Harika-Theme, bricht die Übertragung ab.
