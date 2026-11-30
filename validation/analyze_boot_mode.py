#!/usr/bin/env python3
"""Resume, por boot, o modo de reboot e os marcadores de RPMB/AVB.

Uso:
  python3 validation/analyze_boot_mode.py <uboot_log.bin|uboot_log.strings.txt>

Serve para confirmar a correlação observada no hawaii: o slot A só executa
sprd_get_all_imgversion()/rpmb read quando o reboot anterior foi kernel
crash (enter boot mode 12); com sysrq b (modo 2) ele para em cert_key.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path


def lines_from(path: Path) -> list[str]:
    data = path.read_bytes()
    if path.suffix == ".bin":
        return [m.group().decode("ascii", "replace")
                for m in re.finditer(rb"[ -~]{4,}", data)]
    return data.decode("utf-8", "replace").splitlines()


def main() -> None:
    if len(sys.argv) != 2:
        sys.exit("uso: analyze_boot_mode.py <uboot_log.bin|strings.txt>")
    lines = lines_from(Path(sys.argv[1]))
    starts = [i for i, line in enumerate(lines)
              if "ANDROID: Booting slot_" in line]
    print(f"{'#':>3} {'slot':<4} {'mode':<6} {'img':<5} {'rpmb':<5} "
          f"{'avbOK':<5} {'abort':<5} linha")
    for n, start in enumerate(starts, 1):
        end = next((j for j in range(start + 1, len(lines))
                    if "ANDROID: Booting slot_" in lines[j]), len(lines))
        seg = lines[start:end]
        slot = re.search(r"slot_([ab])", lines[start]).group(1)
        mode = next((re.search(r"enter boot mode (\d+)", line).group(1)
                     for line in seg if "enter boot mode" in line), "?")
        def yes(needle: str) -> str:
            return "sim" if any(needle in line for line in seg) else "nao"
        print(f"{n:>3} {slot:<4} {mode:<6} {yes('sprd_get_all_imgversion'):<5} "
              f"{yes('rpmb read blk'):<5} {yes('avb slot verify OK'):<5} "
              f"{yes('ELR:'):<5} {start + 1}")


if __name__ == "__main__":
    main()
