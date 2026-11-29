#!/usr/bin/env python3
"""Ciclo Open Mapple passo 1 no hawaii: loader + ramoops after reboot.

One change per cycle: the slot selector path. `fastboot set_active a` sets
successful_boot=1 (the path that reached AVB/root-of-trust/handoff in
generation 1806) instead of the dead one-try marker. After the reboot we
pull both the cboot circular log and the kernel pstore -- the Open Mapple
porting guide's first bring-up step ("the loader's log goes to ramoops; read
console-ramoops-0 after the reboot"). boot_b is never written; the script
restores slot B in a finally block.

Usage:
  python3 scripts/hawaii-setactive-cycle.py --config "$HAWAII_CYCLE_CONFIG"
"""
from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import importlib.util
import json
import pathlib
import re
import subprocess
import sys
import time

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent
spec = importlib.util.spec_from_file_location("hc", HERE / "hawaii-cycle.py")
hc = importlib.util.module_from_spec(spec)
spec.loader.exec_module(hc)

EXPECTED_IMAGE = (
    "77bc18573171fc4aaeb678d668c230f9325f03f29b3b5be6f0a74736afc8aaf8"
)


class Fastboot:
    def __init__(self, cfg: dict, log):
        self.bin = str(cfg["fastboot"])
        self.serial = str(cfg["device"])
        self.log = log

    def run(self, *args: str, check: bool = True, timeout: int = 30) -> str:
        cmd = [self.bin, "-s", self.serial, *args]
        self.log("$ " + " ".join(cmd))
        try:
            p = subprocess.run(cmd, capture_output=True, text=True,
                               timeout=timeout)
        except subprocess.TimeoutExpired as exc:
            raise hc.CycleError("fastboot timeout: " + " ".join(args)) from exc
        out = (p.stdout + p.stderr).strip()
        if out:
            self.log(out)
        if check and p.returncode != 0:
            raise hc.CycleError(f"fastboot falhou ({p.returncode}): {out}")
        return out

    def wait(self, timeout: int = 30) -> bool:
        deadline = time.monotonic() + timeout
        while time.monotonic() < deadline:
            out = self.run("devices", check=False)
            if self.serial in out and "fastboot" in out:
                return True
            time.sleep(1)
        return False


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--config", type=pathlib.Path,
                    default=pathlib.Path(
                        "/home/luan/unixnu/hawaii-unixnu/.local/work/"
                        "xnu-prep/hawaii-cycle.json"))
    ap.add_argument("--image", type=pathlib.Path,
                    help="regravar boot_a antes do ciclo (padrao: usar o atual)")
    ap.add_argument("--timeout", type=int, default=120)
    args = ap.parse_args()

    cfg = hc.load_config(args.config)
    cfg["timeout"] = args.timeout
    boot_id = dt.datetime.now().strftime("%Y%m%d-%H%M%S") + \
        "-OPENMAPPLE-PSTORE"
    evidence = cfg["artifacts"] / "cycles" / boot_id
    evidence.mkdir(parents=True, exist_ok=True)
    transcript = evidence / "transcript.txt"
    log_fh = transcript.open("w", encoding="utf-8")

    def log(msg: str) -> None:
        print(msg)
        log_fh.write(msg + "\n")
        log_fh.flush()

    cycle: dict = {
        "id": boot_id,
        "method": "open-mapple-porting-guide-step1",
        "change": "set_active_a_plus_ramoops_capture",
        "slot_selection": "fastboot set_active a (successful_boot=1)",
        "artifacts": str(evidence),
        "steps": [],
        "ok": False,
        "gate8": "FAIL",
    }
    dev = hc.Device(cfg, log)
    fb = Fastboot(cfg, log)
    remote = str(cfg["remote_dir"])
    restored = False

    try:
        log("== pre-check ==")
        dev.wait_online(30)
        uid = dev.root_check()
        cycle["root_uid"] = uid
        cycle["slot_before"] = dev.shell("getprop ro.boot.slot_suffix",
                                        rooted=False).strip()
        cycle["boot_completed_before"] = dev.shell(
            "getprop sys.boot_completed", rooted=False).strip()
        fb_before = dev.sha_device(cfg["fallback_part"])
        a_before = dev.sha_device(cfg["boot_part"])
        misc_before = dev.sha_device(cfg["misc_part"])
        cycle.update({"boot_a_before": a_before, "boot_b_before": fb_before,
                      "misc_before": misc_before})
        log(f"boot_a={a_before}\nboot_b={fb_before}\nmisc={misc_before}")
        if fb_before != cfg["fallback_sha256"]:
            raise hc.CycleError("fallback nao bate com a referencia: " + fb_before)

        # Backup do teste e do seletor antes de qualquer escrita.
        dev.shell(f"mkdir -p {remote}")
        dev.dd_from_remote(cfg["boot_part"], f"{remote}/backup.boot_a.img")
        dev.pull(f"{remote}/backup.boot_a.img", evidence / "boot_a.before.img")
        dev.dd_from_remote(cfg["misc_part"], f"{remote}/backup.misc.bin")
        dev.pull(f"{remote}/backup.misc.bin", evidence / "misc.before.bin")
        cycle["backups"] = ["boot_a.before.img", "misc.before.bin"]

        if args.image:
            sha = hc.sha256_file(args.image)
            if sha != EXPECTED_IMAGE:
                raise hc.CycleError(f"imagem inesperada: {sha}")
            dev.push(args.image, f"{remote}/test.img")
            dev.dd_from_remote(f"{remote}/test.img", cfg["boot_part"])
            a_after = dev.sha_device(cfg["boot_part"])
            if a_after != sha:
                raise hc.CycleError("write verify falhou: " + a_after)
            cycle["boot_a_rewritten"] = sha
            log(f"boot_a regravado e verificado: {sha}")
        else:
            if a_before != EXPECTED_IMAGE:
                raise hc.CycleError(
                    "boot_a nao e a imagem corrigida; passe --image")
            cycle["boot_a_rewritten"] = None
            log("boot_a ja contem a imagem corrigida; nada regravado")

        log("== fastboot set_active a ==")
        dev.run("reboot-bootloader")
        if not fb.wait(30):
            raise hc.CycleError("fastboot nao apareceu")
        cycle["set_active_a"] = fb.run("set_active", "a")
        slot_a = fb.run("getvar", "current-slot", check=False)
        cycle["current_slot_after_a"] = slot_a
        if "a" not in slot_a.lower():
            raise hc.CycleError("set_active a nao confirmado: " + slot_a)
        log("== fastboot reboot ==")
        fb.run("reboot", check=False)

        log("== aguardando Android ==")
        online = dev.wait_online(args.timeout)
        android = dev.wait_android(args.timeout) if online else False
        cycle.update({"adb_back": online, "android_back": android})
        if not online:
            log("ADB nao voltou; tentando recuperar o fastboot")

        log("== capturando uboot_log + pstore ==")
        if online:
            dev.dd_from_remote(cfg["uboot_log_part"],
                               f"{remote}/cycle.uboot.bin")
            dev.pull(f"{remote}/cycle.uboot.bin", evidence / "uboot_log.bin")
            # Open Mapple step 1: loader lines live in pstore after reboot.
            dev.shell(f"mkdir -p {remote}/pstore; "
                      f"cp /sys/fs/pstore/* {remote}/pstore/ 2>/dev/null; "
                      f"ls -l {remote}/pstore")
            dev.pull(f"{remote}/pstore", evidence / "pstore")
            ulog = evidence / "uboot_log.bin"
            if ulog.is_file():
                raw = ulog.read_bytes()
                lines, index, generation, tried_a = hc.session_lines(raw)
                classified = hc.classify(lines, fallback_seen=android)
                cycle["session"] = {
                    "slot": index, "generation": generation,
                    "slot_a": tried_a, "stage": classified["stage"],
                    "markers": classified["markers"],
                    "action": classified["action"],
                }
                log(f"classificacao: slot={index} gen={generation} "
                    f"a={tried_a} stage={classified['stage']}")
            banners = []
            for path in sorted((evidence / "pstore").rglob("*")):
                if not path.is_file():
                    continue
                try:
                    txt = path.read_text(errors="replace")
                except OSError:
                    continue
                for name in ("UNIXNU:", "DARWINBOOT:"):
                    if name in txt:
                        banners.append({"file": str(path), "marker": name})
            cycle["persistent_banners"] = banners
            log(f"pstore banners: {banners}")

        cycle["boot_a_after"] = dev.sha_device(cfg["boot_part"])
        cycle["boot_b_after_test"] = dev.sha_device(cfg["fallback_part"])
        cycle["ok"] = bool(android and cycle.get("session")) and \
            cycle["boot_b_after_test"] == cfg["fallback_sha256"]
    except (hc.CycleError, OSError, subprocess.SubprocessError) as exc:
        cycle["error"] = str(exc)
        log("ERRO: " + str(exc))
    finally:
        log("== restore B ==")
        try:
            dev.run("reboot-bootloader", check=False)
            if not fb.wait(45):
                log("fastboot indisponivel na recuperacao")
            if fb.wait(5):
                fb.run("set_active", "b")
                slot_b = fb.run("getvar", "current-slot", check=False)
                cycle["current_slot_after_b"] = slot_b
                if "b" not in slot_b.lower():
                    log("AVISO: set_active b nao confirmado: " + slot_b)
                fb.run("reboot", check=False)
                restored = True
        except Exception as exc:  # noqa: BLE001 - recovery must not mask error
            log("restore B falhou: " + str(exc))
        try:
            dev.wait_online(60)
            cycle["slot_final"] = dev.shell(
                "getprop ro.boot.slot_suffix", rooted=False).strip()
            cycle["boot_completed_final"] = dev.shell(
                "getprop sys.boot_completed", rooted=False).strip()
            cycle["boot_b_final"] = dev.sha_device(cfg["fallback_part"])
            cycle["fallback_ok"] = (
                cycle["boot_b_final"] == cfg["fallback_sha256"])
            log(f"final: slot={cycle['slot_final']} "
                f"boot_completed={cycle['boot_completed_final']} "
                f"boot_b={cycle['boot_b_final']} "
                f"fallback_ok={cycle['fallback_ok']}")
        except Exception as exc:  # noqa: BLE001
            cycle["final_error"] = str(exc)
            log("verificacao final falhou: " + str(exc))
        cycle["restored_to_b"] = restored
        (evidence / "cycle.json").write_text(
            json.dumps(cycle, indent=2, ensure_ascii=False) + "\n")
        log_fh.close()

    if not cycle.get("fallback_ok"):
        print("FALLBACK NAO CONFIRMADO", file=sys.stderr)
        return 2
    return 0 if cycle.get("ok") else 1


if __name__ == "__main__":
    sys.exit(main())
