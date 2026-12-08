# addon-segue---ForzaSpotifyPause
Lightweight Segue add-on for Forza Horizon 6 that automatically pauses and resumes Spotify playback when entering or exiting pause menus using Forza Data Out telemetry.

# ForzaSpotifyPause (Segue Add-on for Forza Horizon 6)

A lightweight Windows background add-on for **Segue** and **Forza Horizon 6** that **automatically pauses and resumes Spotify playback** when you enter or exit game menus.

By default, Segue adjusts system audio volume—meaning setting menu volume to `0%` only mutes Spotify while your music continues playing silently in the background. **ForzaSpotifyPause** sits between Forza Horizon 6 and Segue, forwarding all UDP telemetry directly to Segue while sending a true `Media_Play_Pause` command whenever Forza switches between active driving and menus.

---

## Features
* **True Pause & Resume:** Actually pauses Spotify in pause menus, maps, festival sites, and loading screens—and resumes the moment you return to driving.
* **Full Segue Compatibility:** Relays Forza's Data Out UDP packets directly to Segue so your overlay and controls keep working normally.
* **Smart Auto-Activation:** Automatically wakes up when `ForzaHorizon6.exe` or `Segue.exe` is running, and goes dormant (~0% CPU) when you close them.
* **Zero Setup Dependencies:** Download and run the standalone `.exe` directly (AutoHotkey v2 source `.ahk` is also included if you want to customize ports).

---

## Download
1. Go to the **[Releases](../../releases)** page of this repository.
2. Download **`ForzaSpotifyPause.exe`** (or download `ForzaSpotifyPause.ahk` if you prefer running the script via [AutoHotkey v2](https://autohotkey.com)).

---

## Setup Guide

### 1. Run ForzaSpotifyPause
* Double-click **`ForzaSpotifyPause.exe`**.
* *(If Windows SmartScreen shows a warning because it's an unsigned indie tool, click **More info → Run anyway**.)*
* The app runs silently in the background—you'll see a green **H** icon in your bottom-right Windows system tray (near the clock).

### 2. Configure Forza Horizon 6
Open **Forza Horizon 6**, go to **Settings → HUD and Gameplay**, and set the following:
* **Data Out:** `On`
* **Data Out IP Address:** `127.0.0.1`
* **Data Out IP Port:** `5301`

### 3. Configure Segue
Open **Segue** and verify these three settings:
* **UDP Port:** `5300` *(default)*
* **Drive only:** **Unchecked** *(recommended so music stays playing when your car stops at traffic lights or parks in free roam, and only pauses in actual menus)*
* **Menu Volume:** `100%` *(so Segue doesn't mute Spotify while it's paused)*

---

## How to Use
1. Make sure **ForzaSpotifyPause.exe**, **Segue**, and **Forza Horizon 6** are running.
2. While inside Forza's pause menu (or garage), press **Play** on Spotify so your playlist is active.
3. Exit the pause menu to start driving—Spotify will stay playing while you drive, automatically pause (`⏸`) whenever you open a menu, and automatically resume (`▶`) when you return to the road.

> **Tip:** Because Windows uses a single Play/Pause toggle command, always start your music while in a menu before driving. If playback ever gets flipped (playing in menus, paused while driving), simply press Play/Pause once while paused to resync it.

---

## Auto-Start When Running FH6 or Segue
**ForzaSpotifyPause** already includes a built-in watcher that stays dormant until `ForzaHorizon6.exe` or `Segue.exe` opens. To make Windows launch it automatically in the background every time you boot your PC (so you never have to open it manually before playing):

1. Right-click **`ForzaSpotifyPause.exe`** and select **Copy**.
2. Press **`Win + R`**, type `shell:startup`, and press **Enter**.
3. Right-click inside the Startup folder that opens and select **Paste shortcut**.

Now it will start silently with Windows, sleep at ~0% CPU, and automatically activate whenever you launch **Forza Horizon 6** or **Segue**.

---

## Customizing Ports (Optional)
If your Segue uses a port other than `5300`, open **`ForzaSpotifyPause.ahk`** in Notepad, edit the top lines to match your ports, and run it with [AutoHotkey v2](https://autohotkey.com):

```autohotkey
ListenPort := 5301   ; Must match Forza Horizon 6 "Data Out IP Port"
SeguePort  := 5300   ; Must match Segue's UDP port
```
