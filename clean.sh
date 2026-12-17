#!/usr/bin/env bash
# Limpieza segura de cachés regenerables. Por defecto solo muestra (dry-run).
# Uso: ./clean.sh            -> ver qué se limpiaría
#      ./clean.sh --apply    -> limpiar de verdad
#      ./clean.sh --apply --browser -> además limpiar caché de Firefox (si está cerrado)
set -euo pipefail

APPLY=0
BROWSER=0
for arg in "$@"; do
    case "$arg" in
        --apply) APPLY=1 ;;
        --browser) BROWSER=1 ;;
        *) echo "Opción desconocida: $arg" >&2; exit 1 ;;
    esac
done

CACHE="$HOME/.cache"
TARGETS=(
    "$CACHE/pip"
    "$CACHE/go-build"
    "$CACHE/torbrowser/download"
    "$CACHE/yay"
    "$CACHE/thumbnails"
    "$CACHE/appstream"
    "$CACHE/mesa_shader_cache"
    "$CACHE/fontconfig"
)

if [[ $BROWSER -eq 1 ]]; then
    if pgrep -x firefox >/dev/null 2>&1; then
        echo "Aviso: Firefox está abierto; se omite su caché. Ciérralo y vuelve a intentar."
    else
        while IFS= read -r d; do TARGETS+=("$d"); done < <(find "$CACHE/mozilla/firefox" -type d -name cache2 2>/dev/null)
    fi
fi

echo "=== Limpieza segura $( [[ $APPLY -eq 1 ]] && echo '(APPLY)' || echo '(dry-run)' ) ==="
echo
echo "Nunca se tocan: ~/.local, ~/.config, ~/.ssh, ~/.gnupg, ~/.creds.txt,"
echo "~/OSINT, ~/Herramientas, ~/Proyectos, ~/Mr.Holmes, ~/Wordlists, ~/reports, ~/git, ~/pandas."
echo

liberado=0
for t in "${TARGETS[@]}"; do
    [[ -e "$t" ]] || continue
    tam="$(du -sh "$t" 2>/dev/null | cut -f1)"
    if [[ $APPLY -eq 1 ]]; then
        rm -rf "$t"
        echo "eliminado  $tam  $t"
    else
        echo "se limpiaría  $tam  $t"
    fi
done

if [[ -d "$CACHE/uv" ]] && command -v uv >/dev/null 2>&1; then
    tam="$(du -sh "$CACHE/uv" 2>/dev/null | cut -f1)"
    if [[ $APPLY -eq 1 ]]; then
        uv cache clean >/dev/null 2>&1 || rm -rf "$CACHE/uv"
        echo "eliminado  $tam  $CACHE/uv"
    else
        echo "se limpiaría  $tam  $CACHE/uv"
    fi
fi

echo
if [[ $APPLY -eq 0 ]]; then
    echo "Esto es una simulación. Para aplicar: ./clean.sh --apply"
else
    echo "Listo. Los comandos y herramientas siguen intactos."
fi
