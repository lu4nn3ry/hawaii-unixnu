#!/usr/bin/env python3
"""Regera hawaii.adt de forma reproduzivel a partir do boot_b sagrado.

O checkout `out/hawaii/.../tree` do UniXNU e re-materializado por
`unixnu tree`/`unixnu fetch` nas gates 2/4, o que descarta patches locais.
Este script:

1. extrai o DTB de `boot_b.full.bin` em 0x2125840;
2. converte para DTS e injeta `timebase-frequency = <19200000>` em /cpus;
3. recompila o DTB;
4. copia o pacote `unixnu` para um temp dir e aplica o patch versionado em
   `patches/unixnu/devicetree.py` (ignora filhos `cpu-map` como CPUs);
5. roda `make-adt.py` com os parametros hawaii e compara com o artefato.

Uso:
  python3 regen_adt.py [--out CAMINHO]

Sem `--out` imprime os SHA256 de gerado e commitado e sai 0 se iguais.
"""

from __future__ import annotations

import argparse
import hashlib
import importlib.util
import os
import shutil
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent


def detect_work() -> Path:
    candidates = [HERE.parent,
                  Path("/home/luan/unixnu/hawaii-unixnu/.local/work")]
    for candidate in candidates:
        if candidate and (candidate / "adt/hawaii.adt").is_file():
            return candidate
    return HERE.parent


WORK = detect_work()
CORE = Path("/home/luan/unixnu/UniXNU")
PROFILE = CORE / "profiles/os/ipados-17.7.11-21H461/profile.toml"
TREE = CORE / "out/hawaii/ipados-17.7.11-21H461/hawaii/tree"
PATCHED = HERE / "patches/unixnu/devicetree.py"
REFERENCE = WORK / "boot_b.full.bin"
BOARD = WORK / "adt/board-hawaii-dtb.toml"
COMMITTED = WORK / "adt/hawaii.adt"
DTB_OFFSET = 0x2125840
UNIQUE_CHIP_ID = "0x0080423209"
TIMEBASE = 19200000


def normalized(path: Path) -> bytes:
    """ADT com random-seed zerado (campo aleatorio por geracao)."""
    spec = importlib.util.spec_from_file_location(
        "adt_chosen", Path("/home/luan/unixnu/UniXNU/local-tools/adt-chosen.py")
    )
    reader = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(reader)
    blob = bytearray(path.read_bytes())
    # random-seed vive em /chosen
    for name, value, offset in _iter_chosen_props(reader, bytes(blob)):
        if name == "random-seed":
            blob[offset:offset + len(value)] = bytes(len(value))
            break
    return bytes(blob)


def _iter_chosen_props(reader, blob: bytes):
    (root_props, children), _ = reader.read_node(blob, 0)
    for props, _kids in children:
        data = {name: (value, offset) for name, value, offset in props}
        name_prop = data.get("name")
        if name_prop and name_prop[0].rstrip(b"\0") == b"chosen":
            for name, (value, offset) in data.items():
                yield name, value, offset


def sha(path: Path) -> str:
    return hashlib.sha256(normalized(path)).hexdigest()


def _node_block(lines: list[str], header: str) -> tuple[int, int]:
    """Localiza um bloco DTS pelo cabecalho e devolve (inicio, fim)."""
    start = next((i for i, line in enumerate(lines) if line.strip() == header), None)
    if start is None:
        raise SystemExit(f"no DTS node: {header}")
    depth = 0
    for index in range(start, len(lines)):
        depth += lines[index].count("{") - lines[index].count("}")
        if depth == 0 and index > start:
            return start, index
    raise SystemExit(f"unterminated DTS node: {header}")


def inject_hardware_nodes(text: str) -> str:
    """Exporta /arm-io/intc e /arm-io/wdt, os unicos nos hardware que o kernel procura.

    O kernel hawaii contem as strings `/arm-io/intc` e `/arm-io/wdt`; sem esses
    nos o ADT nao tem controlador de interrupcao nem watchdog e o hand-off
    termina em watchdog timeout. O conversor so exporta nos com
    `unixnu,adt-name` e `status` habilitado (nunca `unixnu,cluster-type`).
    """
    lines = text.splitlines(keepends=True)

    start, end = _node_block(lines, "interrupt-controller@10000000 {")
    block = [line for line in lines[start:end + 1]
             if not line.strip().startswith("interrupts =")]
    block[1:1] = ["\t\t\tunixnu,adt-name = \"intc\";\n",
                  "\t\t\tstatus = \"okay\";\n"]
    lines[start:end + 1] = block

    start, end = _node_block(lines, "watchdog@644e0000 {")
    block = [line for line in lines[start:end + 1]
             if not line.strip().startswith(("clocks =", "clock-names ="))]
    block[1:1] = ["\t\t\t\tunixnu,adt-name = \"wdt\";\n",
                  "\t\t\t\tstatus = \"okay\";\n",
                  "\t\t\t\tinterrupt-parent = <0x01>;\n"]
    lines[start:end + 1] = block
    return "".join(lines)


def extract_and_inject(root: Path) -> Path:
    raw = REFERENCE.read_bytes()
    if raw[:8] != b"ANDROID!":
        raise SystemExit("boot_b.full.bin sem magic ANDROID!")
    dtb = raw[DTB_OFFSET:]
    if dtb[:4] != b"\xd0\x0d\xfe\xed":
        raise SystemExit(f"DTB invalido em 0x{DTB_OFFSET:x}: {dtb[:8].hex(' ')}")
    total = struct.unpack_from(">I", dtb, 4)[0]
    original = root / "original.dtb"
    original.write_bytes(dtb[:total])

    dts = root / "hawaii.dts"
    proc = subprocess.run(["dtc", "-I", "dtb", "-O", "dts", str(original), "-o", str(dts)],
                          capture_output=True, text=True, timeout=120)
    if proc.returncode != 0:
        raise SystemExit(f"dtc -I dtb falhou: {proc.stderr.strip()[-800:]}")

    text = dts.read_text()
    if "timebase-frequency" not in text.split("\tcpus {", 1)[1].split("\t};", 1)[0]:
        needle = "\tcpus {\n\t\t#address-cells = <0x02>;"
        if needle not in text:
            raise SystemExit("no /cpus node with #address-cells in DTS")
        text = text.replace(
            needle,
            f"\tcpus {{\n\t\ttimebase-frequency = <0x{TIMEBASE:08x}>;\n\t\t#address-cells = <0x02>;",
            1,
        )
    text = inject_hardware_nodes(text)
    dts.write_text(text)

    fixed = root / "timebase.dtb"
    proc = subprocess.run(["dtc", "-I", "dts", "-O", "dtb", str(dts), "-o", str(fixed)],
                          capture_output=True, text=True, timeout=120)
    if proc.returncode != 0:
        raise SystemExit(f"dtc -I dts falhou: {proc.stderr.strip()[-800:]}")
    return fixed


def generate(out: Path) -> None:
    for source in (PROFILE, TREE / "scripts/make-adt.py", PATCHED, REFERENCE, BOARD):
        if not source.is_file():
            raise SystemExit(f"entrada ausente: {source}")

    with tempfile.TemporaryDirectory(prefix="hawaii-adt-") as tmp:
        root = Path(tmp)
        dtb = extract_and_inject(root)
        shutil.copytree(TREE / "scripts/unixnu", root / "unixnu",
                        ignore=shutil.ignore_patterns("__pycache__"))
        shutil.copy2(PATCHED, root / "unixnu/devicetree.py")
        shutil.copy2(TREE / "scripts/make-adt.py", root / "make-adt.py")

        env = dict(os.environ)
        env["PYTHONPATH"] = str(root)
        out.parent.mkdir(parents=True, exist_ok=True)
        proc = subprocess.run(
            [sys.executable, str(root / "make-adt.py"),
             "--dtb", str(dtb), "--os-profile", str(PROFILE),
             "--board", str(BOARD), "--unique-chip-id", UNIQUE_CHIP_ID,
             "--output", str(out)],
            capture_output=True, text=True, env=env, timeout=180,
        )
        if proc.returncode != 0:
            raise SystemExit(f"make-adt falhou: {(proc.stdout + proc.stderr).strip()[-1200:]}")
        print(proc.stdout.strip())


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--out", type=Path, help="gravar ADT gerado neste caminho")
    args = ap.parse_args()

    if args.out:
        generate(args.out.resolve())
        return 0

    with tempfile.TemporaryDirectory(prefix="hawaii-adt-check-") as tmp:
        candidate = Path(tmp) / "hawaii.adt"
        generate(candidate)
        generated, committed = sha(candidate), sha(COMMITTED)
        print(f"generated {generated}")
        print(f"committed {committed}")
        return 0 if generated == committed else 1


if __name__ == "__main__":
    sys.exit(main())
