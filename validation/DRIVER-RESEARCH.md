# UniXNU driver research for hawaii (UMS9230 / T606)

Date: 2026-11-29. Host-only research: shallow clones under `/tmp/opencode/driver-research/`,
no phone access, no `adb`/`fastboot`, no partition writes, no commits, no tracked files changed.
The gate-6 kernel build was running in the background and was not touched.

**Key correction to `AGENTS.md`:** the table labelled "Research results (2026-11-16)" is stale.
At current `main` (`2e853ac`), `woshimaniubi8/unixnu-eebbk-a2_x2-ums512` contains not only
`SdhciBlock` but also a UMS512 HID/touch path, a Mali-G52 backend, an SC2355 SDIO/Wi-Fi stack and
a GOP kernel frontend. Wi-Fi/touch are therefore *not* "none found"; they exist for the sibling
board and still need board-specific qualification on UMS9230. Eebbkk's `porting.toml` itself is
stale in the storage/display/input areas (`status = "planned"`) while its driver READMEs and
gpu/network areas describe hardware milestones; source-level existence and hardware evidence are
distinguished below.

## 1. Component → existing implementation → UMS9230 adaptation

| Component | Repo / revision found | File path(s) | What is actually there | How to adapt to UMS9230 |
|---|---|---|---|---|
| Storage (eMMC) | `woshimaniubi8/unixnu-eebbk-a2_x2-ums512@2e853ac` (local clone `47bc728` is older); secondary `UniXNU/UniXNU-sheng@993f6bd` → `drivers/ShengUfs@02a67a7` | `drivers/SdhciBlock/NativeSdhciBlock.cpp`, `AdmaReadPlan.h`, `README.md`, `storage-bindings.json`, `scripts/build-sdhci-block.py`, `scripts/check-sdhci-bindings.py`, `components/SdhciBlock.toml`; UEFI: `uefi/Silicon/Unisoc/UMS512Pkg/Drivers/SprdSdhciMmcHostDxe/SprdSdhciMmcHostDxe.c` | Hardware-qualified on UMS512: inherits cboot SDHCR11 state at `0x71400000`, ADMA2 polled CMD17, EXT_CSD + 45-entry GPT, publishes the SHNGROOT `OS` window as `IOBlockStorageDevice`. `ShengUfs@02a67a7` is UFS/Qualcomm and does **not** apply to this eMMC board. | Hawaii already has an adapted copy (`drivers/SdhciBlock/NativeSdhciBlock.cpp`, 492 lines) and DT nodes at `0x201a0000`–`0x201d0000`. Reuse the command path, but read/verify CAP, clock, vendor `0x204` and block count on hawaii; do not assume the UMS512 register state or GPT LBAs. Re-derive `storage-bindings.json` from the pinned iPadOS 17.7.11 kernelcache (same profile as eebbkk), make the build script produce a real `libSdhciBlock.a` (it currently falls back to `.placeholder`), add the component/archive/personality to `board.toml`, and check `unixnu,adt-name`/`compatible`. |
| Display (GOP/framebuffer) | `woshimaniubi8/unixnu-eebbk-a2_x2-ums512@2e853ac`; upstream pins from `drivers/A2GopDisplay/UPSTREAM.json`: `UniXNU/GopFramebuffer@b0d812d`, `UniXNU/UniXNU-sheng@ec384c17`; secondary `Lux12138/unixnu-nabu@156163f` (`drivers/GopFramebuffer/`) | `uefi/Silicon/Unisoc/UMS512Pkg/Drivers/SprdGopDxe/SprdGopDxe.c`; `drivers/A2GopDisplay/A2GopLifecycle.cpp`, `original-abi.json`, `OriginalSurfacePlaneABI.json`; `uefi/BootShim/BootShim.S`; `patches/unixnu/gop-bbk-*.patch` | UEFI GOP takes over the cboot `logobuffer@0x9e000000` framebuffer (no DPU/DSI init). Kernel side: real CPU→GOP copy, original surface ABI, no Qualcomm probes. Nabu is a Qualcomm SM8150 display port: useful ABI/lifecycle only. **No UniXNU DPU/DSI init driver was found in any reference repo.** | Hawaii has only `SimpleFbDxe` plus SEC paint markers; no kernel display component. Reuse the GOP lifecycle/ABI and the `logobuffer` region concept, not register code: UMS512 DPU/DSI are `0x20300000`/`0x20400000`, hawaii are `0x31000000`/`0x31100000`. The observed half-painted panel means stride/geometry must be read from hawaii DPU before trusting `1600x720` RGB565. Keep this as framebuffer takeover until a DPU driver actually exists. |
| GPU (Mali-G57 Valhall) | `Ken-u/Mali@7167b67`, `Ken-u/MaliMetal@ed4d549`, `woshimaniubi8/unixnu-eebbk-a2_x2-ums512@2e853ac`; `Ken-u/UniXNU-rk3588-common@10df4ce` contains only DVFS data, not the GPU driver | `mali/Mali.cpp`, `mali/mali_uapi.h`; `malimetal/metal-plugin/NativeMaliMetalPlugin.mm`, `malimetal/darwin-drm/`; `eebbk/drivers/SprdPlatform/mali/**`, `eebbk/hardware/mali-g52-reuse.json` (pins `Dracen-W/Mali-G52@2f279e1`); `rk3588/scripts/data/Rk3588Dvfs/Rk3588Gpu.*` | Ken-u/Mali is **Mali-G610 CSF, arch 10.8, product 7** (GPU_ID `0xa8670005`), verified on RK3588 with CSF firmware + PanVK/Metal. Eebbkk is **Mali-G52/Gondul, Bifrost v7, GPU_ID `0x74021000`**, hardware-active up to GPU-presented UI (M245/M249). Neither is G57. | Hawaii GPU is `sprd,mali-natt` at `0x23100000`; G57 uses the r28p0 kbase DDK, not CSF firmware. Reuse only the IOKit service/user-client, MMU/BO and Metal frontend *patterns*, never the G610 CSF registers/firmware or the G52 Bifrost job logic. Read GPU_ID from the hawaii register before choosing anything. No G57 kernel driver or G57 Metal frontend exists in the researched repos; hawaii's `drivers/MaliG57/*` is a skeleton and `scripts/build-malig57.py` explicitly calls it a placeholder. |
| Touch (Goodix GT9x class) | `woshimaniubi8/unixnu-eebbk-a2_x2-ums512@2e853ac`; frontend origin `UniXNU/UniXNU-sheng@993f6bd` → `drivers/ShengHidInput@1140614`; contrast `JohnLeeeeeee678/UniXNU-raphael@61eed23` | `eebbk/drivers/SprdInput/NativeHidInput.cpp`, `components/SprdInput.toml`, `scripts/build-sprd-input.py`; `eebbk/drivers/SprdPlatform/SprdTouchPins.h`, `SprdTouchGeometry.h`, `SprdBus.h`, `drivers/SprdPlatform/README.md`; `raphael/patches/0114-sweet-touch-sm8150-gt9889.patch` | Real Unisoc I2C3/Goodix@0x14 / FocalTech@0x38 bounded identification, GT9x frame parser, original `IOHIDDevice` digitizer frontend; reset/pin-mux sequence is UMS512-specific. Raphael demonstrates that GT9889 vs GT9896 changes frame offset/header/endianness — i.e. controller identity is mandatory. Eebbkk `porting.toml` still marks input "planned", so treat this as source-level, not a hawaii-proven path. | Hawaii DT has `sprd,ums9230-spi3-tp`, reset GPIO144, IRQ GPIO145, `status = "disabled"`, and `cit_tp=0x00`. Do not reuse UMS512 I2C3 `0x70600000` or its pinctrl offsets. First identify the hawaii controller and enable the DT node; then port `SprdBus` bounded transfers + `SprdTouchGeometry` + the sheng HID frontend. Hawaii's `NativeGoodixTouch.c/.cpp` has placeholder I2C read/write and must be replaced, not extended by guesswork. |
| Wi-Fi (WCN / SDIO) | `woshimaniubi8/unixnu-eebbk-a2_x2-ums512@2e853ac`; frontend from `UniXNU/UniXNU-sheng@993f6bd` (`package/WifiNet.cpp`, donor `08cde20`); `UniXNU/Ath12kWifi@61c3fac` is Qualcomm PCIe only | `eebbk/drivers/SprdPlatform/SprdSdio.h`, `SprdSdioDma.h`, `SprdWcnPower.h`, `SprdWcnStation.h`, `SprdWcnScan.h`, `SprdWifiNet.cpp`, `SprdWifiRuntime.cpp`, `README.WifiNet.md`, `firmware/wcnmodem-1h190-sc2355.bin`; sheng `package/WifiNet.cpp`, `package/WifiFirmware.c` | Real SC2355 stack: SDIO1 at `0x71200000`, factory firmware, CMD52/53, scan/associate events, BSD ifnet + Apple80211 frontend. M135 proved 75 system scans over 1151 s; association/DHCP/Ethernet are still unproven. | Hawaii's `wcn@0` node has no SDIO controller address and its WCN chip/firmware are not identified. Extract hawaii firmware with the repo's `scripts/extract_wcn_firmware.py`, identify the SDIO host and WCN ID from the vendor DTB/partitions, map SC2730 rails/GPIO/packet-ready for hawaii, then port the eebbkk SDIO + ifnet structure. Never copy the SC2355 firmware blob or `0x71200000`. Hawaii's `NativeWcnWifi.cpp` has no-op `sendCommand`, a hard-coded MAC and no SDIO transport. |

## 2. What exists vs. what is really missing

**Exists in hawaii (source only):**
- `drivers/SdhciBlock/NativeSdhciBlock.cpp` already adapted to UMS9230 names/addresses, with a DT node at `dts/hawaii.dts:141`. This is the only non-placeholder driver source in the tree.
- Firmware/BootShim path, FDT nodes for GPU/DPU/DSI/WCN, `SimpleFbDxe`, stage markers and the verified boot-cycle tooling.
- Component TOMLs and `package/*.efi`, but the EFI files are produced by `scripts/build-efi-drivers.py` as minimal PE stubs.

**Missing in hawaii:**
- Integration of SdhciBlock: no `storage-bindings.json`, `scripts/build-sdhci-block.py` falls back to `touch .placeholder`, `board.toml [components] include` has only the five bring-up components, and `[kernel] archives` does not load any peripheral driver. There is no storage personality patch/ADT match.
- Display: no kernel-side GOP/display component at all; only `SimpleFbDxe`. No DPU/DSI init driver exists in any researched repo.
- Touch: no transport; I2C read/write are placeholders; controller identity unconfirmed and DT node disabled.
- GPU: `drivers/MaliG57/*` is a skeleton; no kbase r28p0 port, no CSF firmware, no G57 userspace stack.
- Wi-Fi: no SDIO stack, no firmware, fake MAC/no-op commands; `WcnWifi` cannot produce traffic.
- Kernel itself: gate-6 dry-run stopped at a missing `/opt/unixnu-linux/llvm/bin/clang`; no kernel has booted yet, so none of the above has device evidence.

**Exists in references but not yet usable here:** a hardware-qualified eMMC driver (UMS512), GOP/framebuffer lifecycle and ABI (UMS512/sheng/nabu), HID + GT9x parsing (UMS512), SC2355 SDIO/Wi-Fi and Mali-G52 backend (UMS512), G610 CSF kernel + Metal stack (Ken-u). All need UMS9230 register/identity work; none is a drop-in binary.

## 3. Recommendation: first component after the kernel boots

**Attack storage (`SdhciBlock`) first.** Reasons:
1. It is the only component with a same-family, hardware-qualified open-source implementation and an already adapted hawaii source file; the new-code rule is satisfied by cloning/adapting eebbkk, not writing a driver.
2. It is the prerequisite for reading a real root volume/APFS window and for validating anything beyond an initrd payload; it gives objective serial evidence (phys, CAP, EXT_CSD, GPT userdata, window base/blocks) instead of panel colours.
3. It is lower risk than display (stride/DPU facts missing), GPU (wrong architecture in every reference), touch (controller not identified) and Wi-Fi (firmware/SDIO host unknown).

Concretely, in one change: re-derive `storage-bindings.json` for the hawaii kernel with the pinned iPadOS 17.7.11 kernelcache; turn `build-sdhci-block.py` into a real compile/bind/archive step; add the component + `component:SdhciBlock` archive + personality/ADT match; keep the DT node at `0x201a0000`. On-device acceptance is the log sequence CAP/version/vendor clock → EXT_CSD → GPT → userdata/SHNGROOT window → block reads, with the GPT LBAs compared to the vendor partition table. Do not proceed to display/GPU until that evidence exists.

## 4. Sources (URL + short commit)

- `https://github.com/woshimaniubi8/unixnu-eebbk-a2_x2-ums512` — `2e853ac` (current `main`; local copy `47bc728` predates the touch/Wi-Fi/Mali work). Files cited above; `git ls-remote` HEAD checked 2026-11-29.
- `https://github.com/UniXNU/UniXNU-sheng` — `993f6bd`; submodule pins `ShengHidInput@1140614`, `ShengUfs@02a67a7`, `Ath12kWifi@61c3fac`, `ShengNovatekTouch@988239b`. `package/WifiNet.cpp` provenance `08cde20` as recorded in eebbkk's `LICENSE.WifiNet`.
- `https://github.com/Ken-u/Mali` — `7167b67` (G610 CSF, `Mali.cpp`/`mali_uapi.h`).
- `https://github.com/Ken-u/MaliMetal` — `ed4d549` (PanVK/metal2vulkan frontend).
- `https://github.com/Ken-u/UniXNU-rk3588-common` — `10df4ce` (only `Rk3588Dvfs` data; no GPU driver in this repo).
- `https://github.com/JohnLeeeeeee678/UniXNU-raphael` — `61eed23` (GT9889 touch patch `0114`, iOS 16.7.16 port reference).
- `https://github.com/Lux12138/unixnu-nabu` — `156163f` (`drivers/GopFramebuffer/`, Qualcomm-only hardware backend).
- Revisions declared by eebbkk, not independently cloned here: `https://github.com/UniXNU/GopFramebuffer` `b0d812d` and `UniXNU/UniXNU-sheng` `ec384c17` (`drivers/A2GopDisplay/UPSTREAM.json`); `https://github.com/Dracen-W/Mali-G52` `2f279e1` (`hardware/mali-g52-reuse.json`).
- Local repo facts: `/home/luan/unixnu/hawaii-unixnu/{AGENTS.md,porting.toml,board.toml,dts/hawaii.dts,drivers/**,scripts/build-*.py}` and `.local/work/validation/gate6-kernel-dryrun.log`.

No open-source UMS9230/T606-specific UniXNU driver was found in these repositories. Anything above described as "missing" is explicitly absent, not an inference from another SoC.
