#!/usr/bin/env bash
# Diagnóstico de rendimiento (solo lectura). No desactiva nada.
# Uso: ./optimizar.sh            -> informe
#      ./optimizar.sh --clean    -> además limpia cachés del sistema si hay sudo limitado
set -uo pipefail

CLEAN=0
SCC=0
for arg in "$@"; do
    case "$arg" in
        --clean) CLEAN=1 ;;
        --scc) SCC=1 ;;
    esac
done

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
echo "  2. Limpia caché antigua de pacman: sudo pacman -Sc --noconfirm"
echo "     Modo profundo (borra TODA la caché): ./optimizar.sh --clean --scc"
echo "  3. Reduce logs: sudo journalctl --vacuum-time=7d"
echo "  4. No desactives servicios sin revisarlos antes."
echo

if [[ $CLEAN -eq 1 ]]; then
    echo "Ejecutando limpieza de sistema con sudo limitado..."
    if [[ $SCC -eq 1 ]]; then
        echo "  modo profundo: se borrará TODA la caché de paquetes"
        printf 's\ns\n' | sudo -n pacman -Scc 2>&1 | tail -8
        # pacman puede devolver error al no poder borrar carpetas download-* vacías;
        # lo relevante es que los archivos de la caché hayan desaparecido.
        if [[ $(find /var/cache/pacman/pkg -type f 2>/dev/null | wc -l) -eq 0 ]]; then
            echo "  pacman -Scc: OK (caché vacía)"
        else
            echo "  pacman -Scc: quedan archivos. Revisa la regla de sudoers del README.md"
        fi
    elif sudo -n pacman -Sc --noconfirm 2>&1 | tail -5; then
        echo "  pacman -Sc: OK"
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
