# Gaming PC Optimization Guide (AMD + NVIDIA)

A practical guide to tuning a modern Ryzen + GeForce gaming PC.
Every overclock value here is a **starting point**: your silicon is different, always test stability.

> **Golden rule:** change one thing at a time, measure it, keep it only if it's better.

---

## Table of contents

1. [My system](#1-my-system)
2. [How to benchmark](#2-how-to-benchmark)
3. [CPU or GPU bound?](#3-cpu-or-gpu-bound)
4. [Power plan (Benchy)](#4-power-plan-benchy)
5. [CPU: PBO + Curve Optimizer](#5-cpu-pbo--curve-optimizer)
6. [RAM overclocking](#6-ram-overclocking)
7. [BIOS: other settings](#7-bios-other-settings)
8. [Windows](#8-windows)
9. [GPU overclocking](#9-gpu-overclocking)
10. [Resizable BAR: forcing it per game](#10-resizable-bar-forcing-it-per-game)
11. [Applications](#11-applications)

---

## 1. My system

| Part | Model |
|---|---|
| CPU | AMD Ryzen 7 9800X3D |
| Motherboard | MSI X870 Gaming Plus WiFi |
| RAM | 2×16 GB DDR5 Corsair (6000 CL30 kit, running 6200 CL28 @ 1.55 V) |
| GPU | NVIDIA RTX 4070 Ti |
| Storage | Samsung 990 PRO 2 TB NVMe |
| Monitor | 1080p 300 Hz |
| OS | Windows 11 Pro |

Currently **top 62 on 3DMark Time Spy** with this setup: [see the result](https://www.3dmark.com/spy/62987913).

---

## 2. How to benchmark

- **Tools:** [CapFrameX](https://www.capframex.com/) or [PresentMon](https://github.com/GameTechDev/PresentMon) in-game; Unigine Superposition / 3DMark Time Spy / Cinebench for quick synthetic tests.
- **Same scene, same settings, same duration**, at least **2–3 runs** per configuration.
- Look at **1% lows and frametime consistency**, not only average FPS.
- **Uncap FPS while testing** (in-game limiter, NVIDIA limiter, RTSS, V-Sync off).

---

## 3. CPU or GPU bound?

This decides which tweaks actually matter in a given game.

Uncap FPS, play a real match, watch GPU usage (MSI Afterburner / RTSS overlay):

| GPU usage | Meaning | What helps |
|---|---|---|
| **95–100%** | GPU-bound | GPU overclock, lower GPU-heavy settings, DLSS |
| **Well below 95%** | CPU-bound | CPU / RAM tuning. GPU tweaks do almost nothing |

The same PC can be CPU-bound in one game and GPU-bound in another.

---

## 4. Power plan (Benchy)

A custom power plan made by me. It keeps the CPU from downclocking/parking and disables power saving on PCIe/USB.

> **When NOT to use it:** if you have the **AMD chipset drivers installed** *and* **C-States On + PSS Support On** in the BIOS, don't use this plan. Keep the default plan installed by the chipset driver: it's designed to work with those features.
> This plan is meant for setups with **C-States / PSS turned off** (see [section 7](#7-bios-other-settings)).

### Import it

1. Download the [`powerplan`](powerplan) folder (`Benchy.pow` + `Import-PowerPlan.bat`).
2. Double-click **`Import-PowerPlan.bat`** and accept the admin prompt.
3. It imports the plan, activates it, and shows the active plan to confirm.

Manual alternative (admin terminal, in the folder containing the file):

```bat
powercfg /import "Benchy.pow" 140c6262-a6fb-4583-9e3a-a3b68735f659
powercfg /setactive 140c6262-a6fb-4583-9e3a-a3b68735f659
```

Go back to Windows default (Balanced):

```bat
powercfg /setactive 381b4222-f694-41f0-9685-ff5bb260df2e
```

### Export your own plan

Admin terminal:

```bat
powercfg /getactivescheme
powercfg /export "MyPlan.pow" <GUID shown above>
```

---

## 5. CPU: PBO + Curve Optimizer

### What it is

Ryzen CPUs boost automatically: the higher the frequency, the more voltage they request, following a factory **voltage/frequency curve**. AMD sets that curve with a safety margin so every chip works, which means most CPUs get **more voltage than they actually need**.

Curve Optimizer **shifts that curve down** with a negative offset (each step ≈ 3–5 mV). The CPU then reaches the same frequency with less voltage, which means:

- **Less heat and power** for the same work.
- **Higher and longer boost**: Precision Boost is limited by temperature, power and current, so freeing headroom lets it clock higher on its own.
- On **X3D** chips (where classic overclocking is locked), it's the main way to gain performance.

It's not a classic overclock: you don't force a frequency, you let the CPU's own boost algorithm do more. The risk is **instability** if the offset is too aggressive (too little voltage for a given frequency), not hardware damage.

### How to do it (MSI BIOS, similar on other brands)

1. BIOS → **Advanced** → **AMD Overclocking** → accept the warning.
2. **Precision Boost Overdrive** → **Advanced**.
3. **PBO Limits:** Motherboard (or leave Auto).
4. **Max CPU Boost Clock Override:** `+200 MHz` (supported on 9800X3D, optional).
5. **Curve Optimizer** → **All Cores** → Sign: **Negative** → Magnitude: start at **15**.
6. Save, boot, test stability (below).
7. If stable, go down by 5 (20, 25, 30…). If unstable, go back up by 2–3 until stable.

Mine is a 9800X3D at **-28 all core**, stable. Many chips stop around -20, that's normal.

### Stability testing

- **OCCT** CPU test, *variable* load, 30–60 min.
- **Cinebench R23 / 2024**, multiple loops.
- **CoreCycler** (tests each core individually, the best tool to catch a single unstable core).
- **Real gaming + idle/desktop use.** Curve Optimizer instability often shows up at **idle or light load**: random reboots, freezes, or **WHEA errors** in Event Viewer (`Windows Logs → System`, source *WHEA-Logger*).

If one core is unstable, you can switch to **Per Core** and give that core a smaller offset.

---

## 6. RAM overclocking

### Step 1: EXPO

Enable **EXPO** in the BIOS (or XMP on Intel). Without it, DDR5 runs at a slow JEDEC default.

On Ryzen 7000/9000 there are two good options:

| Mode | Speed | UCLK | Notes |
|---|---|---|---|
| **1:1** (UCLK = MEMCLK) | **6000–6400 MT/s** | 3000–3200 MHz | The safe sweet spot. Lowest latency, works on almost every CPU/board |
| **2:1** (UCLK = MEMCLK / 2) | **~8000 MT/s** | ~2000 MHz | The memory controller runs at half speed, but the huge bandwidth compensates. Works well when the CPU, board and kit can hold it |

Avoid the in-between: e.g. 6800–7200 in 2:1 loses latency without enough bandwidth to make up for it.

8000 MT/s needs a capable board (2-DIMM boards like X870E Apex/Tachyon do it more easily than 4-DIMM boards), a good memory controller and a good Hynix A-die/M-die kit. Not every setup will get there.

### Step 2: Buildzoid's "low effort" Hynix timings

Most DDR5-6000 kits use **SK Hynix A-die or M-die** chips. Check yours with [ZenTimings](https://zentimings.protonrom.com/) or Thaiphoon Burner before applying these.

Buildzoid's easy timings for **single-rank (2×16 GB / 2×24 GB) Hynix kits at 6000 MT/s** on Ryzen 7000/9000 (updated version):

**Voltages**

| Setting | Value |
|---|---|
| VDDIO / MVDD / MVDDQ | 1.35 V |
| VSOC | 1.25 V |

**Timings**

| Timing | Value |
|---|---|
| tCL / tRCD / tRP | Keep your EXPO/XMP values |
| tRAS | 126 * |
| tRC | 68 |
| tWR | 48 |
| tREFI | 50000 |
| tRFC | 500 |
| tRFC2 | 400 |
| tRFC4 | 300 |
| tRTP | 12 |
| tRRD_L | 8 (some Hynix A-die really struggle with this one) |
| tRRD_S | 4 |
| tFAW | 20 |
| tWTR_L | 16 |
| tWTR_S | 6 |
| tRDRDSCL | 4 |
| tRDRDSC | 1 |
| tRDRDSD | Auto (dual rank only) |
| tRDRDDD | Auto (multi rank only) |
| tWRWRSCL | 4 |
| tWRWRSC | 1 |
| tWRWRSD | Auto (dual rank only) |
| tWRWRDD | Auto (multi rank only) |
| tWRRD | 2 |
| tRDWR | 16 |

**Other**

| Setting | Value |
|---|---|
| FCLK | 2000 MHz (see below) |
| UCLK DIV1 Mode | UCLK = MEMCLK (1:1) |
| Power Down Enable | Disabled |

\* tRAS used to be 30 in the original list, but it caused stability issues (and screen flickering when using the iGPU). According to Buildzoid, tRAS 126 has **no performance impact**, while a too-low tRAS can cause instability. AMD's memory controller also doesn't follow the JEDEC rule `tRC = tRAS + tRP`, so a low tRC still gains performance even with tRAS at 126.

Source: [Buildzoid, low effort single rank Hynix timings for Ryzen 7000 at 6000](https://www.patreon.com/buildzoid/posts/low-effort-rank-77403831).

### FCLK (Infinity Fabric)

FCLK is the clock of the **Infinity Fabric**, the link between the CPU cores and the memory controller. Higher FCLK = lower memory latency and more bandwidth between cores and RAM.

- On AM5, FCLK is **independent** from the memory clock: no need for a 1:1 ratio like on AM4. What must stay 1:1 is **UCLK = MEMCLK**.
- **2000 MHz** is the safe target with DDR5-6000/6400 and works on nearly every chip. This is what Buildzoid's list uses.
- **2100–2200 MHz** is possible on good CPUs and gives a small extra latency gain.
- **FCLK instability is sneaky:** instead of crashing, it often shows up as **WHEA errors** (Event Viewer → System → *WHEA-Logger*), audio crackles, USB disconnects or *lower* performance. If you see any WHEA error after raising FCLK, step back down.

#### The VSOC trade-off

VSOC feeds the SoC (memory controller + Infinity Fabric), and it pulls in two opposite directions:

- **Higher FCLK likes *lower* VSOC.** Too much VSOC actually makes the fabric less stable. To push FCLK higher (2100+), **lower VSOC** step by step and test.
- **Higher memory speed needs *more* VSOC.** The memory controller (UCLK) needs voltage to hold high speeds in 1:1, e.g. **6400 MT/s** often needs ~1.25–1.30 V where 6000 runs fine around 1.15–1.20 V.

So the goal is to find the **lowest VSOC that still holds your memory speed**, then push FCLK as high as it stays stable at that VSOC.
In practice: high memory speed in 1:1 → more VSOC → FCLK may need to stay at 2000. Lower memory speed → less VSOC → room for a higher FCLK.

Never go above **1.30 V VSOC** on AM5.

### Step 3: test stability

- **[Karhu RAM Test](https://www.karhusoftware.com/ramtest/)** (paid, the reference): let it reach at least **5000–10000%** coverage.
- **TestMem5** with the *anta777 absolut* or *1usmus v3* config: minimum 30 min, ideally 1–2 h.
- **Any error = not stable**: loosen a timing or adjust voltages. Unstable RAM can corrupt data silently, so don't skip this.
- After FCLK/VSOC changes, also check Event Viewer for **WHEA errors**.

Mine is a 6000 CL30 kit running stable at **6200 MT/s CL28 @ 1.55 V**.

> **Note:** the voltage needed depends on each kit, even between identical models. Mine needs **1.55 V** for 6200 CL28, but a similar kit might hold the same settings at **1.45 V**, or need more. Don't copy my voltage: start lower and only raise it until your kit is stable.
> Higher voltage also means more heat: keep RAM temps under **~50 °C** (check with HWiNFO) and add airflow on the sticks if needed, DDR5 gets unstable when it runs hot.

---

## 7. BIOS: other settings

| Setting | Recommended | Why |
|---|---|---|
| **Resizable BAR** (*Above 4G Decoding* + *Re-Size BAR Support*) | On | Needed for ReBAR. Verify in NVIDIA Control Panel → System Information |
| **Global C-State Control** | Off (test it) | C-States put idle cores to sleep. Waking them up adds a tiny latency. Off is *sometimes* better for frametime consistency |
| **PSS Support** | Off (test it) | Disables ACPI P-States (Windows-controlled frequency steps), the CPU stays at high clocks |
| **ASPM** (PCIe Active State Power Management) | Off | Stops PCIe devices (GPU, NVMe, NIC) from entering low-power link states |
| **iGPU** (Integrated Graphics) | Disabled | If your monitors are plugged into the graphics card, the iGPU is useless and only adds a device/driver |

Notes:
- C-States off / PSS off are **not always better**: results depend on the CPU, BIOS and game. Benchmark before/after. The downside is **higher idle power and temperatures**.
- If you turn C-States / PSS **off**, use the custom power plan ([section 4](#4-power-plan-benchy)).
- If you keep C-States / PSS **on**, keep the AMD chipset driver's default plan (see section 4).

**BIOS updates:** newer AGESA can improve memory compatibility and stability. **Write down all your settings before flashing**: an update resets everything (Curve Optimizer, EXPO, timings, fan curves).

---

## 8. Windows

### Option A: custom Windows build

Instead of tweaking stock Windows by hand, you can install a pre-optimized build such as **[ReviOS](https://revi.cc/)**, **[AtlasOS](https://atlasos.net/)** or **VainOS**. They remove bloat and background services and apply most of the tweaks below for you.

Things to know:
- Only download from the **official project site**. Random ISOs can contain malware.
- Some builds remove Windows Update / Defender: you trade security for performance, decide knowingly.
- Check **anti-cheat compatibility** (Vanguard, FACEIT, etc.) for the games you play.
- AtlasOS and ReviOS install via a **playbook** (AME Wizard) on top of a clean official Windows install.

### Option B: tweak stock Windows

| Setting | Where | Recommended |
|---|---|---|
| Power plan | See [section 4](#4-power-plan-benchy) | Benchy / custom plan |
| Hardware-accelerated GPU scheduling (HAGS) | Settings → Display → Graphics | On |
| Game Mode | Settings → Gaming | On |
| Game DVR / background recording | Settings → Gaming → Captures | Off |
| Mouse acceleration ("Enhance pointer precision") | Mouse settings | Off |
| Fast Startup | Power options | Off |
| Startup apps | Task Manager → Startup | Disable what you don't need |
| Memory Integrity / VBS | Windows Security → Core isolation | Off = a few % more FPS. Security trade-off |
| TRIM (SSD) | `fsutil behavior query DisableDeleteNotify` | Should return `0` |

---

## 9. GPU overclocking

Tool: **MSI Afterburner**.

1. **Power Limit → max.** Otherwise the card throttles the core to feed an overclocked memory.
2. **Memory clock** (method below).
3. **Core clock:** typically **+150 to +200 MHz** on RTX 40 cards, validated in games.
4. Alternative/complement: **undervolt** with the curve editor (`Ctrl+F`): same clocks, lower temps, more stable boost.

### Memory OC: "no crash, no artifacts" is not enough

GDDR6X / GDDR7 have **error detection & replay (EDC)**. When pushed too far, the memory silently **retries failed transfers** instead of crashing. Result: stable, but **slower**.

**Method:**
1. Keep the core at a known-good value.
2. Benchmark at `0, +1000, +1200, +1400…` in **+200 steps**, 2 runs each.
3. The score rises, **plateaus, then drops**. The peak is your real limit.
4. Settle **100–200 MHz below the peak** for long sessions.

Mine is an RTX 4070 Ti: score kept rising up to **+2000**, no crash at +2100 → daily **+1900**.
Most 4070 Ti cards peak between **+1200 and +1700**.

### NVIDIA driver profile (Profile Inspector)

A daily-use global driver profile made by me. Nothing crazy, just a cleaner baseline than the default driver settings:

| Setting | Value |
|---|---|
| Power management mode | Prefer maximum performance |
| Preferred refresh rate | Highest available |
| Texture filtering - Quality | High quality |
| Texture filtering - Trilinear optimization | Off |
| Shader disk cache maximum size | Unlimited |
| G-SYNC | On |
| FXAA, Ansel, Whisper Mode | Off |

Plus V-Sync / tear control and VRR flags (see the `.nip` file for exact values).

**Apply it:**
1. Download **NVIDIA Profile Inspector** from the [official releases](https://github.com/Orbmu2k/nvidiaProfileInspector/releases) and extract it into the [`nvidia`](nvidia) folder (next to `profile.nip`).
2. Double-click **`Apply-NvidiaProfile.bat`** and accept the admin prompt.
3. In the import window choose **merge** (only these settings change, the rest stays as is) with the **Base Profile** selected.

**Back up first:** in Profile Inspector, *Export → All customized profiles* before importing, so you can roll back.

---

## 10. Resizable BAR: forcing it per game

NVIDIA only enables ReBAR for a whitelist of games. **NVIDIA Profile Inspector** lets you force it for others (`rBAR - Feature`, `rBAR - Options`, `rBAR - Size Limit`).

**Results depend on every system and every game.** Some titles gain a lot, others lose performance. There's no universal answer: test it yourself.

- Force it **per game**, never in the global profile.
- Benchmark ON vs OFF (2–3 runs, compare 1% lows), keep the winner.
- It's most likely to help in **GPU-bound** games.
- Driver updates can reset Profile Inspector tweaks: export your profiles.

Further reading:
- [Tom's Hardware: Enabling ReBAR with Profile Inspector](https://www.tomshardware.com/pc-components/gpus/nvidia-gpu-owners-may-be-losing-performance-because-of-a-simple-setting-thats-disabled-by-default-enabling-resizable-bar-with-profile-inspector-can-enhance-gpu-performance-by-up-to-10-percent-in-3dmark)
- [TechPowerUp: ReBAR test, 22 games](https://techpowerup.com/review/nvidia-pci-express-resizable-bar-performance-test/27.html)
- [NVIDIA: Resizable BAR support](https://www.nvidia.com/en-gb/geforce/news/geforce-rtx-30-series-resizable-bar-support)

---

## 11. Applications

Background apps eat RAM and CPU time while you play. Electron apps (Discord, Spotify, launchers) are the worst offenders: Discord alone can use **1.5 GB+ of RAM**.

### Lighter alternatives

| App | Alternative | Why |
|---|---|---|
| Spotify | **[Spotifast](https://spotifast.rocks/)** | Lighter client, much lower RAM usage than the official app |
| Discord | **Discord Phoenix** (coming soon) | Aims to cut Discord's RAM usage |

Third-party clients are not official: use them at your own risk, and only download them from their official source.

### General tips

- **Startup apps:** Task Manager → Startup. Launchers (Steam, Battle.net, Riot, Epic…) don't need to start with Windows.
- **Overlays:** disable the ones you don't use (Discord, Steam, GeForce/NVIDIA App, Xbox Game Bar). Each one hooks into the game.
- **Hardware acceleration** in Discord / browsers: if you get stutters while streaming or with a second screen, try turning it off.
- **Close what you don't need** before a ranked session: browser tabs, launchers updating in the background, RGB software you don't use.

---

*Contributions welcome: open an issue or PR with your hardware, settings and results.*
