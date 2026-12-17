#!/usr/bin/env bash
# Actualiza CachyOS/Arch con pacman y verifica que las herramientas sigan funcionando.
# Uso: ./actualizar.sh              -> actualizar y verificar
#      ./actualizar.sh --clean      -> además limpiar caché de paquetes al terminar
set -uo pipefail

CLEAN=0
[[ "${1:-}" == "--clean" ]] && CLEAN=1
[[ "${1:-}" == "" || $CLEAN -eq 1 ]] || { echo "Opción desconocida: $1" >&2; exit 1; }

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
linea() { printf '%s\n' '----------------------------------------------------------------------'; }

echo "=== ACTUALIZACION DEL SISTEMA ==="
linea
echo "Sistema: $(grep -m1 '^PRETTY_NAME=' /etc/os-release | cut -d= -f2-)"
echo "Fecha:   $(date '+%Y-%m-%d %H:%M')"
echo
echo "Antes de empezar:"
df -h / /home 2>/dev/null | sed -n '1,4p'
linea

# Nota: sudo pedirá la contraseña. La regla NOPASSWD solo autoriza limpieza.
if sudo pacman -Syu; then
    echo
    echo "Actualización terminada correctamente."
else
    echo
    echo "AVISO: pacman terminó con errores. Revisa el texto anterior antes de continuar."
fi

linea
echo "Archivos .pacnew / .pacsave generados (revisar, no borrar a ciegas):"
find /etc -type f \( -name '*.pacnew' -o -name '*.pacsave' \) 2>/dev/null | head -20 || true
linea

if [[ $CLEAN -eq 1 ]]; then
    echo "Limpiando caché de paquetes..."
    bash "$REPO/optimizar.sh" --clean --scc 2>&1 | tail -8
    linea
fi

echo "Verificando herramientas de Mi Roolkit:"
if bash "$REPO/status.sh" | tail -11 | grep -q 'FALTA\|FAIL\|NO'; then
    bash "$REPO/status.sh" | tail -12
    echo "AVISO: alguna herramienta no responde. Prueba: cd '$REPO' && ./install.sh"
else
    bash "$REPO/status.sh" | tail -11
    echo
    echo "Las 11 herramientas siguen disponibles."
fi
linea

echo "Estado final del disco:"
df -h / /home 2>/dev/null | sed -n '1,4p'
echo
echo "Si hubo actualización del kernel o de bibliotecas, reinicia cuando puedas:"
echo "  reboot"
