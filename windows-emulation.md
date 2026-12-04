# Windows Emulation & Virtual Devices

> **Scope:** community-developed console emulators and operating-system virtualisation on Windows, with one controller requirement: the **DualSense 5** must work directly on the host and through **Sunshine (host) → Moonlight (client)**.
>
> **Research snapshot:** 4 December 2026. Compatibility changes rapidly. Experimental projects are not promises that a whole console library will run.

## 1. DualSense: two distinct input paths

Local support and streamed support are separate problems. An emulator detecting a physical controller does not prove it will detect Sunshine's virtual controller.

### Local play

1. Connect the DualSense by USB first; test Bluetooth only after USB works.
2. Prefer the emulator's SDL, GameInput or native PlayStation input backend. Select the DualSense and map it once.
3. If an emulator accepts only XInput, use **Steam Input** or **DS4Windows** to expose a virtual Xbox 360 pad. Do not run two translation layers simultaneously; duplicate inputs and confusing prompts may result.
4. Basic buttons, sticks, triggers and sometimes rumble are realistic expectations. Adaptive triggers, speaker, headset jack, touchpad gestures and advanced haptics are not universal.

Tools:
- [SDL GameControllerDB](https://github.com/mdqinc/SDL_GameControllerDB) — community mappings for SDL applications.
- [DS4Windows](https://github.com/Ryochan7/DS4Windows) — optional controller translation/configuration for apps needing virtual XInput.
- [Steam Input](https://partner.steamgames.com/doc/features/steam_controller) — remapping and virtual-controller support.

### Remote play: DualSense → Moonlight → Sunshine → emulator

The controller is connected to the **Moonlight client**. Moonlight sends input to Sunshine; Sunshine creates a virtual gamepad on the **host**; the emulator reads that virtual device.

- Keep Sunshine controller input enabled; start with automatic gamepad selection.
- Current Sunshine documentation lists generic, DS4, DS5, Switch Pro, Xbox 360, Xbox One and Xbox Series virtual gamepad types. Availability depends on host OS and virtual-gamepad driver.
- On Windows, Sunshine's newer **Virtual HID Broker** path supports richer device types, including DS5, but requires an active licence. The legacy **ViGEmBus** path is limited to Xbox 360 and DS4-style emulation; it does not provide a full virtual DualSense.
- With legacy ViGEmBus, choose X360 or DS4 and accept that the emulator sees a translated pad. X360 is usually the broadest compatibility fallback.
- Moonlight PC supports multiple gamepads. Android behaviour depends on Android's controller mapping, device and OS; test the exact DualSense/client combination.
- A community Moonlight fork advertises extended DualSense features, but treat it as optional. Basic gamepad input is the baseline, not adaptive-trigger or full haptic passthrough.

References:
- [Sunshine feature compatibility](https://docs.lizardbyte.dev/projects/sunshine/latest/index.html)
- [Sunshine controller configuration](https://docs.lizardbyte.dev/projects/sunshine/latest/md_docs_2configuration.html)
- [Official Moonlight setup guide](https://github.com/moonlight-stream/moonlight-docs/wiki/Setup-Guide)
- [Moonlight Nonary Extended community fork](https://github.com/verusferro/moonlight-nonary-extended)

**Meaning of “DualSense supported” in the table:** ordinary gamepad inputs are accepted directly or through standard mapping. It does not promise adaptive triggers, advanced haptics, speaker, microphone or touchpad feature parity.

## 2. Console emulator shortlist

Use **RetroArch** for older 2D systems and N64, then dedicated standalone emulators where they offer better system-specific support.

| Original system | Recommended emulator | DualSense locally | Sunshine → Moonlight | Notes |
|---|---|---|---|---|
| Nintendo NES | [RetroArch](https://www.retroarch.com/) + **Mesen** core | Yes, SDL/controller mapping | Yes, standard virtual pad | Shared RetroArch profile works well. |
| SNES | RetroArch + **Snes9x** core | Yes, SDL/controller mapping | Yes, standard virtual pad | Map shoulder buttons to SNES L/R. |
| Game Boy Color | RetroArch + **Gambatte** core | Yes, SDL/controller mapping | Yes, standard virtual pad | D-pad and face buttons suffice. |
| Game Boy Advance | [mGBA](https://mgba.io/) or RetroArch + mGBA core | Yes, SDL/controller mapping | Yes, standard virtual pad | mGBA is also a good standalone option. |
| Nintendo 64 | RetroArch + **Mupen64Plus-Next** core | Yes, remapping required | Yes, standard virtual pad | N64 C-buttons need a deliberate layout. |
| GameCube | [Dolphin](https://dolphin-emu.org/) | Yes, SDL mapping | Yes, standard virtual pad | Configure a GameCube controller profile. |
| Wii | Dolphin | Yes, mapping; motion emulation separate | Yes, standard pad; motion needs extra setup | DualSense gyro is not automatically a perfect Wii Remote. |
| Nintendo Switch | [Eden](https://eden-emu.dev/) | Yes, standard mapping; test current build | Yes, standard virtual pad; test current build | Active open-source emulator; compatibility varies by title/build. Use only game data, keys and firmware you are legally entitled to use. |
| Nintendo DS | [melonDS](https://melonds.kuribo64.net/) | Yes, map controls; touchscreen separate | Yes, gamepad plus mouse/touch for lower screen | Stylus interactions need a mouse/touch mapping. |
| Nintendo 2DS | [Azahar](https://azahar-emu.org/) | Yes, standard mapping | Yes, standard virtual pad | 2DS runs the 3DS software family; use the 3DS emulator. |
| Nintendo 3DS | Azahar | Yes, standard mapping | Yes, standard virtual pad | Map C-stick and touchscreen separately where needed. |
| Original Xbox | [xemu](https://xemu.app/) | Yes, SDL3; map if needed | Yes, standard virtual pad | xemu documents broad SDL gamepad support; emulates original Xbox controller input. |
| Xbox 360 | [Xenia](https://github.com/xenia-project/xenia) / [Xenia Canary](https://github.com/xenia-canary/xenia-canary) | Usually via XInput translation; test build | Yes, Sunshine X360 virtual pad fallback | Steam Input or DS4Windows can translate if direct input fails. |
| Xbox One | [WinDurango](https://github.com/WinDurango/WinDurango), experimental | No dependable verified DS5 path; XInput translation may help | Only if a specific title and its input layer work | Compatibility/translation layer, **not** a mature general-purpose Xbox One emulator. Published playable list is small. |
| Xbox Series X/S | [XSEmu](https://github.com/zortos293/XSEmu), experimental | Not established | Not established | As of 4 Dec 2026 its README says the general Core is being rebuilt and no Core ships. Not a working general Series emulator. |
| PlayStation 1 | [DuckStation](https://duckstation.org/) | Yes, SDL/native mapping | Yes, standard virtual pad | Excellent standalone PS1 choice. |
| PlayStation 2 | [PCSX2](https://pcsx2.net/) | Yes, SDL; enable DualShock/DualSense Enhanced Mode where available | Yes, standard virtual pad | PCSX2 recommends SDL and documents enhanced DualSense support. |
| PlayStation 3 | [RPCS3](https://rpcs3.net/) | Yes, configure pad handler and mapping | Yes, standard virtual pad; verify handler | Some games expect pressure-sensitive or motion-capable original input. |
| PlayStation 4 | [shadPS4](https://github.com/shadps4-emu/shadPS4) | Yes, SDL-based input; test build | Yes, standard virtual pad; test build | Early emulator; booting is not the same as stable, complete gameplay. |
| PlayStation 5 | [KytyPS5](https://github.com/KytyPS5/KytyPS5), experimental | Not established as reliable | Not established | Early-stage project; compatibility, performance and input support vary by build. Not a practical PS5 replacement. |
| PSP | [PPSSPP](https://www.ppsspp.org/) | Yes, standard controller support | Yes, standard virtual pad | Mature and controller-friendly. |
| PS Vita | [Vita3K](https://vita3k.org/) | Yes, standard mapping; per-game mapping may be needed | Yes, standard virtual pad | Experimental; compatibility varies by title. |

### Why this combination?

- RetroArch provides one frontend/profile for NES, SNES, GB, GBC, GBA and N64.
- Dolphin specialises in GameCube/Wii.
- Azahar handles both 2DS and 3DS software; no separate 2DS emulator is needed.
- Later console generations need dedicated projects and have much less uniform compatibility.
- An emulator may label the controller “Xbox 360” or “Standard Controller” even when the physical device is a DualSense. Translation is not a failure; it is often how the console's expected input is reproduced.

## 3. Android and Linux virtual devices

These are operating-system environments, not console emulators.

| Guest system | Recommended route | DualSense locally | Sunshine → Moonlight | What it is |
|---|---|---|---|---|
| Android | [Android Studio Emulator (AVD)](https://developer.android.com/studio/run/emulator) | Windows detects controller; test app/game input inside AVD | Sunshine forwards a virtual pad to host; guest receipt depends on AVD input support | Best for Android app development/testing, not a perfect physical-phone replacement. |
| Android desktop-style | [Waydroid](https://waydro.id/) on Linux | Depends on Linux host input stack and Waydroid integration | Possible when streaming Linux desktop; verify inside container | Runs Android in a Linux container, not conventional hardware emulation; not Windows-native. |
| Linux | [Hyper-V](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/), [QEMU](https://www.qemu.org/) or [VirtualBox](https://www.virtualbox.org/) | Host sees DualSense; guest needs virtual pad or USB passthrough | Guest receives input only if VM exposes/configures it | Full Linux VM. WSL2 is useful for development but is not a full desktop-machine emulator. |

For a full Linux guest on Windows, start with Hyper-V if your Windows edition supports it, or VirtualBox for a simpler desktop workflow. Use QEMU when you need more control over virtual hardware. Do not expect a guest to inherit the physical DualSense automatically; configure a virtual controller or USB passthrough and test inside the guest.

## 4. Sunshine configuration and validation

### Recommended test order

1. Pair DualSense with Moonlight client; use USB for the first test.
2. Keep Sunshine controller input enabled.
3. Begin with automatic gamepad selection.
4. On Windows, identify the virtual gamepad driver Sunshine is using. Virtual HID Broker supports richer types but requires an active licence; legacy ViGEmBus is limited to X360/DS4-style virtual devices.
5. Launch a simple RetroArch game. Confirm one physical button causes exactly one in-game action.
6. Repeat with Dolphin, PCSX2, RPCS3 and other standalone emulators. Save separate profiles only when needed.
7. Test reconnect, Bluetooth latency and rumble separately.

### Example Sunshine settings

These are examples, not blind copy-paste instructions. Choose only a type supported by your installed Sunshine version and virtual gamepad driver.

~~~ini
# Sunshine configuration
controller = enabled
gamepad = auto
~~~

If your Windows Sunshine build/driver supports a DS5 virtual device:

~~~ini
controller = enabled
gamepad = ds5
~~~

If using the legacy ViGEmBus route on Windows, use a supported fallback:

~~~ini
controller = enabled
gamepad = x360
~~~

Restart Sunshine after changing configuration. Check its log and Windows' game-controller panel to verify the virtual device. If the emulator sees no controller, fix the host virtual-device layer before changing emulator mappings.

### Acceptance checklist

- [ ] DualSense works over USB directly on Windows.
- [ ] DualSense works over Bluetooth directly on Windows.
- [ ] RetroArch sees one controller and maps buttons correctly.
- [ ] A standalone SDL-based emulator sees one controller.
- [ ] Moonlight client sees the DualSense.
- [ ] Sunshine creates the expected virtual gamepad on Windows.
- [ ] Emulator sees that virtual pad during streaming.
- [ ] No duplicate inputs or stuck buttons.
- [ ] Rumble works where emulator and virtual-device path support it.
- [ ] Touchscreen, stylus, gyro and motion controls are separately mapped where needed.

## 5. Hardware reality check

The workstation target in this repository is **Ryzen 7 2700, 24 GB DDR4 and GTX 1050 Ti 4 GB**.

- **Comfortable starting territory:** NES through GBA, PS1, PSP and many N64 titles.
- **Often reasonable, title-dependent:** SNES, GameCube, Wii, DS/3DS, PS2 and original Xbox. Some titles/settings need compromises.
- **Demanding and highly variable:** Switch and PS3. Performance depends on game, emulator maturity, CPU thread performance, graphics API and driver.
- **Not a sensible target on this GPU:** demanding PS4/PS5 titles. An experimental emulator booting a game does not mean this PC can run it well.
- Xbox One and Series X/S are not realistic general-purpose targets here; current community projects are compatibility research, not mature full-library emulators.

The GTX 1050 Ti's 4 GB VRAM is the clearest limitation for newer systems. Controller compatibility does not imply sufficient CPU/GPU headroom.

## 6. Legal and safety notes

- Emulator software, game images, firmware, keys, BIOS files and system software are separate things. Use only dumps and system files you are legally entitled to use, and follow each project's documentation.
- Download from official project sites or the official repositories linked above. Avoid “all-in-one emulator packs”, repacks, BIOS bundles and sites bundling unknown executables.
- Never disable antivirus to run an emulator installer.
- Be sceptical of sites advertising complete Xbox One, Xbox Series or PS5 compatibility.

## 7. Primary documentation and project status

- [Sunshine latest documentation](https://docs.lizardbyte.dev/projects/sunshine/latest/index.html)
- [Sunshine gamepad configuration](https://docs.lizardbyte.dev/projects/sunshine/latest/md_docs_2configuration.html)
- [Moonlight setup guide](https://github.com/moonlight-stream/moonlight-docs/wiki/Setup-Guide)
- [PCSX2 controller documentation](https://pcsx2.net/docs/configuration/controllers/)
- [xemu controller documentation](https://xemu.app/docs/controller/)
- [Azahar official project](https://azahar-emu.org/)
- [Eden official project](https://eden-emu.dev/)
- [WinDurango project status](https://github.com/WinDurango/WinDurango)
- [XSEmu project status](https://github.com/zortos293/XSEmu)
- [shadPS4 project status](https://github.com/shadps4-emu/shadPS4)
- [KytyPS5 project status](https://github.com/KytyPS5/KytyPS5)

---

**Practical recommendation:** install RetroArch, Dolphin, PCSX2, DuckStation, PPSSPP, melonDS, Azahar, xemu and RPCS3 first. Validate DualSense locally and through Sunshine/Moonlight with those. Add Eden, Xenia, Vita3K and experimental PS4/PS5/Xbox One/Series projects only after the basic controller pipeline is reliable.
