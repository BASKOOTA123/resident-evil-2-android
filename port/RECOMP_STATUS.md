# Resident Evil 2 Android — Port Status & Verification Ledger

Target build: **Resident Evil 2 / Biohazard RE:2** (PC Steam, DirectX 11 non-RT branch, AppID `883710`, `re2.exe` `150.7 MB` PE32+ x86-64, timestamp `2023-07-05`, `re_chunk_000.pak` `23.0 GB`).

## Architecture
- **CPU**: Clean-room on-device x86-64 → ARM64/x86-64 Cranelift Lazy JIT (`jit/`, `libre2jit.a`, `re2jit-v3`), `iced-x86` decoder with automatic `MAX_INSNS = 4096` chunk splitting for RE Engine's 455–579 KB reflection functions, ARM64 x86-TSO acquire/release ordering default ON (`RSP`-only stack exemption so `RBP` heap pointers and `RIP`-relative globals stay TSO-ordered, `PAUSE` emits `fence()`), persistent disk code cache (`re2jit-v3-<arch>-<sha16>.bin`, auto-cleaning older cache versions), W^X 4 MiB slabs, Win64 SEH (`eh64.c`) + cross-frame `setjmp`/`longjmp`.
- **Graphics**: Direct3D 11 + DXGI → DXVK-Native 1.9.2b (`gfx/dxvk/`, `gfx/hp_d3d11.cpp`) → Vulkan (`d3d11.floatControls = False` and `d3d11.relaxedBarriers = True` on Qualcomm proprietary drivers, Qualcomm proprietary mega-compute uber-shader guard for `≥ 200 KB` SPIR-V dispatches, fence-based `DxvkGpuEvent`, opaque swapchain present alpha, cached `IDXGIFactory1`, `libadrenotools` custom Vulkan driver + Adreno-6xx Auto-Turnip loader with verified Turnip fallback check).
- **Audio**: WASAPI (`runtime/src/wasapi.c`) → SDL3 low-latency stereo float stream (`AAudio` on Android, adaptive queue cap `max(4 periods, 3× dev_frames)` + automatic non-low-latency fallback).
- **Input**: XInput 1.3/1.4 (`runtime/src/xinput.c`) + Win32 Raw Input (`runtime/src/user32.c`), hardware gamepads (auto-hide overlay) + RE2 touch overlay (`PadView.java` with non-overlapping 4-way D-Pad quick weapons, left stick, right-side drag look, aim/fire/interact/inventory/pause).
- **Win64 Compatibility (`runtime/src/re2_compat.c`, `k32_sync.c`, `steam.c`, `k32_file.c`)**:
  - Transparent in-memory SteamStub 3.1 OEP restore (`0x149b87310 → 0x1457afcbc`, `code_sz = 0`, original EXE untouched on disk).
  - ABI-exact `CONCRT140.dll` `_Concurrent_queue_base_v4` (invoking guest `vtable[1]` `_Copy_item` and `vtable[2]` `_Assign_and_destroy_item`).
  - Clean-room Media Foundation COM shim (`IMFAttributes`, `IMFMediaType`/`IMFAudioMediaType`, `IMFByteStream`, `IMFSourceReader` EOS, `IMFDXGIDeviceManager`) + clean `DXGI_ERROR_UNSUPPORTED` for `D3D11_CREATE_DEVICE_VIDEO_SUPPORT`.
  - Full SRW lock support including `TryAcquireSRWLockShared` / `RtlTryAcquireSRWLock*`.
  - `amd_ags_x64.dll` (`AGS_NO_AMD_DRIVER_INSTALLED`), `SETUPAPI`, `HID`, `D3DKMT*`, `DINPUT8`, `IMM32`, `WINHTTP`, `CRYPT32`, `PROPSYS`, missing UCRT (`__stdio_common_v[w]sscanf`, `_wcslwr`, `_wcsupr`, `wcsncat[_s]`, `_itow_s`, math/fpclass helpers).
  - Read-only-safe `game_overlay` copy-on-write redirection (`re2_config.ini` persists under `<userdir>/game_overlay/`).
  - Full offline async `ISteamRemoteStorage014` save persistence (`FileWriteAsync`, `FileReadAsync`, `FileReadAsyncComplete`, MSVC `CCallbackBase` `Run()` dispatch + `ISteamUtils::IsAPICallCompleted`/`GetAPICallResult`) saving visibly under `Android/media/ch.plum.re2recomp/saves/`.

## Verification Ledger

### Host-Verified (Linux x86-64, Xvfb 1280×720, Mesa Lavapipe)
| Milestone | Status | Evidence |
|---|---|---|
| SteamStub 3.1 OEP restore + PE32+ load (`314,114` `.pdata` functions) | PASS | `boot12`–`boot20`: `0x149b87310 → 0x1457afcbc` |
| RE Engine init + `re_chunk_000.pak` mount + WASAPI 48 kHz float audio | PASS | `boot11`–`boot20`: `[wasapi] Initialize: 2 ch 32-bit float`, live menu SFX peaks (`0.18`–`0.31`) |
| Health Warning & `RE ENGINE` Moon/Hand boot logo | PASS | `docs/images/host-re-engine-logo.jpg` |
| First-run wizard (Initial Settings, Autosave, Brightness, Screen Area, RE NET) | PASS | `docs/images/host-initial-settings.jpg`, full XInput navigation |
| Real-time 3D Character Select (Leon S. Kennedy / Claire Redfield in rain-lit Gas Station Jeep) | PASS | `docs/images/host-leon-menu-3d.jpg` |
| Difficulty Select (`ASSISTED / STANDARD / HARDCORE`) & New Game load | PASS | `docs/images/host-difficulty-select.jpg`, `55,000+` JIT functions compiled, `61` unique compute shaders |

### Android ARM64 Hardware Verification (AYN Odin3 · Snapdragon 8 Elite · Adreno 830 · Android 15)
| Milestone | Status | Evidence |
|---|---|---|
| Clean-room ARM64 APK build (`0` lifted symbols, `0` LRCPC2, 16-KiB PT_LOAD, v3 signed, no v4 `.idsig`) | PASS | `out/ResidentEvil2-Android-Lazy-0.2.1.apk` (`6.6 MB`, SHA-256 `b3bd77c88f164dc3f95b9c6ebc2a97601910fa345170d98d86e2b6535f615266`) |
| Clean-tree repository audit (`0` game files/binaries/secrets) | PASS | `python3 tools/audit_clean_tree.py` (`AUDIT PASS`) |
| Bilingual Launcher (German locale auto-detect, SD-card target, Vulkan driver selector + `.zip/.so` import, Clear Cache, Copy Log) | PASS | `docs/images/android-launcher-de.jpg` |
| On-device ARM64 Cranelift Lazy JIT (`re2jit-v3` with default ARM64 TSO) + automatic stale cache cleanup | PASS | Odin3 `v0.2.0`: `re2jit-v2` auto-removed, `284 MB` `re2jit-v3` compiled & warm-reloaded |
| Boot → Setup Wizard → Real-time 3D Leon Character Select (`121 fps`) → Opening Trucker Cutscene (`60–88 fps`) | PASS | `docs/images/android-leon-menu-3d.jpg`, `docs/images/android-cutscene-3d.jpg`, zero visual artifacts |
| Live 3D Gas Station Gameplay (exterior rain/reflections/shadows + MIZOIL interior dynamic volumetric flashlight) | PASS | `docs/images/android-gas-station-3d.jpg`, `docs/images/android-gas-station-pad.jpg`, `docs/images/android-gas-station-flashlight.jpg` · **`52.5 fps` displayed (SurfaceFlinger)** at 720p Low |
| Live Controls (left stick movement, right-side drag camera look, `A` door interact, `Start` pause, hardware gamepad auto-hide) | PASS | Verified on Odin3: walked to & opened MIZOIL door into dark store interior, camera pan & pause menu working |
| Audio (WASAPI → SDL3 AAudio 48 kHz 2ch float low-latency) | PASS | Steady-state gameplay peaks `0.06–0.38`, `0 of 1000 blocks short` |
| Offline Async Saves (`FileWriteAsync` / `FileReadAsync` / `FileReadAsyncComplete` + `CCallbackBase`) | PASS | Verified on Odin3 `v0.2.0`: autosaved & verified `data00-1.bin` (`4,680 B`), `data000.bin` (`662,988 B`), `data021Slot.bin` (`1,120 B`) with zero `Failed to save game.` popup; `v0.2.1` strips leading `.` so saves appear as `win64_save_*.bin` |
| `v0.2.1` `:game` process isolation + visible `win64_save_*.bin` cold-restart `Continue` verification | BUILT / INSTALLED | `v0.2.1` verified launching isolated `ch.plum.re2recomp:game` on Odin3; full cold-restart `Continue` & non-Adreno-830 (Adreno 6xx/7xx, Mali) checks pending next hardware pass |
