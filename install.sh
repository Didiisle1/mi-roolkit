#!/usr/bin/env bash
# Instala las herramientas de tools.conf y crea lanzadores en ~/.local/bin.
# Uso: ./install.sh [nombre ...]   (sin argumentos instala todas)
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
CONF="$HERE/tools.conf"
BIN="$HOME/.local/bin"
TOOLS_DIR="${MIROOLKIT_DIR:-$HOME/.local/share/mi-roolkit/tools}"

mkdir -p "$BIN" "$TOOLS_DIR"

ONLY=("$@")

wanted() {
    [[ ${#ONLY[@]} -eq 0 ]] && return 0
    local n
    for n in "${ONLY[@]}"; do
        [[ "$n" == "$1" ]] && return 0
    done
    return 1
}

make_alias() {
    local target="$1" alias_list="$2" a
    [[ "$alias_list" == "-" || -z "$alias_list" ]] && return 0
    IFS=',' read -ra aliases <<< "$alias_list"
    for a in "${aliases[@]}"; do
        a="$(echo "$a" | xargs)"
        [[ -z "$a" ]] && continue
        ln -sf "$target" "$BIN/$a"
        echo "    alias: $a"
    done
}

install_pipx() {
    local name="$1" package="$2"
    if command -v "$name" >/dev/null 2>&1; then
        echo "    ya disponible: $(command -v "$name")"
    elif command -v pipx >/dev/null 2>&1; then
        pipx install "$package"
    elif command -v uv >/dev/null 2>&1; then
        uv tool install "$package"
    else
        echo "    ERROR: necesario pipx o uv para instalar $name" >&2
        return 1
    fi
    if command -v "$name" >/dev/null 2>&1; then
        make_alias "$(command -v "$name")" "${alias_list:-}"
    fi
}

install_git() {
    local name="$1" url="$2" mode="$3" command="$4" existing="$5"
    local dir="$TOOLS_DIR/$name" venv launcher

    existing="${existing/\$HOME/$HOME}"

    if [[ ! -d "$dir" ]]; then
        if [[ -n "$existing" && -d "$existing" ]]; then
            echo "    reutilizando: $existing"
            ln -s "$existing" "$dir"
        else
            echo "    clonando: $url"
            git clone --depth 1 "$url" "$dir"
        fi
    else
        echo "    ya existe: $dir"
    fi

    venv="$dir/.venv"
    if [[ ! -x "$venv/bin/python" && -x "$dir/.lib_venv/bin/python" ]]; then
        venv="$dir/.lib_venv"
    fi

    if [[ "$mode" != "none" && ! -x "$venv/bin/python" ]]; then
        echo "    creando entorno virtual"
        python3 -m venv "$venv"
        case "$mode" in
            requirements)
                if [[ -f "$dir/requirements.txt" ]]; then
                    "$venv/bin/pip" install -r "$dir/requirements.txt"
                fi
                ;;
            editable)
                "$venv/bin/pip" install -e "$dir"
                ;;
        esac
    fi

    launcher="$BIN/$name"
    if [[ "$mode" == "none" ]]; then
        cat > "$launcher" <<EOF
#!/usr/bin/env bash
DIR="$dir"
cd "\$DIR" || exit 1
exec $command "\$@"
EOF
    else
        cat > "$launcher" <<EOF
#!/usr/bin/env bash
DIR="$dir"
PY="$venv/bin/python"
cd "\$DIR" || exit 1
exec "\$PY" $command "\$@"
EOF
    fi
    chmod +x "$launcher"
    echo "    lanzador: $launcher"
    make_alias "$launcher" "${alias_list:-}"
}

echo "Instalando herramientas (destino: $BIN)"
while IFS='|' read -r name type source mode command alias_list existing || [[ -n "$name" ]]; do
    [[ -z "$name" || "$name" == \#* ]] && continue
    wanted "$name" || continue
    echo "[$name]"
    if [[ "$type" == "pipx" ]]; then
        install_pipx "$name" "$source"
    elif [[ "$type" == "git" ]]; then
        install_git "$name" "$source" "$mode" "$command" "$existing"
    else
        echo "    ERROR: tipo desconocido '$type'" >&2
    fi
done < "$CONF"

chmod +x "$HERE/osintkit.py"
ln -sf "$HERE/osintkit.py" "$BIN/osint-kit"
echo "[osint-kit] lanzador: $BIN/osint-kit"

echo
echo "Listo. Comprueba con: ./status.sh"
if [[ ":$PATH:" != *":$BIN:"* ]]; then
    echo "Aviso: añade esto a ~/.bashrc y abre una terminal nueva:"
    echo '  export PATH="$HOME/.local/bin:$PATH"'
fi
