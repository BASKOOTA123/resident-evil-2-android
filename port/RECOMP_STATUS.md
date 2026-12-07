# Resident Evil 2 Android — Port Status & Verification Ledger

Target build: **Resident Evil 2 / Biohazard RE:2** (PC Steam, DirectX 11 non-RT branch, AppID `883710`, `re2.exe` `150.7 MB` PE32+ x86-64, timestamp `2023-07-05`, `re_chunk_000.pak` `23.0 GB`).

## Architecture
- **CPU**: Clean-room on-device x86-64 → ARM64/x86-64 Cranelift Lazy JIT (`jit/`, `libre2jit.a`, `re2jit-v1`), `iced-x86` decoder with automatic `MAX_INSNS = 4096` chunk splitting for RE Engine's 455–579 KB reflection functions, persistent disk code cache (`re2jit-v1-<arch>-<sha16>.bin`), W^X 4 MiB slabs, Win64 SEH (`eh64.c`) + cross-frame `setjmp`/`longjmp`.
- **Graphics**: Direct3D 11 + DXGI → DXVK-Native 1.9.2b (`gfx/dxvk/`, `gfx/hp_d3d11.cpp`) → Vulkan (`d3d11.floatControls = False` on Qualcomm proprietary driver, fence-based `DxvkGpuEvent`, opaque swapchain present alpha, cached `IDXGIFactory1`, `libadrenotools` custom Vulkan driver + Adreno-6xx Auto-Turnip loader).
- **Audio**: WASAPI (`runtime/src/wasapi.c`) → SDL3 low-latency stereo float stream (`AAudio` on Android).
- **Input**: XInput 1.3/1.4 (`runtime/src/xinput.c`) + Win32 Raw Input (`runtime/src/user32.c`), hardware gamepads (auto-hide overlay) + RE2 touch overlay (`PadView.java` with 4-way D-Pad quick weapons).
- **Win64 Compatibility (`runtime/src/re2_compat.c`, `steam.c`, `k32_file.c`)**:
  - Transparent in-memory SteamStub 3.1 OEP restore (`0x149b87310 → 0x1457afcbc`, `code_sz = 0`, original EXE untouched on disk).
  - ABI-exact `CONCRT140.dll` `_Concurrent_queue_base_v4` (invoking guest `vtable[1]` `_Copy_item` and `vtable[2]` `_Assign_and_destroy_item`).
  - `amd_ags_x64.dll` (`AGS_NO_AMD_DRIVER_INSTALLED`), `SETUPAPI`, `HID`, `D3DKMT*`, `DINPUT8`, `IMM32`, `WINHTTP`, `CRYPT32`, `PROPSYS`, missing UCRT (`__stdio_common_v[w]sscanf`, `_wcslwr`, `_wcsupr`, `wcsncat[_s]`, `_itow_s`, math/fpclass helpers).
  - Read-only-safe `game_overlay` copy-on-write redirection (`re2_config.ini` persists under `<userdir>/game_overlay/`).
  - Offline `ISteamRemoteStorage014` save persistence (`./win64_save/data00-128.bin` → `Android/media/ch.plum.re2recomp/saves/`).

## Verification Ledger

### Host-Verified (Linux x86-64, Xvfb 1280×720, Mesa Lavapipe)
| Milestone | Status | Evidence |
|---|---|---|
| SteamStub 3.1 OEP restore + PE32+ load (`314,114` `.pdata` functions) | PASS | `boot12`–`boot20`: `0x149b87310 → 0x1457afcbc` |
| RE Engine init + `re_chunk_000.pak` mount + WASAPI 48 kHz float audio | PASS | `boot11`–`boot20`: `[wasapi] Initialize: 2 ch 32-bit float`, live menu SFX peaks (`0.18`–`0.31`) |
| Health Warning & `RE ENGINE` Moon/Hand boot logo | PASS | `docs/images/host-re-engine-logo.jpg` |
| First-run wizard (Initial Settings, Autosave, Brightness, Screen Area, RE NET) | PASS | `docs/images/host-initial-settings.jpg`, full XInput navigation |
| Real-time 3D Character Select (Leon S. Kennedy / Claire Redfield in rain-lit Gas Station Jeep) | PASS | `docs/images/host-leon-menu-3d.jpg` |
| Difficulty Select (`ASSISTED / STANDARD / HARDCORE`) & New Game load | PASS | `docs/images/host-difficulty-select.jpg`, `55,000+` JIT functions compiled, `61` unique compute shaders, `104` draws / `118` compute dispatches / `35` render passes per frame |
| 3D Opening / Gas Station frames on host | BLOCKED BY LAVAPIPE | Host Debian Bookworm Mesa 22.3 LLVMpipe software shader JIT segfaults (`guest_fn=0+0`, non-guest Vulkan worker thread) during the 118-dispatch opening cutscene; requires real hardware Vulkan GPU verification on Android |

### Android ARM64 Hardware Verification
| Milestone | Status | Evidence |
|---|---|---|
| Clean-room ARM64 APK build (`0` lifted symbols, `0` LRCPC2, 16-KiB PT_LOAD, v3 signed, no v4 `.idsig`) | PASS | `out/ResidentEvil2-Android-Lazy-0.1.0.apk` (`6.6 MB`, SHA-256 `ed033bc73f972c70910dfecb0700986784bd307375d351b3a40287670d7f05ac`) |
| Clean-tree repository audit (`0` game files/binaries/secrets) | PASS | `python3 tools/audit_clean_tree.py` (`AUDIT PASS`) |
| Real Android hardware boot → Launcher → 3D Main Menu → 3D Gas Station Gameplay | PENDING | Must be verified on physical ARM64 Android hardware (e.g. Adreno 730 / 830 / Mali) before public GitHub/Plum Hub release |
