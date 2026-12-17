#!/usr/bin/env python3
"""Integrador CLI de herramientas OSINT (version portable).

Llama a los comandos instalados por install.sh, no a rutas fijas.
Pyphisher queda fuera deliberadamente.
"""
from __future__ import annotations

import argparse
import datetime as dt
import re
import shlex
import shutil
import subprocess
import sys
from pathlib import Path

REPORTS = Path.home() / "reports" / "osint-kit"

TOOLS = {
    "maigret": {"cmd": "maigret", "desc": "Busca un usuario en sitios publicos"},
    "user-scanner": {"cmd": "user-scanner", "desc": "Escanea usuarios y correos en plataformas"},
    "Mr.Holmes": {"cmd": "mr-holmes", "desc": "Suite OSINT interactiva (menu por terminal)"},
    "Argus": {"cmd": "argus", "desc": "Recon de red y web interactivo (menu por terminal)"},
}

EJEMPLOS = """ejemplos:
  osint-kit list
  osint-kit doctor
  osint-kit maigret johndoe
  osint-kit maigret user1 user2 --extra='--timeout 20'
  osint-kit scanner johndoe
  osint-kit scanner johndoe@gmail.com --email --format json
  osint-kit scan johndoe
  osint-kit holmes
  osint-kit argus

Nota: Pyphisher NO esta incluido (paginas de phishing / robo de credenciales).
"""


def banner() -> None:
    print("=" * 62, flush=True)
    print("  OSINT KIT  |  maigret - user-scanner - Mr.Holmes - Argus", flush=True)
    print("=" * 62, flush=True)


def tool_ready(name: str) -> bool:
    return shutil.which(TOOLS[name]["cmd"]) is not None


def run_tool(name: str, args: list[str]) -> int:
    cmd = [TOOLS[name]["cmd"]] + args
    print(f"\n[{name}] $ {' '.join(shlex.quote(c) for c in cmd)}", flush=True)
    try:
        return subprocess.run(cmd).returncode
    except FileNotFoundError:
        print(f"ERROR: no se encontro '{TOOLS[name]['cmd']}' en PATH", file=sys.stderr)
        return 127
    except KeyboardInterrupt:
        print("\nInterrumpido por el usuario.")
        return 130


def make_dir(reports_dir: str, label: str) -> Path:
    stamp = dt.datetime.now().strftime("%Y%m%d_%H%M%S")
    safe = re.sub(r"[^A-Za-z0-9_.-]+", "_", label)[:60].strip("_") or "target"
    folder = Path(reports_dir) / f"{stamp}_{safe}"
    folder.mkdir(parents=True, exist_ok=True)
    return folder


def extra_args(raw: str) -> list[str]:
    return shlex.split(raw) if raw.strip() else []


def cmd_list(_: argparse.Namespace) -> int:
    print("\nHerramientas integradas:\n")
    for name, info in TOOLS.items():
        estado = "OK" if tool_ready(name) else "FALTA"
        print(f"  [{estado:5}] {name:14} - {info['desc']}")
        print(f"             comando: {info['cmd']}")
    print("\nExcluida a proposito: Pyphisher (paginas de phishing / robo de credenciales).")
    return 0


def cmd_maigret(args: argparse.Namespace) -> int:
    folder = make_dir(args.reports_dir, "_".join(args.usernames))
    params = list(args.usernames)
    params += ["--folderoutput", str(folder), "--no-color", "--no-progressbar",
               "-T", "-H", "-J", "simple"]
    params += extra_args(args.extra)
    rc = run_tool("maigret", params)
    print(f"\nReportes en: {folder}")
    return rc


def cmd_scanner(args: argparse.Namespace) -> int:
    folder = make_dir(args.reports_dir, args.identifier)
    flag = "-e" if args.email else "-u"
    out = folder / f"user-scanner.{args.format}"
    params = [flag, args.identifier, "-f", args.format, "-o", str(out)]
    params += extra_args(args.extra)
    rc = run_tool("user-scanner", params)
    print(f"\nReporte en: {out}")
    return rc


def cmd_holmes(_: argparse.Namespace) -> int:
    print("\nMr.Holmes abre un menu interactivo. Escribe 15 para salir.")
    return run_tool("Mr.Holmes", [])


def cmd_argus(_: argparse.Namespace) -> int:
    print("\nArgus abre un menu interactivo. Escribe 'exit' para salir.")
    return run_tool("Argus", [])


def cmd_scan(args: argparse.Namespace) -> int:
    folder = make_dir(args.reports_dir, args.identifier)
    resultados: list[str] = []

    m_params = [args.identifier, "--folderoutput", str(folder / "maigret"),
                "--no-color", "--no-progressbar", "-T", "-H", "-J", "simple"]
    m_params += extra_args(args.extra)
    rc_maigret = run_tool("maigret", m_params)
    resultados.append(f"maigret: codigo {rc_maigret}")

    s_params = ["-u", args.identifier, "-f", "json", "-o", str(folder / "user-scanner.json")]
    rc_scanner = run_tool("user-scanner", s_params)
    resultados.append(f"user-scanner: codigo {rc_scanner}")

    resumen = folder / "resumen.txt"
    resumen.write_text(
        "OSINT Kit - ejecucion combinada\n"
        f"Fecha: {dt.datetime.now().isoformat(timespec='seconds')}\n"
        f"Objetivo: {args.identifier}\n\n" + "\n".join(resultados) + "\n",
        encoding="utf-8",
    )
    print(f"\nReportes en: {folder}")
    print(resumen.read_text(encoding="utf-8"))
    return rc_maigret or rc_scanner


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="osint-kit",
        description="Integrador de herramientas OSINT (sin Pyphisher).",
        epilog=EJEMPLOS,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    )
    common = argparse.ArgumentParser(add_help=False)
    common.add_argument("--reports-dir", default=str(REPORTS),
                        help=f"carpeta base de reportes (por defecto {REPORTS})")
    common.add_argument("--extra", default="",
                        help="argumentos extra para la herramienta, entre comillas")

    sub = parser.add_subparsers(dest="command", required=True)

    sub.add_parser("list", help="listar herramientas y estado").set_defaults(func=cmd_list)
    sub.add_parser("doctor", help="igual que list, para comprobar instalacion").set_defaults(func=cmd_list)

    p_maigret = sub.add_parser("maigret", parents=[common], help="buscar usuarios con maigret")
    p_maigret.add_argument("usernames", nargs="+", help="uno o mas nombres de usuario")
    p_maigret.set_defaults(func=cmd_maigret)

    p_scanner = sub.add_parser("scanner", parents=[common], help="buscar usuario o correo")
    p_scanner.add_argument("identifier", help="nombre de usuario o correo")
    p_scanner.add_argument("--email", action="store_true", help="tratar el valor como correo")
    p_scanner.add_argument("-f", "--format", choices=["csv", "json", "pdf"], default="json")
    p_scanner.set_defaults(func=cmd_scanner)

    p_scan = sub.add_parser("scan", parents=[common], help="maigret + user-scanner en secuencia")
    p_scan.add_argument("identifier", help="nombre de usuario")
    p_scan.set_defaults(func=cmd_scan)

    sub.add_parser("holmes", help="abrir Mr.Holmes (interactivo)").set_defaults(func=cmd_holmes)
    sub.add_parser("argus", help="abrir Argus (interactivo)").set_defaults(func=cmd_argus)
    return parser


def main() -> int:
    args = build_parser().parse_args()
    banner()
    return args.func(args)


if __name__ == "__main__":
    raise SystemExit(main())
