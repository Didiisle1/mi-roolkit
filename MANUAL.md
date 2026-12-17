# Manual de Mi Roolkit

Todos los comandos funcionan **desde cualquier carpeta** porque los lanzadores
están en `~/.local/bin`. Si no se encuentran, añade al `~/.bashrc`:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

Comprueba qué está disponible con:

```bash
./status.sh
```

---

## Tabla rápida

| Comando |Qué hace | Inicio típico |
|---|---|---|
| `maigret` | Usuarios en sitios públicos | `maigret johndoe` |
| `user-scanner` | Usuarios y correos en plataformas | `user-scanner -u johndoe` |
| `holehe` | Correos registrados en servicios | `holehe correo@ejemplo.com` |
| `sherlock` | Usuarios en redes sociales | `sherlock johndoe` |
| `dnsrecon` | Enumeración DNS de un dominio | `dnsrecon -d ejemplo.com` |
| `theHarvester` | Correos, subdominios, IPs y URLs | `theHarvester -d ejemplo.com -l 100 -b all` |
| `spiderfoot` | OSINT automatizado (web/CLI) | `spiderfoot` |
| `mr-holmes` | Suite OSINT interactiva | `mr-holmes` |
| `argus` | Recon de red/web interactivo | `argus` |
| `airgeddon` | Auditoría de redes Wi-Fi | `sudo airgeddon` |
| `osint-kit` | Integrador de varios comandos | `osint-kit list` |

---

## 1. maigret

Busca un nombre de usuario en cientos de sitios.

```bash
maigret johndoe                         # búsqueda básica
maigret user1 user2                     # varios usuarios
maigret johndoe --top-sites 10 --timeout 10
maigret johndoe -T -H -J simple --folderoutput ~/reports/maigret
```

Opciones útiles: `--top-sites N` (limita sitios), `-T` (TXT), `-H` (HTML),
`-J simple` (JSON), `--folderoutput RUTA`, `--site NOMBRE`.
Ver todo: `maigret --help`.

## 2. user-scanner

Busca usuarios o correos en plataformas, con metadatos del perfil.

```bash
user-scanner -u johndoe                 # usuario
user-scanner -e johndoe@gmail.com       # correo
user-scanner -u johndoe -m github       # un módulo concreto
user-scanner -u johndoe -f json -o resultado.json
user-scanner -u johndoe --cross-scan    # pivota desde los hallazgos
user-scanner -lu                        # listar módulos de usuario
user-scanner -le                        # listar módulos de correo
```

Formatos de salida: `-f csv|json|pdf`. Ver todo: `user-scanner --help`.

## 3. holehe

Comprueba en qué servicios está registrado un correo.

```bash
holehe correo@ejemplo.com
holehe correo1@ejemplo.com correo2@ejemplo.com
holehe correo@ejemplo.com --only-used   # solo servicios donde existe
```

Ver todo: `holehe --help`.

## 4. sherlock

Busca un usuario en redes sociales.

```bash
sherlock johndoe
sherlock johndoe --print-found          # solo perfiles encontrados
sherlock johndoe --json resultado.json
sherlock johndoe --timeout 10
```

Ver todo: `sherlock --help`.

## 5. dnsrecon

Enumeración DNS: subdominios, registros, transferencias de zona, whois.

```bash
dnsrecon -d ejemplo.com                 # enumeración estándar
dnsrecon -d ejemplo.com -j resultado.json
dnsrecon -d ejemplo.com -D wordlist.txt
dnsrecon -d ejemplo.com -a              # intentar AXFR
dnsrecon -d ejemplo.com -b              # enumeración con Bing
dnsrecon -r 192.168.1.1-192.168.1.254   # DNS inverso
```

Ver todo: `dnsrecon --help`.

## 6. theHarvester

Recoge correos, subdominios, IPs, URLs y personas desde fuentes públicas.

```bash
theHarvester -d ejemplo.com -l 100 -b all
theHarvester -d ejemplo.com -l 100 -b all -f resultado
theHarvester -d ejemplo.com -b subdomains,emails
theHarvester -d ejemplo.com -c          # DNS brute force
```

También disponible como `theharvester` (minúsculas). Ver todo:
`theHarvester --help`.

## 7. spiderfoot

Sin argumentos abre la interfaz web en `http://127.0.0.1:5001`.

```bash
spiderfoot                              # interfaz web
spiderfoot -s ejemplo.com -t footprint -o tab
spiderfoot -s ejemplo.com -u passive -o json
spiderfoot -M                           # listar módulos
```

En la web creas una nueva scan con el objetivo y eliges los módulos.
Ver todo: `spiderfoot --help`.

## 8. Mr. Holmes

Menú interactivo. Se abre dentro de su carpeta con su entorno virtual.

```bash
mr-holmes
# alias: mr.holmes, mrholmes
```

Dentro verás opciones numeradas:

- `1` SOCIAL-ACCOUNT-OSINT
- `2` PHONE-NUMBER-OSINT
- `3` DOMAIN/IP-OSINT
- `9` DORKS-GENERATOR
- `10` PEOPLE-OSINT
- `15` SALIR

Escribe el número y pulsa Enter; sigue las preguntas del menú.

## 9. Argus

Menú interactivo de reconocimiento de red y web (134 módulos).

```bash
argus
```

Escribe `help` dentro para ver los comandos y `exit` para salir.
Incluye WHOIS, DNS, puertos, búsqueda de directorios, cabeceras HTTP,
consultas a Certificate Transparency, etc.

## 10. airgeddon

Auditoría de redes Wi-Fi. Requiere una tarjeta compatible y permisos de root.

```bash
sudo airgeddon
```

Menú interactivo: elige modo (Monitor, audit, etc.) y sigue las opciones.
**Úsalo solo en redes propias o con autorización explícita.**

## 11. osint-kit (integrador)

Lanza varias herramientas desde un único comando.

```bash
osint-kit list                          # estado de las herramientas
osint-kit doctor                        # lo mismo, para verificar
osint-kit maigret johndoe
osint-kit maigret user1 user2 --extra='--top-sites 10'
osint-kit scanner johndoe
osint-kit scanner johndoe@gmail.com --email -f json
osint-kit scan johndoe                  # maigret + user-scanner + resumen.txt
osint-kit holmes                        # abre Mr.Holmes
osint-kit argus                         # abre Argus
```

Los reportes van a `~/reports/osint-kit/<fecha>_<objetivo>/`.
Para pasar opciones con guion usa `--extra='...'` con el signo `=`.

---

## Actualizar

```bash
cd ~/Herramientas/mi-roolkit
git pull
./install.sh
```

Si quieres actualizar el código de una herramienta:

```bash
git -C ~/.local/share/mi-roolkit/tools/<nombre> pull
```

## Aviso

Estas herramientas son para uso educativo y con autorización. No las uses
contra sistemas o personas sin permiso, y respeta los términos de cada servicio.
