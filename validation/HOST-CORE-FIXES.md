# Ajustes locais no core UniXNU para o build hawaii (29/11/2026)

O working tree `/home/luan/unixnu/UniXNU` está sujo (muitas mudanças locais
preexistentes). Estes dois ajustes foram feitos em `scripts/unixnu/firmware.py`
para o gate 5 e precisam ser reaplicados se o core for atualizado:

1. **Toolchain CLANGDWARF**: o core hardcoded `-t CLANGPDB`. Agora lê o sufixo
   do `fd` em `board.toml`:
   ```python
   toolchain = 'CLANGDWARF' if 'CLANGDWARF' in fw.get('fd', '') else 'CLANGPDB'
   command = ['build', ..., '-t', toolchain, ...]
   ```
   Outros boards continuam em CLANGPDB.

2. **Campos `{mu_plus}` / `{mu_oem_sample}`**: o `fields` do `format()` só
   continha `uefi`/`edk2`/`tree`, então o `board.toml` canônico quebrava com
   `KeyError`. Agora resolve para os subdiretórios do checkout Mu-Silicium:
   ```python
   fields = {..., 'mu_plus': str(uefi / 'Common/Mu'),
             'mu_oem_sample': str(uefi / 'Common/Mu_OEM_Sample')}
   ```
   O `board.toml` do worktree permanece com a forma canônica `{mu_plus}` /
   `{mu_oem_sample}` (commit `64f0f84`, push para `origin/main`).

3. **Corrupção do feed mu_basecore**: `out/feeds/mu_basecore-8f10084c` estava
   com diretórios ilegíveis (`EXT4-fs ... No space for directory leaf checksum`,
   `Bad message`). Recuperado por `git clone --no-hardlinks` do próprio checkout
   corrompido + `git checkout cfb93724…` + `git submodule update --init --depth 1`.
   Disk root está em 91% (9.1 G livres) — monitorar.

Resultado: `Build/hawaiiPkg/DEBUG_CLANGDWARF/FV/SILICIUM_UEFI.fd` 4194304 bytes,
sha256 `e7ef52e2fa2a293e448c6c6b281064544e1d88db9fab070f60f6e76269e4f119`.
Log: `validation/gate5-firmware-clangdwarf.log`.

4. **Build do kernel: `_arm64_platform_sleep_hook`**: o `ld` falhava com
   `Undefined symbols for architecture arm64: _arm64_platform_sleep_hook`,
   referenciado por `__ZN6ArmCpu5startEP9IOService` em `libArmCpu.a`.
   O driver `drivers/ArmCpu` (submodule `5f370269`, branch
   `feat/platform-sleep-wake`) declara o ponteiro como `weak_import` e espera
   que um patch XNU forneça o storage em `osfmk/arm64/cpu.c`, mas nenhum patch
   do perfil `ipados-17.7.11-21H461` define o símbolo. Adicionado em
   `.cache/xnu-work/osfmk/arm64/cpu.c`:
   ```c
   void (*arm64_platform_sleep_hook)(boolean_t) = NULL;
   ```
   Também foi necessário restaurar dois test vectors do submodule
   `refer/corecrypto-2023` (`git checkout --`) e limpar um `vfs_conf.o` obsoleto
   de uma build anterior com `XNU_SOURCE_MOCKFS=1` (`rm` + marcador `0`).

   Reaplicar se o core/tree for recriado antes de reexecutar `./unixnu kernel`.
