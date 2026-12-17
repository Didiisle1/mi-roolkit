#!/usr/bin/env bash
printf '%-16s %-10s %s\n' COMANDO ESTADO RUTA
printf '%s\n' '----------------------------------------------------------------------'
while IFS='|' read -r name type source mode command alias_list existing || [[ -n "$name" ]]; do
    [[ -z "$name" || "$name" == \#* ]] && continue
    if ruta="$(command -v "$name" 2>/dev/null)"; then
        printf '%-16s %-10s %s\n' "$name" 'OK' "$ruta"
    else
        printf '%-16s %-10s %s\n' "$name" 'FALTA' '-'
    fi
done < "$(cd "$(dirname "$0")" && pwd)/tools.conf"
if ruta="$(command -v osint-kit 2>/dev/null)"; then
    printf '%-16s %-10s %s\n' 'osint-kit' 'OK' "$ruta"
else
    printf '%-16s %-10s %s\n' 'osint-kit' 'FALTA' '-'
fi
