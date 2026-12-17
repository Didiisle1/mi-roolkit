# Mi Roolkit

Colección portable de herramientas para usar desde la terminal **por su nombre**.

📖 Manual completo de uso: [MANUAL.md](MANUAL.md)

## Cómo funciona

Este repo no guarda el código de las herramientas (son proyectos de terceros con
sus propias licencias). Guarda:

- `tools.conf` — inventario: nombre, origen, forma de instalar y lanzador.
- `install.sh` — instala lo que falta y crea los comandos en `~/.local/bin`.
- `status.sh` — comprueba qué comandos están disponibles.
- `osintkit.py` — integrador que lanza varias a la vez.

Así el repo pesa pocos KB y en cada máquina se descargan las fuentes originales.

## Incluidas

| Comando | Herramienta | Origen |
|---|---|---|
| `maigret` | maigret | pipx |
| `user-scanner` | user-scanner | pipx |
| `holehe` | holehe | pipx |
| `sherlock` | sherlock | pipx |
| `dnsrecon` | dnsrecon | pipx |
| `mr-holmes` (alias `mr.holmes`, `mrholmes`) | Mr.Holmes | GitHub |
| `argus` | Argus | GitHub |
| `theHarvester` (alias `theharvester`) | theHarvester | GitHub |
| `spiderfoot` | spiderfoot | GitHub |
| `airgeddon` | airgeddon | GitHub |
| `osint-kit` | integrador de este repo | archivo local |

**No incluida:** Pyphisher. Genera páginas de suplantación de login para
capturar credenciales; se dejó fuera deliberadamente.

## Instalación en una máquina nueva

```bash
git clone https://github.com/TU_USUARIO/mi-roolkit.git ~/Herramientas/mi-roolkit
cd ~/Herramientas/mi-roolkit
chmod +x *.sh osintkit.py
./install.sh
./status.sh
```

Si los comandos no se encuentran, añade al `~/.bashrc` y abre una terminal nueva:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

Instalar solo algunas:

```bash
./install.sh maigret holehe
```

## Uso

```bash
maigret johndoe
user-scanner -u johndoe
holehe correo@ejemplo.com
sherlock johndoe
dnsrecon -d ejemplo.com
mr-holmes                 # menú interactivo (15 = salir)
argus                     # menú interactivo (exit = salir)
theHarvester -d ejemplo.com -l 100 -b all
spiderfoot                 # interfaz web en 127.0.0.1:5001
airgeddon                 # revisa sus dependencias antes de usar

osint-kit list
osint-kit maigret johndoe
osint-kit scan johndoe
```

Los lanzadores de las herramientas con menú interactivo entran automáticamente
en su carpeta y usan su entorno virtual, así que funcionan desde cualquier
directorio.

## Limpieza segura

`./clean.sh` muestra qué cachés se pueden limpiar (dry-run). Con
`./clean.sh --apply` las elimina. Nunca toca las herramientas, venvs, repos,
wordlists ni credenciales. Añade `--browser` para limpiar la caché de Firefox
solo si está cerrado.

## Optimización y sudo limitado

`./optimizar.sh` muestra discos, procesos, servicios de inicio y
recomendaciones. **No desactiva ni borra nada**.

Para permitir la limpieza del sistema sin compartir contraseñas, instala una
regla de sudo **solo para dos comandos concretos**:

```bash
echo 'didiisle1 ALL=(root) NOPASSWD: /usr/bin/pacman -Sc --noconfirm, /usr/bin/pacman -Scc, /usr/bin/journalctl --vacuum-time=7d' | sudo tee /etc/sudoers.d/mi-roolkit >/dev/null
sudo chmod 440 /etc/sudoers.d/mi-roolkit
sudo visudo -cf /etc/sudoers.d/mi-roolkit
```

Después puedes usar:

```bash
./optimizar.sh --clean             # caché antigua + logs
./optimizar.sh --clean --scc       # borrar TODA la caché de paquetes (~3 GB)
```

`--scc` es más agresivo: después tendrás que volver a descargar los paquetes
si necesitas reinstalarlos o revertir una versión.

Si prefieres no instalar la regla, ejecuta tú los dos comandos con `sudo`.
**Nunca compartas tu contraseña de sudo en el chat.**

## Actualizar

```bash
cd ~/Herramientas/mi-roolkit
git pull
./install.sh                       # no reinstala lo que ya existe
```

Para actualizar el código de una herramienta concreta:

```bash
git -C ~/.local/share/mi-toolkit/tools/<nombre> pull
```

## Actualizar el sistema (CachyOS / Arch)

`apt` no existe en este sistema; se usa `pacman`. El script `actualizar.sh`
actualiza el sistema (te pedirá tu contraseña de sudo), lista los archivos
`.pacnew` generados y verifica que los 11 comandos sigan funcionando:

```bash
cd ~/Herramientas/mi-roolkit
./actualizar.sh              # sudo pacman -Syu + verificación
./actualizar.sh --clean      # además limpia la caché de paquetes al terminar
```

No uses `apt`: es de Debian/Ubuntu. Si hay actualización del kernel, reinicia
cuando puedas con `reboot`.

## Subir a GitHub

El repo ya está inicializado localmente. Configura tu identidad y sube:

```bash
cd ~/Herramientas/mi-roolkit
git config user.name "Tu nombre"
git config user.email "tu@correo.com"
git add .
git commit -m "Mi toolkit"
git remote add origin git@github.com:TU_USUARIO/mi-roolkit.git
git push -u origin main
```

Con GitHub CLI:

```bash
gh repo create mi-roolkit --private --source=. --remote=origin --push
```

Elige `--public` si quieres que sea público. El `.gitignore` evita subir
credenciales, entornos virtuales y resultados.

## Aviso

Usa estas herramientas solo sobre tus propios sistemas u objetivos con
autorización explícita, y respeta los términos de cada servicio.
