#!/usr/bin/bash
# Umbral: ajustes del sistema durante la compilación de la imagen.
set -euo pipefail

UMBRAL_VERSION="${UMBRAL_VERSION:-0.1.0}"
REPO_URL="https://github.com/LeonFerLo/umbral"

# --- 1. Marca: nombre del sistema (ID sigue siendo fedora para no romper herramientas) ---
f=/usr/lib/os-release
fedora_version="$(. "$f"; echo "$VERSION_ID")"
setkey() {  # setkey CLAVE "valor"
    if grep -q "^$1=" "$f"; then sed -i "s|^$1=.*|$1=\"$2\"|" "$f"; else echo "$1=\"$2\"" >> "$f"; fi
}
setkey NAME "Umbral"
setkey PRETTY_NAME "Umbral ${UMBRAL_VERSION} (basado en Fedora ${fedora_version})"
setkey VARIANT "Umbral"
setkey VARIANT_ID "umbral"
setkey IMAGE_VERSION "${UMBRAL_VERSION}"
setkey LOGO "start-here-kde"
setkey HOME_URL "${REPO_URL}"
setkey DOCUMENTATION_URL "${REPO_URL}#readme"
setkey SUPPORT_URL "${REPO_URL}/issues"
setkey BUG_REPORT_URL "${REPO_URL}/issues"

# --- 3. Apps con nombres simples (en español) ---
rename_app() {  # rename_app archivo.desktop "Nombre"
    local d="/usr/share/applications/$1"
    [[ -f "$d" ]] || { echo "aviso: no existe $d"; return 0; }
    sed -i -e '/^Name\[es/d' -e "0,/^Name=.*/s//&\nName[es]=$2/" "$d"
}
rename_app org.kde.dolphin.desktop "Explorador de archivos"
rename_app org.kde.discover.desktop "Tienda"
rename_app org.kde.konsole.desktop "Terminal"
rename_app systemsettings.desktop "Configuración"
rename_app org.kde.plasma-systemmonitor.desktop "Administrador de tareas"

# --- Tema por defecto: el de Umbral, no el de Fedora ---
rpm -e --nodeps plasma-lookandfeel-fedora 2>/dev/null \
    || rm -rf /usr/share/plasma/look-and-feel/org.fedoraproject.*
k=/usr/share/kde-settings/kde-profile/default/xdg/kdeglobals
if [[ -f "$k" ]]; then
    sed -i 's/^LookAndFeelPackage=.*/LookAndFeelPackage=org.umbral.desktop/' "$k"
fi

chmod 0755 /usr/bin/umbral-run-exe /usr/libexec/umbral-first-login
