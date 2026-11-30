# AVB footer/vbmeta/DTB regression (29/11)

## Finding

`scripts/avb_sign.py` writes a proprietary footer: major=0, little-endian u64
at `+8/+16/+24`, digest in the footer. The U-Boot stock parser and
`avbtool add_hash_footer` expect major=1, big-endian u64 at
`+12/+20/+28` (image size / vbmeta offset / vbmeta size) and the hash
descriptor inside the vbmeta, computed as `SHA256(salt || image)`.

Old gate-6 image `boot_kernel_payload_avb.img` (`a00b0258…`) has the DTB at
the correct stock offset `0x2125800` and byte-identical DTB contents, but
`avbtool info_image` rejects its vbmeta ("Given image does not look like a
vbmeta image"). That is a real metadata inconsistency at `cert_key`, even
though the DTB pointer itself is unchanged.

## Fix and evidence

Re-signed the same unsigned image with the real
`.local/work/halium/avbtool.py add_hash_footer` (RSA-4096 throwaway key,
rollback 2, stock salt):

- `boot_gate6_unsigned.img` — `a054f3c0f524fd23d316a2c7a9498466f8b5b4d3e47a7b2a48f98ce2facd9be8`
- `boot_gate6_avbtool.img` — `003fc9b3401c0f5193fa9e0a1d05ed1281578f647af09a581541af214629e846`
- footer 1.0, image size `0x2150800`, vbmeta `0x2151000` / `0x840`
- payload prefix byte-identical to unsigned; DTB at `0x2125800` byte-identical to `boot_b`

## Regression test

`validation/test_avb_layout.py IMAGE [REFERENCE_BOOT_B]` checks:

- partition size and Android magic
- footer version 1.0 and BE64 offsets; DTB offset equals stock and bytes match
- DTB fully inside the signed image; ARMd magic in the kernel field
- vbmeta aligned after image, AVB0 magic and libavb major 1
- `avbtool info_image`: algorithm SHA256_RSA4096, rollback 2, stock salt,
  descriptor digest `SHA256(salt || image)`, descriptor/footer sizes agree

Controls:

- `boot_gate6_avbtool.img` → PASS
- `boot_b.full.bin` (stock) → PASS
- old `boot_kernel_payload_avb.img` → FAIL (12 checks) — negative control

The test is called from gate 6 in `validate.py`, so `run_regression.py` covers
it. Current regression: gates 1–7 PASS, gate 8 FAIL (no `UNIXNU:`/`DARWINBOOT:`).

## Hardware cycle

Cycle `20261129-020842-AVBTOOL-FOOTER` wrote `boot_gate6_avbtool.img` to
`boot_a` with the one-try `misc` marker. Android returned on slot B with
`boot_completed=1`, `boot_b` unchanged (`9af73f3d…`) and `fallback_ok=true`.
The classified stage is still `rpmb_read`: `cert_key` runs but
`sprd_get_all_imgversion()`/`img_ver[]` and AVB never appear, with no
`UNIXNU:`/`DARWINBOOT:` markers. Correct AVB metadata is necessary but not
sufficient to clear this board's current key/RPMB stop.
