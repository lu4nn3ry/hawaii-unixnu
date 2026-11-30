#!/usr/bin/env python3
"""Verified boot cycle for the Moto E32 (hawaii / UMS9230) port.

The guide's rule is "capture logs and automate boot tests": one image, one
change, one cycle, one evidence directory. This script performs the whole loop
-- backup, write, one-try slot marker, reboot, log capture, stage
classification -- so bring-up never depends on the operator reporting a screen
colour or pasting a log.

All device-specific values (USB id, host paths, reference hashes, partition
names) come from a JSON config selected with --config or HAWAII_CYCLE_CONFIG.
Nothing board-local is hard-coded here.

Usage:
  hawaii-cycle.py --config /path/to/config.json --image boot.img \
      --change "disable HOLD"
  hawaii-cycle.py --config /path/to/config.json --no-flash \
      --change "classify current state"
"""

from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import json
import os
import pathlib
import re
import struct
import subprocess
import sys
import time
import zlib

# Validated on hawaii: the slot selector lives in these two little-endian
# uint16 fields of misc, not in the ASCII command or the 0x800 string.
CMD_OFF, CMD_LEN = 0x00, 32
SLOT_OFF = 0x800
SLOT_A_OFF, SLOT_B_OFF = 0x80C, 0x80E
CRC_OFF, CRC_LEN = 0x81C, 28
SLOT_A_ONETRY = (0x001F, 0x009E)  # A prio 15/tries 1, B prio 14/success 1

REQUIRED = (
    "adb", "device", "root_bin", "artifacts", "remote_dir", "boot_part",
    "fallback_part", "misc_part", "uboot_log_part", "fallback_sha256",
    "misc_base",
)

MARKERS = (
    ("selector_a", "ANDROID: Booting slot_a"),
    ("selector_b", "ANDROID: Booting slot_b"),
    ("fastboot_mode", "enter boot mode 4"),
    ("allow_error", "allow_verification_error is 1"),
    ("avb_ok", "avb slot verify OK!"),
    ("avb_key_mismatch", "Public key used to sign data does not match"),
    ("root_of_trust", "set_root_of_trust succeeded."),
    ("vboot_key", "sprd_get_vboot_key"),
    ("abort", "Synchronous Abort"),
    ("abort_elr", "ELR:"),
    ("abort_lr", "LR:"),
    ("watchdog", "cm4_watchdog_timeout"),
    ("normal_reset", "reset_mode: (2)"),
    ("unixnu", "UNIXNU:"),
    ("darwinboot", "DARWINBOOT:"),
    ("udf", "UDF #"),
    ("boot_reject", "Android boot failed, error -22"),
    ("download", "do_download:enter"),
    ("key_setup", "sprd_get_vboot_key"),
    ("cert_key", "cert_key"),
    ("imgversion", "sprd_get_all_imgversion"),
    ("rpmb", "rpmb read blk"),
    ("img_ver", "vboot_ver_info->img_ver["),
    ("scsi_error", "SCSI Command error, sense data=0x6"),
    ("vboot_a0_6", "uboot_vboot_verify_img() return error:param->a0=6"),
    ("postload", "uboot postload"),
    ("enter_normal", "enter mode normal"),
    ("dtb_error", "image is not a fdt"),
    ("dtb_load", "load dt error"),
)


class CycleError(RuntimeError):
    pass


def sha256_file(path: pathlib.Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def load_config(path: pathlib.Path) -> dict:
    cfg = json.loads(path.read_text(encoding="utf-8"))
    missing = [k for k in REQUIRED if not cfg.get(k)]
    if missing:
        raise CycleError("config incompleta: " + ", ".join(missing))
    cfg["artifacts"] = pathlib.Path(cfg["artifacts"]).expanduser()
    cfg["misc_base"] = pathlib.Path(cfg["misc_base"]).expanduser()
    cfg["artifacts"].mkdir(parents=True, exist_ok=True)
    cfg["timeout"] = int(cfg.get("timeout", 90))
    cfg["remote_dir"] = cfg["remote_dir"].rstrip("/")
    return cfg


class Device:
    def __init__(self, cfg: dict, log):
        self.cfg = cfg
        self.adb = str(cfg["adb"])
        self.serial = str(cfg["device"])
        self.log = log

    def run(self, *args: str, check: bool = True, timeout: int = 120) -> str:
        cmd = [self.adb, "-s", self.serial, *args]
        self.log(f"$ {' '.join(cmd)}")
        try:
            p = subprocess.run(cmd, capture_output=True, text=True,
                               timeout=timeout)
        except subprocess.TimeoutExpired as exc:
            raise CycleError(f"adb timeout: {' '.join(args)}") from exc
        out = p.stdout + p.stderr
        if out:
            self.log(out.rstrip())
        self.last_returncode = p.returncode
        if check and p.returncode != 0:
            raise CycleError(f"adb falhou ({p.returncode}): {' '.join(args)}")
        return out

    def shell(self, script: str, check: bool = True, rooted: bool = True) -> str:
        # mali_kroot is process-local: every adb shell must root itself again.
        # The exploit is also flaky for a few seconds after boot_completed.
        if rooted and self.cfg["root_bin"] not in script:
            script = f"{self.cfg['root_bin']} >/dev/null 2>&1; {script}"
        for attempt in range(3):
            out = self.run("shell", script, check=False)
            if self.last_returncode == 0:
                return out
            if attempt < 2:
                time.sleep(1)
        if check:
            raise CycleError(f"adb shell falhou 3x: {script}")
        return out

    def wait_online(self, timeout: int) -> bool:
        deadline = time.monotonic() + timeout
        while time.monotonic() < deadline:
            out = self.run("devices", check=False)
            for line in out.splitlines():
                parts = line.split()
                if len(parts) >= 2 and parts[0] == self.serial and parts[1] == "device":
                    return True
            time.sleep(1)
        return False

    def wait_android(self, timeout: int) -> bool:
        deadline = time.monotonic() + timeout
        while time.monotonic() < deadline:
            out = self.shell("getprop sys.boot_completed", check=False,
                             rooted=False).strip()
            if out == "1":
                return True
            time.sleep(2)
        return False

    def pull(self, remote: str, local: pathlib.Path) -> None:
        local.parent.mkdir(parents=True, exist_ok=True)
        self.run("pull", remote, str(local))

    def push(self, local: pathlib.Path, remote: str) -> None:
        self.run("push", str(local), remote)

    def sha_device(self, part: str) -> str:
        out = self.shell(f"sha256sum {part}").split()
        return out[0] if out else ""

    def sha_device_prefix(self, part: str, blocks: int) -> str:
        # The partition is larger than the image; compare only what was written.
        out = self.shell(
            f"dd if={part} bs=4096 count={blocks} status=none | sha256sum"
        ).split()
        return out[0] if out else ""

    def root_check(self) -> int:
        for attempt in range(3):
            out = self.shell("id -u").strip()
            m = re.search(r"uid=(\d+)\(root\)|^(\d+)$", out, re.M)
            if m:
                uid = int(m.group(1) or m.group(2))
                if uid == 0:
                    return uid
            if attempt < 2:
                time.sleep(1)
        raise CycleError(f"root nao obtido: {out!r}")

    def dd_to_remote(self, src: str, remote: str, count: int | None = None) -> None:
        n = f" count={count}" if count else ""
        self.shell(
            f"dd if={src} of={remote} bs=4096{n} conv=notrunc,fsync"
        )

    def dd_from_remote(self, remote: str, dst: str) -> None:
        self.shell(
            f"dd if={remote} of={dst} bs=4096 conv=notrunc,fsync 2>/dev/null"
        )


def describe_misc(path: pathlib.Path) -> dict:
    d = path.read_bytes()
    cmd = bytes(d[CMD_OFF:CMD_OFF + CMD_LEN]).split(b"\0", 1)[0]
    return {
        "path": str(path),
        "sha256": sha256_file(path),
        "command": cmd.decode("ascii", "replace"),
        "slot": bytes(d[SLOT_OFF:SLOT_OFF + 2]).decode("ascii", "replace"),
        "a": f"0x{struct.unpack_from('<H', d, SLOT_A_OFF)[0]:04x}",
        "b": f"0x{struct.unpack_from('<H', d, SLOT_B_OFF)[0]:04x}",
        "crc": f"0x{struct.unpack_from('<I', d, CRC_OFF)[0]:08x}",
    }


def build_misc(base: pathlib.Path, out: pathlib.Path) -> dict:
    d = bytearray(base.read_bytes())
    d[CMD_OFF:CMD_OFF + CMD_LEN] = bytes(CMD_LEN)
    d[SLOT_OFF:SLOT_OFF + 2] = b"_a"
    d[SLOT_A_OFF:SLOT_A_OFF + 2] = struct.pack("<H", SLOT_A_ONETRY[0])
    d[SLOT_B_OFF:SLOT_B_OFF + 2] = struct.pack("<H", SLOT_A_ONETRY[1])
    d[CRC_OFF:CRC_OFF + 4] = struct.pack(
        "<I", zlib.crc32(d[SLOT_OFF:SLOT_OFF + CRC_LEN]) & 0xFFFFFFFF
    )
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(d)
    cmd = bytes(d[CMD_OFF:CMD_OFF + CMD_LEN]).split(b"\0", 1)[0]
    return {
        "path": str(out),
        "sha256": sha256_file(out),
        "command": cmd.decode("ascii", "replace"),
        "slot": bytes(d[SLOT_OFF:SLOT_OFF + 2]).decode("ascii", "replace"),
        "crc": f"0x{struct.unpack('<I', d[CRC_OFF:CRC_OFF+4])[0]:08x}",
    }


LOG_SLOT_SIZE = 0x40000  # 4 MiB uboot_log holds 16 independent 256 KiB slots


def session_lines(data: bytes, now: dt.datetime | None = None
                  ) -> tuple[list[str], int, int, bool]:
    """Select the newest real boot session that tried slot A.

    `uboot_log` holds 16 independent 256 KiB slots. Physical order is not
    chronological. `bootup init log success on N times` is the boot generation
    and increases with every start. Use the newest A generation that has its
    paired B fallback; stale sessions (old dates/generations) are ignored.
    """
    now = now or dt.datetime.now()
    slots = []
    for index in range(0, len(data), LOG_SLOT_SIZE):
        chunk = data[index:index + LOG_SLOT_SIZE]
        lines = [m.group().decode("ascii", "replace")
                 for m in re.finditer(rb"[ -~]{4,}", chunk)]
        gens = [int(m.group(1)) for m in
                re.finditer(rb"bootup init log success on (\d+) times", chunk)]
        stamps = [dt.datetime.strptime(m.group(1).decode(), "%Y.%m.%d_%H:%M:%S")
                  for m in re.finditer(
                      rb"time is (\d{4}\.\d{2}\.\d{2}_\d{2}:\d{2}:\d{2})",
                      chunk)]
        # A boot can be retried after a failed attempt; the newest A slot is
        # sometimes a truncated retry. Rank the informative marker set first,
        # then generation, so the boot that actually reached AVB/kernel wins.
        advanced = sum(marker in chunk for marker in (
            b"avb slot verify OK!", b"set_root_of_trust succeeded.",
            b"uboot_vboot_verify_img() return error", b"Synchronous Abort",
            b"cm4_watchdog_timeout", b"UNIXNU:", b"DARWINBOOT:",
        ))
        slots.append({
            "index": index // LOG_SLOT_SIZE,
            "lines": lines,
            "generation": max(gens) if gens else -1,
            "stamp": max(stamps) if stamps else None,
            "advanced": advanced,
            "a": b"ANDROID: Booting slot_a" in chunk,
            "b": b"ANDROID: Booting slot_b" in chunk,
            # A fastboot-only A session is a selector trap (bootonce in misc),
            # not a boot of the test image. Keep it as a fallback candidate,
            # but prefer a real vboot attempt in the same generation window.
            "fastboot_only": (
                b"enter boot mode 4" in chunk
                and not any(m in chunk for m in (
                    b"sprd_get_vboot_key", b"cert_key",
                    b"sprd_get_all_imgversion", b"img_ver[",
                    b"avb slot verify OK!", b"set_root_of_trust succeeded.",
                    b"Synchronous Abort", b"UNIXNU:", b"DARWINBOOT:",
                ))
            ),
        })
    tried_a = [s for s in slots if s["a"]]
    # A one-try A boot is followed by B; the pair's age is proven by its RTC
    # stamp and by the generation being close to the newest slot in the ring.
    freshest = max((s["stamp"] for s in slots if s["stamp"]), default=None)
    newest_gen = max(s["generation"] for s in slots)
    candidates = [s for s in tried_a
                  if s["generation"] >= newest_gen - 2
                  and (freshest is None or s["stamp"] is None
                       or (freshest - s["stamp"]).total_seconds() < 86400)]
    # The ring mixes boots from several cycles. An older boot that reached AVB
    # must never outrank the newest A boot: its markers are not evidence of the
    # cycle being classified. Generation is the primary key; `advanced` only
    # breaks ties inside the same generation (retry of the same attempt).
    vboot = [s for s in candidates if not s["fastboot_only"]]
    chosen = max(vboot or candidates or tried_a or slots,
                 key=lambda s: (s["generation"], s["advanced"], s["index"]))
    return chosen["lines"], chosen["index"], chosen["generation"], chosen["a"]


def classify(lines: list[str], fallback_seen: bool) -> dict:
    """Return the stage reached and the single next action, based on evidence."""
    tail = lines
    hits = []
    for name, needle in MARKERS:
        for i, line in enumerate(tail):
            if needle in line:
                hits.append((i, name, line.strip()))
    hits.sort()
    last = {name: line for _, name, line in hits}
    elr = ""
    for line in tail:
        if "ELR:" in line:
            elr = line.strip()

    stage = "unknown"
    action = "Instrumente o proximo estagio e rode outro ciclo."
    # Open Mapple #143 / our SHIM-ADR-FIX cycle: `fastboot ... OKAY` and even
    # `ANDROID: Booting slot_a` do not prove that vboot ran. With
    # `bootonce-bootloader` in misc the cboot enters fastboot right after the
    # selector, so none of the key/AVB/shim markers can exist. Classify that
    # as a selftest trap, not as an RPMB stop.
    vboot_markers = ("key_setup", "cert_key", "imgversion", "img_ver",
                     "avb_ok", "root_of_trust", "abort", "abort_elr",
                     "unixnu", "darwinboot", "watchdog", "postload",
                     "enter_normal")
    if "fastboot_mode" in last and not any(k in last for k in vboot_markers):
        stage = "fastboot_stall"
        action = ("O cboot entrou em fastboot (`enter boot mode 4`) antes do "
                  "vboot: nao e parada de RPMB, AVB ou BootShim. O comando "
                  "ASCII em misc[0x00] ainda e `bootonce-bootloader` (ou o "
                  "aparelho ficou em bootonce). Regravar misc com comando "
                  "vazio, A=0x009f/B=0x009e, CRC valido e reiniciar por "
                  "`adb reboot`, nao `adb reboot bootloader`.")
    elif "dtb_error" in last or "dtb_load" in last:
        stage = "dtb"
        action = ("Bootloader aceitou AVB/root-of-trust, mas falhou em "
                  "load_fixup_dt_img(): o DTB do boot.img nao e um FDT para o "
                  "cboot. Conferir dtb_size, offset e alinhamento do cabecalho; "
                  "preservar o layout exato do boot_b. O abort seguinte e "
                  "consequencia, nao SEC/FV.")
    elif "abort" in last or "abort_elr" in last:
        stage = "sec_fv"
        action = ("Corrija SEC/FV e o handoff de HOB; nao mexa em AVB. "
                  "ELR em 0x8080xxxx indica o SEC/FD.")
    elif "watchdog" in last:
        stage = "watchdog"
        action = ("Desarme watchdog@644e0000 antes do primeiro paint ou "
                  "verifique se o payload volta a habilita-lo.")
    elif "darwinboot" in last:
        stage = "darwinboot"
        action = "DarwinBoot alcancado: seguir para boot arguments e kernel."
    elif "unixnu" in last:
        stage = "payload"
        action = "Payload iniciado: verificar menu/boot entry e DarwinBoot."
    elif "postload" in last or "enter_normal" in last:
        stage = "kernel"
        action = ("Bootloader terminou (uboot postload / enter mode normal) e "
                  "passou ao kernel, sem ADB nem marcador UNIXNU. Investigar "
                  "kernel/DTB/initramfs e ler pstore.")
    elif "boot_reject" in last:
        stage = "avb_reject"
        action = ("cboot rejeitou a imagem antes de entrar no shim. Conferir "
                  "estado real de unlock/AVB e assinatura; nao culpar o SEC.")
    elif "avb_ok" in last or "root_of_trust" in last:
        stage = "firmware"
        action = ("Bootloader aceitou a imagem; instrumentar SEC/DXE para o "
                  "primeiro marcador persistente.")
    elif "vboot_a0_6" in last:
        stage = "avb_metadata"
        action = ("Secure world devolveu a0=6 (ERROR_INVALID_METADATA): imagem "
                  "sem vbmeta/footer AVB valido. Assinar boot com "
                  "SHA256_RSA4096, rollback 2 e salt stock; nao mexer em "
                  "header/sechdr.")
    elif "imgversion" in last or ("rpmb" in last and "img_ver" in last):
        stage = "rpmb_imgversion"
        action = ("Leu img_ver[] do RPMB; o proximo ponto e "
                  "uboot_vboot_verify_img()/AVB. Verificar assinatura e footer "
                  "antes de suspeitar do SEC.")
    elif "scsi_error" in last and "imgversion" not in last:
        # sense=0x6 also appears on healthy boots at the autoboot prompt;
        # the real signal is the absence of img_ver[] after cert_key in the
        # selected session. AVB OK in older slots of the circular log is NOT
        # evidence about this cycle.
        stage = "rpmb_read"
        action = ("Nesta sessao A cert_key executou e parou antes de "
                  "sprd_get_all_imgversion()/img_ver[]/AVB; SCSI sense=0x6 e "
                  "ruido. AVB OK em slots antigos do log circular NAO e "
                  "evidencia deste ciclo. Nao regravar antes de provar "
                  "arm_init/bsd_init em QEMU; depois instrumentar a leitura "
                  "RPMB, sem mexer em header/sechdr.")
    elif "key_setup" in last or "cert_key" in last:
        stage = "key_setup"
        action = ("Parou em sprd_get_vboot_key()/cert_key, antes do AVB e do "
                  "shim. Investigar leitura do cabecalho de seguranca e o "
                  "sechdr_offset; nao culpar o SEC ainda.")
    elif "selector_b" in last and "selector_a" not in last:
        stage = "selector"
        action = ("Slot A nao foi selecionado: regenerar misc one-try a partir "
                  "do estado atual e conferir CRC.")
    elif "selector_a" not in last:
        stage = "selector"
        action = ("Slot A nao foi selecionado: regenerar misc one-try a partir "
                  "do estado atual e conferir CRC.")
    elif "vboot_key" in last or "allow_error" in last:
        stage = "avb"
        action = ("Chegou ao AVB/key setup; verificar se a sessao termina em "
                  "avb slot verify OK! antes de suspeitar de assinatura.")
    elif fallback_seen and not hits:
        stage = "early"
        action = ("Sem marcador apos selecionar A: shim parou antes do primeiro "
                  "paint; conferir cabecalho ARM64 e .ltorg.")

    return {
        "stage": stage,
        "next_action": action,
        "elr": elr,
        "markers": sorted(set(name for _, name, _ in hits)),
        "tail_lines": len(tail),
        "evidence": [line for _, _, line in hits[-12:]],
    }


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--config", default=os.environ.get("HAWAII_CYCLE_CONFIG"),
                    help="JSON com identidade do aparelho e caminhos locais")
    ap.add_argument("--image", type=pathlib.Path,
                    help="boot.img a gravar (obrigatorio salvo --no-flash)")
    ap.add_argument("--change", required=True,
                    help="a unica mudanca testada neste ciclo")
    ap.add_argument("--no-flash", action="store_true",
                    help="nao gravar/reiniciar; classificar o estado atual")
    ap.add_argument("--misc", type=pathlib.Path,
                    help="usar este arquivo de misc em vez do one-try padrao")
    ap.add_argument("--timeout", type=int, help="sobrescreve config.timeout")
    args = ap.parse_args()

    if not args.config:
        ap.error("informe --config ou HAWAII_CYCLE_CONFIG")
    cfg = load_config(pathlib.Path(args.config))
    if args.timeout:
        cfg["timeout"] = args.timeout
    if not args.no_flash:
        if not args.image or not args.image.is_file():
            ap.error("--image deve apontar para um boot.img existente")
        if not cfg["misc_base"].is_file():
            ap.error(f"misc base ausente: {cfg['misc_base']}")

    boot_id = dt.datetime.now().strftime("%Y%m%d-%H%M%S")
    evidence = cfg["artifacts"] / "cycles" / f"{boot_id}-{args.change[:24]}"
    evidence.mkdir(parents=True, exist_ok=False)
    transcript: list[str] = []

    def log(line: str = "") -> None:
        print(line, flush=True)
        transcript.append(line)

    cycle = {
        "boot_id": boot_id,
        "change": args.change,
        "image": str(args.image) if args.image else None,
        "image_sha256": sha256_file(args.image) if args.image else None,
        "started_at": dt.datetime.now().isoformat(timespec="seconds"),
        "evidence_dir": str(evidence),
        "steps": [],
    }
    dev = Device(cfg, log)
    remote = cfg["remote_dir"]
    ok = True
    try:
        log(f"== ciclo {boot_id}: {args.change}")
        if not dev.wait_online(20):
            raise CycleError("aparelho nao esta em ADB device")
        cycle["uid"] = dev.root_check()
        cycle["fallback_sha256_before"] = dev.sha_device(cfg["fallback_part"])
        if cycle["fallback_sha256_before"] != cfg["fallback_sha256"]:
            raise CycleError("particao fallback mudou; abortando")
        cycle["boot_a_sha256_before"] = dev.sha_device(cfg["boot_part"])

        # Backup legivel pelo host antes de qualquer gravacao.
        dev.dd_to_remote(cfg["boot_part"], f"{remote}/cycle.boot_a.bin")
        dev.pull(f"{remote}/cycle.boot_a.bin", evidence / "boot_a.before.img")
        cycle["backup_sha256"] = sha256_file(evidence / "boot_a.before.img")
        cycle["steps"].append("backup")

        if not args.no_flash:
            misc_path = evidence / "misc.one-try-a.bin"
            if args.misc:
                if not args.misc.is_file():
                    raise CycleError(f"misc nao encontrado: {args.misc}")
                misc_path.write_bytes(args.misc.read_bytes())
                cycle["misc"] = describe_misc(misc_path)
            else:
                cycle["misc"] = build_misc(cfg["misc_base"], misc_path)
            dev.push(args.image, f"{remote}/cycle.test.img")
            dev.push(misc_path, f"{remote}/cycle.misc.bin")
            dev.dd_from_remote(f"{remote}/cycle.test.img", cfg["boot_part"])
            dev.dd_from_remote(f"{remote}/cycle.misc.bin", cfg["misc_part"])
            blocks = args.image.stat().st_size // 4096
            if args.image.stat().st_size % 4096:
                raise CycleError("imagem nao alinhada a 4096 bytes")
            cycle["boot_a_sha256_after_write"] = dev.sha_device_prefix(
                cfg["boot_part"], blocks
            )
            if cycle["boot_a_sha256_after_write"] != cycle["image_sha256"]:
                raise CycleError("boot_a gravado nao confere com a imagem")
            cycle["fallback_sha256_after_write"] = dev.sha_device(cfg["fallback_part"])
            if cycle["fallback_sha256_after_write"] != cfg["fallback_sha256"]:
                raise CycleError("fallback foi alterado pela gravacao")
            cycle["misc_sha256_after_write"] = dev.sha_device(cfg["misc_part"])
            cycle["steps"].append("flash+slot-a")
            log("Reiniciando no slot A (one-try, sysrq b)...")
            # A clean Android shutdown rewrites misc and drops the one-try
            # selector; `reboot -f` is not available in this toolbox. Reboot
            # through sysrq so no userspace shutdown touches misc.
            dev.run("shell", f"{cfg['root_bin']} >/dev/null 2>&1; "
                    "echo 1 > /proc/sys/kernel/sysrq; "
                    "echo b > /proc/sysrq-trigger", check=False)
            dev.wait_online(cfg["timeout"])
            android = dev.wait_android(min(30, cfg["timeout"]))
            cycle["android_back"] = android
            cycle["steps"].append("reboot+wait")
        else:
            cycle["android_back"] = dev.shell(
                "getprop sys.boot_completed", check=False, rooted=False
            ).strip() == "1"
            cycle["steps"].append("classify-only")

        # O log e circular: puxar assim que o Android volta.
        if dev.wait_online(15):
            # Right after boot_completed the root helper may still be settling.
            for attempt in range(3):
                try:
                    dev.root_check()
                    dev.dd_to_remote(cfg["uboot_log_part"],
                                     f"{remote}/cycle.uboot.bin", count=1024)
                    break
                except CycleError:
                    if attempt == 2:
                        raise
                    time.sleep(2)
            dev.pull(f"{remote}/cycle.uboot.bin", evidence / "uboot_log.bin")
            cycle["uboot_log_sha256"] = sha256_file(evidence / "uboot_log.bin")
            cycle["steps"].append("log")
        else:
            log("AVISO: aparelho offline; sem uboot_log deste ciclo")

        if dev.wait_online(5):
            cycle["fallback_sha256_final"] = dev.sha_device(cfg["fallback_part"])
            cycle["misc_sha256_final"] = dev.sha_device(cfg["misc_part"])
        else:
            cycle["fallback_sha256_final"] = None
            cycle["misc_sha256_final"] = None
        if cycle["fallback_sha256_final"] not in (None, cfg["fallback_sha256"]):
            raise CycleError("fallback mudou apos o boot")
        if "misc_sha256_after_write" in cycle:
            cycle["misc_preserved"] = (
                cycle["misc_sha256_final"] == cycle["misc_sha256_after_write"]
            )
            if not cycle["misc_preserved"]:
                log("AVISO: misc nao foi preservado apos o reboot")
    except CycleError as exc:
        ok = False
        cycle["error"] = str(exc)
        log(f"ERRO: {exc}")
    finally:
        (evidence / "transcript.txt").write_text("\n".join(transcript) + "\n",
                                                 encoding="utf-8")

    log_path = evidence / "uboot_log.bin"
    lines = []
    if log_path.is_file():
        data = log_path.read_bytes()
        all_lines = [m.group().decode("ascii", "replace")
                     for m in re.finditer(rb"[ -~]{4,}", data)]
        (evidence / "uboot_log.strings.txt").write_text(
            "\n".join(all_lines) + "\n", encoding="utf-8"
        )
        lines, slot, generation, tried_a = session_lines(data)
        cycle["session"] = {
            "slot": slot, "generation": generation, "tried_slot_a": tried_a,
        }
    fallback_seen = any("ANDROID: Booting slot_b" in line for line in lines)
    cycle["classification"] = classify(lines, fallback_seen) if lines else {
        "stage": "no_log", "next_action": "Verificar conexao e capturar o log.",
        "markers": [], "evidence": [],
    }
    cycle["finished_at"] = dt.datetime.now().isoformat(timespec="seconds")
    cycle["ok"] = ok
    (evidence / "cycle.json").write_text(
        json.dumps(cycle, indent=2, ensure_ascii=False) + "\n", encoding="utf-8"
    )
    log(f"ESTAGIO: {cycle['classification']['stage']}")
    log(f"PROXIMO: {cycle['classification']['next_action']}")
    log(f"EVIDENCIA: {evidence / 'cycle.json'}")
    return 0 if ok else 1


if __name__ == "__main__":
    raise SystemExit(main())
