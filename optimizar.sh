#!/usr/bin/env bash
# Diagnóstico de rendimiento (solo lectura). No desactiva nada.
# Uso: ./optimizar.sh            -> informe
#      ./optimizar.sh --clean    -> además limpia cachés del sistema si hay sudo limitado
set -uo pipefail

CLEAN=0
[[ "${1:-}" == "--clean" ]] && CLEAN=1

linea() { printf '%s\n' '----------------------------------------------------------------------'; }

echo "=== INFORME DE OPTIMIZACION ==="
linea

echo "Discos:"
df -h / /home 2>/dev/null | sed -n '1,4p'
linea

echo "Caché de paquetes pacman (requiere root para limpiarse):"
du -sh /var/cache/pacman/pkg 2>/dev/null || echo "  (sin acceso total)"
echo "Journal del sistema:"
journalctl --disk-usage 2>/dev/null || echo "  (sin acceso)"
linea

echo "Carpetas más grandes de tu home:"
du -sh "$HOME"/* "$HOME"/.[!.]* 2>/dev/null | sort -hr | head -15
linea

echo "Procesos que más memoria usan:"
ps -eo pid,comm,%mem,%cpu,rss --sort=-%mem | head -12
echo
echo "Procesos que más CPU usan:"
ps -eo pid,comm,%mem,%cpu --sort=-%cpu | head -12
linea

echo "Procesos de navegador:"
echo "  firefox: $(pgrep -c -x firefox 2>/dev/null || echo 0)"
echo "  chromium/chrome: $(pgrep -c -f 'chrome|chromium' 2>/dev/null || echo 0)"
linea

echo "Inicio automático (usuario):"
ls -A "$HOME/.config/autostart" 2>/dev/null || echo "  (vacío)"
echo
echo "Servicios de usuario habilitados:"
systemctl --user list-unit-files --state=enabled --no-pager 2>/dev/null | head -20
echo
echo "Servicios del sistema habilitados:"
systemctl list-unit-files --state=enabled --no-pager 2>/dev/null | head -25
linea

echo "Paquetes huérfanos (solo informe; NO se desinstalan):"
pacman -Qdt 2>/dev/null | head -20 || echo "  (sin acceso o ninguno)"
linea

echo "RECOMENDACIONES"
echo "  1. Cierra pestañas de Firefox: cada pestaña crea varios procesos."
echo "  2. Limpia la caché de pacman (~5 GB): sudo pacman -Sc --noconfirm"
echo "  3. Reduce logs: sudo journalctl --vacuum-time=7d"
echo "  4. No desactives servicios sin revisarlos antes."
echo

if [[ $CLEAN -eq 1 ]]; then
    echo "Ejecutando limpieza de sistema con sudo limitado..."
    if sudo -n pacman -Sc --noconfirm 2>&1 | tail -5; then
        echo "  pacman: OK"
    else
        echo "  pacman: sin permiso. Instala la regla de sudoers indicada en README.md"
    fi
    if sudo -n journalctl --vacuum-time=7d 2>&1 | tail -5; then
        echo "  journalctl: OK"
    else
        echo "  journalctl: sin permiso."
    fi
else
    echo "Para limpiar el sistema: ./optimizar.sh --clean"
fi
