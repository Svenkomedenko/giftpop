# dotos build kit

**dotos** is a desktop operating system built on **Debian 13 "trixie" (amd64)**.
It has a familiar layout: a centred Start button, a taskbar at the bottom,
a widgets board on the left and the keyboard shortcuts people already know.
All artwork is original, based on a dot motif. Fonts, icons and data come from
open-licence projects (see [CREDITS.md](CREDITS.md)).

This kit builds two hybrid **BIOS + UEFI** live/installable ISO images with
Debian's `live-build`:

| Edition | Desktop | Target | ISO name |
|---|---|---|---|
| **dotos** (full) | KDE Plasma 6, all effects, Wayland + X11 | VirtualBox, real PCs | `dotos-1.0-full-amd64.iso` |
| **dotos Lite** | XFCE 4.20 themed like the full edition, compositor off | UTM SE on iPad/iPhone (emulation without JIT), old PCs | `dotos-1.0-lite-amd64.iso` |

> **Nothing in this repository is a pre-built ISO.** Build the images with one
> of the three methods below. The output goes to `./out/` together with a
> `.sha256` file per ISO.

The name is defined in one place, `DOTOS_NAME` in [`dotos.conf`](dotos.conf).
Every user-visible string (boot menus, os-release, installer, login screen,
Start menu, wallpapers, Plymouth) comes from that variable.

---

## Contents

1. [Folder layout](#folder-layout)
2. [Building](#building): native, Docker, GitHub Actions
3. [Split ISOs and how to rejoin them](#split-isos-and-how-to-rejoin-them)
4. [VirtualBox settings (full edition)](#virtualbox-settings-full-edition)
5. [UTM SE step by step (Lite edition)](#utm-se-step-by-step-lite-edition)
6. [First boot and installation](#first-boot-and-installation)
7. [Layout and keyboard shortcuts](#layout-and-keyboard-shortcuts)
8. [Windows app to dotos app](#windows-app-to-dotos-app)
9. [Widgets](#widgets)
10. [Troubleshooting](#troubleshooting)
11. [Checking the kit](#checking-the-kit)
12. [Known limitations](#known-limitations)

---

## Folder layout

```
dotos.conf                 single source of truth: name, version, Debian suite, mirrors, locale
build.sh                   native build:   sudo ./build.sh [full|lite|all]
Dockerfile, docker-build.sh  container build: ./docker-build.sh [full|lite|all]
.github/workflows/build-iso.yml  GitHub Actions build + Release upload
packages/                  package lists (common, full, lite, installer pool), grouped and commented
overlay/common|full|lite/  files copied into the image (includes.chroot) and live-build hooks
scripts/                   asset generator, lb config, split/join, checks (packages, desktop IDs, syntax)
branding/                  original SVG artwork (logo, wallpapers, boot) + PNG previews
CREDITS.md, LICENSE
```

Build-time artwork is generated from code (`scripts/generate-assets.py`) and
rendered to PNG (`scripts/render-assets.sh`), so all images come from source.

---

## Building

A build needs about **25 GB of free disk space** for one edition and 45 GB for both.
It also needs **4 GB of RAM** and a fast connection, because about 3 GB of packages are
downloaded once and then cached. A full + Lite build takes 40–90 minutes on a modern PC.

All scripts use `set -euo pipefail`, print `==>` progress steps and can be run
again safely. Work directories are cleaned and the apt package cache is reused.

### Method 1: native build (Debian 13 or newer, or another Debian-based system)

```bash
sudo apt install live-build debootstrap apt-utils wget xorriso squashfs-tools librsvg2-bin \
                 python3 mtools dosfstools git
git clone https://github.com/YOUR-ACCOUNT/dotos.git && cd dotos
sudo ./build.sh all        # or: full | lite
ls -lh out/                # dotos-1.0-full-amd64.iso, dotos-1.0-lite-amd64.iso + .sha256
```

* `build.sh` checks that `live-build` is **version 20230502 or newer** (Debian
  12+ ships it) and that `debootstrap` knows `trixie`. Ubuntu's own
  live-build fork is **not** compatible; on Ubuntu or Mint, use Docker.
* Optional environment variables:
  * `DOTOS_MIRROR` / `DOTOS_SECURITY_MIRROR`: a closer or HTTPS mirror.
  * `DOTOS_BUILD_DIR` / `DOTOS_OUT_DIR`: other work and output folders.

### Method 2: Docker (Windows, macOS, any Linux)

Requirements: Docker Desktop (or Docker Engine) and **privileged** containers.
live-build has to mount `/proc` and loop devices inside the container.

```bash
./docker-build.sh all      # or: full | lite
```

* The script builds the `dotos-builder:trixie` image from the `Dockerfile` (based on
  Debian trixie). It then runs `build.sh` inside it with `--privileged` and
  `--platform linux/amd64`.
* The chroot lives in the Docker volume `dotos-build`. live-build cannot work on
  Windows or macOS shared folders. Only the finished ISOs are written to `./out/`.
* **Windows:** run the script from **WSL 2** (recommended) or **Git Bash** while
  Docker Desktop runs with the WSL 2 backend. `MSYS_NO_PATHCONV` is set for you.
* **Apple Silicon Macs:** the build runs under amd64 emulation and works,
  but expect it to take **3–6 times longer**.
* To use a host folder instead of the volume (Linux only), run
  `DOTOS_BUILD_DIR=/srv/dotos-build ./docker-build.sh`.

### Method 3: GitHub Actions (no local machine needed)

1. Make this kit the **root** of a GitHub repository, so that the workflow sits at
   `.github/workflows/build-iso.yml`. Workflows in sub-folders are ignored.
2. **Actions → Build dotos ISOs → Run workflow**, then choose the edition (`all`, `full`
   or `lite`) and, optionally, a release tag. You can also push a tag such as `v1.0`.
3. The workflow frees disk space on the runner, builds each edition in
   Docker, splits images larger than 2 GiB, and uploads everything to a
   **GitHub Release**. Build logs are kept as a workflow artifact.

The workflow needs only the default `GITHUB_TOKEN` with `contents: write`, which is
already set in the file.

---

## Split ISOs and how to rejoin them

GitHub Release assets must be smaller than 2 GiB, so larger ISOs are uploaded as
`*.iso.part000`, `*.iso.part001`, … together with:

* `<iso>.sha256`: the checksum of the **joined** ISO
* `<iso>.parts.sha256`: checksums of the parts
* `JOIN-INSTRUCTIONS.txt`, `join-iso.sh` and `join-iso.ps1`

**Linux / macOS / WSL:**

```bash
bash join-iso.sh                       # joins every *.iso.part000 set and verifies it
# manually:
cat dotos-1.0-full-amd64.iso.part[0-9][0-9][0-9] > dotos-1.0-full-amd64.iso
sha256sum -c dotos-1.0-full-amd64.iso.sha256
```

**Windows (PowerShell):**

```powershell
powershell -ExecutionPolicy Bypass -File .\join-iso.ps1
# manually (cmd.exe):
copy /b dotos-1.0-full-amd64.iso.part000 + dotos-1.0-full-amd64.iso.part001 dotos-1.0-full-amd64.iso
certutil -hashfile dotos-1.0-full-amd64.iso SHA256
```

**iPad (UTM SE):** join the parts on a computer first, then copy the single
ISO to the iPad. Both editions are larger than 2 GiB (Lite 1.0 is about
2.5 GB), so both are split on GitHub Releases.

---

## VirtualBox settings (full edition)

Recommended settings (VirtualBox 7.x; not yet tested with a built ISO):

| Setting | Value |
|---|---|
| Type / Version | Linux / **Debian (64-bit)** |
| Memory | **4096 MB** (minimum 3072 MB) |
| Processors | **2–4** |
| Firmware | BIOS or **EFI** (both work; for Secure Boot see below) |
| Graphics controller | **VMSVGA** |
| Video memory | **128 MB** |
| 3D acceleration | **on** for smooth effects; turn it **off** if you see a black or flickering screen |
| Hard disk | VDI, dynamically allocated, **30 GB** or more |
| Network | NAT |
| Audio | Default (Intel HDA) |
| Optical drive | the dotos ISO |

* Resizing the window, mouse integration and display hot-plugging work through the
  **in-kernel** drivers (`vmwgfx` for VMSVGA, `vboxguest`, `vboxvideo`). No
  Guest Additions are needed.
* A shared clipboard, drag-and-drop and shared folders need the Oracle **Guest
  Additions**. Debian 13 does not ship them, so use *Devices → Insert Guest
  Additions CD image* and run `sudo sh /media/cdrom/VBoxLinuxAdditions.run` after
  you install `build-essential linux-headers-amd64`.
* **Secure Boot** with EFI: the ISO boots through Debian's signed shim and GRUB,
  and Debian's signed kernel is used.

---

## UTM SE step by step (Lite edition)

UTM SE is the App Store version of UTM for iPad and iPhone. iOS does not allow
JIT, so UTM SE **emulates** an x86-64 CPU instruction by instruction. The Lite
edition is tuned for this: no compositor, no animations, zram swap, fewer
services, a static boot splash and widgets that refresh at most every 30 minutes.

### 1. Get the ISO onto the iPad

1. Download `dotos-1.0-lite-amd64.iso` (and check its `.sha256` on a computer if
   you can).
2. Open the **Files** app. Move the ISO to **On My iPad → UTM**. The folder
   appears after UTM SE has been opened once. AirDrop, iCloud Drive or a USB
   stick also work: long-press the file → **Move** → *On My iPad* → *UTM*.

### 2. Create the virtual machine

1. In UTM SE, tap **+** → **Emulate** → **Linux**.
2. **Boot ISO image:** tap *Browse* and choose the dotos Lite ISO.
3. **Hardware:**
   * Architecture **x86_64**, System **Standard PC (Q35 + ICH9)** (the default)
   * Memory **2048 MB** (3072 MB on iPads with 8 GB or more)
   * CPU cores **2**; more cores rarely help under emulation
4. **Storage:** **24 GB**.
5. **Shared directory:** leave empty.
6. Name it "dotos Lite" and **Save**.
7. Before the first start, tap the VM → **Edit** (settings):
   * **Display:** emulated display card **virtio-ramfb** (or **VGA** if the
     screen stays black); turn *Retina mode* off.
   * **Network:** emulated network card **virtio-net-pci**.
   * **Drives:** make the hard disk interface **VirtIO**, and leave the CD on IDE/USB.
   * **QEMU → Arguments:** nothing needs to be added.
   * **Sharing:** leave *Enable clipboard sharing* on. dotos includes
     `spice-vdagent` and `qemu-guest-agent`.

### 3. Boot and install

1. Start the VM. In the boot menu choose **dotos Lite (live, install from the
   desktop)**. If the screen stays black, restart and choose **dotos Lite (safe
   graphics)** instead (uses `nomodeset`).
2. On the desktop, double-click **Install dotos Lite** and follow the installer.
3. When it finishes, shut down. In the VM settings, **remove the ISO** from the
   CD drive (Drives → CD/DVD → *Clear*), then start the VM again.
4. Delete the ISO from *On My iPad → UTM* if you want the space back.

### Realistic performance on UTM SE

These are **estimates** from typical emulation speeds. They have not been
measured with this kit, and they depend a lot on the iPad's chip.

| Task | Rough time / feeling (M1/M2 iPad) |
|---|---|
| Live ISO to desktop | 4–10 minutes |
| Installation | 40–90 minutes |
| Installed system: boot to login | 2–4 minutes |
| Opening Notepad / File Explorer | a few seconds |
| Firefox with a simple page | 20–60 s to open; scrolling is slow |
| LibreOffice Writer | 30–60 s to open; then usable for typing |
| Video playback, games, 3D | not practical |

Use dotos Lite on UTM SE for light work: notes, documents, file management and
simple browsing. On a Mac, or on any computer with hardware virtualisation, use the full
edition in VirtualBox or UTM ("Virtualize") instead. It will be many times faster.

---

## First boot and installation

* The live session starts **automatically** as the user `dotos`, with no password.
* **Install dotos** on the desktop starts the **Calamares** installer, in the
  dotos branding. It covers language, Zagreb/your time zone, keyboard,
  partitioning (erase disk, alongside, manual, optional encryption) and the user account.
  GRUB is installed for BIOS or UEFI automatically, and offline: the
  packages it needs are on the ISO.
* After installation the GRUB menu has a **"dotos (safe graphics)"** entry
  (`nomodeset`) for VMs or GPUs that show a black screen.
* At the first login:
  * **Full:** Plasma starts with the dotos light theme. Choose light or dark in
    *Settings → Appearance*, or right-click the desktop → *Desktop and Wallpaper*.
  * **Lite:** a one-time helper applies the theme. Use **Light / dark mode** in the
    Start menu to switch.
  * The widgets board asks once for your **weather location**. Zagreb, Croatia is
    the default.
  * **Flathub** is added in the background when the network is available, so the
    App Store can offer Flatpak apps. It does not delay login.
* Language: English (US) is the default. **Croatian** is included: choose
  *dotos - hrvatski* in the boot menu, or Croatian in the installer.

---

## Layout and keyboard shortcuts

Both editions:

* The taskbar is at the bottom. The **Start** button and pinned or running apps are
  near the centre. The weather / widgets button is at the far left. The system
  tray, clock and *show desktop* are on the right.
* Taskbar pins: **File Explorer, Web browser, App Store, Settings**.
* Start pins: Notepad, Calculator, Paint, Photos, Snipping Tool, Word processor,
  Spreadsheet, Presentation, Mail, Calendar, Clock, Media Player, Music, Task
  Manager, Solitaire.
* Window buttons are at the top right (minimise, maximise, close). The desktop is
  empty apart from the wallpaper.

| Shortcut | Action |
|---|---|
| Win | Start menu |
| Win+E | File Explorer |
| Win+R | Run |
| Win+I | Settings |
| Win+L | Lock |
| Win+D | Show desktop |
| Win+W | Widgets board |
| Win+V | Clipboard history |
| Win+. | Emoji picker |
| Win+Shift+S | Snip a region (copied to the clipboard) |
| Print | Screenshot |
| Win+Up / Win+Down | Maximise / minimise |
| Win+Left / Win+Right | Snap to the left / right half |
| Win+Tab | Task view (Plasma Overview; window switcher in Lite) |
| Alt+Tab, Alt+F4 | Switch / close windows |
| Ctrl+Shift+Esc | Task Manager |
| Ctrl+Alt+Del | Log out / power menu |

---

## Windows app to dotos app

Start-menu names are generic, and the real application's name appears as the
description or tooltip. Brand names such as Word, Excel and PowerPoint are
trademarks, so they are listed here only to help you find the equivalent. dotos
uses "Word processor", "Spreadsheet" and "Presentation".

| On Windows you used… | dotos (full, KDE) | dotos Lite (XFCE) |
|---|---|---|
| Notepad | Notepad → **KWrite** | Notepad → **Mousepad** |
| Calculator | Calculator → **KCalc** | Calculator → **Galculator** |
| Paint | Paint → **KolourPaint** | Paint → **Drawing** |
| Photos | Photos → **Gwenview** | Photos → **Ristretto** |
| Snipping Tool | Snipping Tool → **Spectacle** | Snipping Tool → **Xfce Screenshooter** |
| File Explorer | File Explorer → **Dolphin** | File Explorer → **Thunar** |
| Settings / Control Panel | Settings → **System Settings** | Settings → **Xfce Settings Manager** |
| Task Manager | Task Manager → **Plasma System Monitor** | Task Manager → **Xfce Task Manager** |
| Sticky Notes | Sticky Notes → **Xpad** | Sticky Notes → **Xpad** |
| Clock / Alarms | Clock → **KClock** | Clock → **GNOME Clocks** |
| Calendar | Calendar → **Merkuro Calendar** | Calendar → **GNOME Calendar** |
| Weather | Weather → **KWeather** | Weather → **GNOME Weather** |
| Word / Excel / PowerPoint | Word processor / Spreadsheet / Presentation → **LibreOffice** Writer / Calc / Impress (open .docx, .xlsx, .pptx) | same |
| Outlook / Mail | Mail → **Thunderbird** | Mail → **Thunderbird** |
| Edge | Web browser → **Firefox ESR** (+ uBlock Origin) | same |
| Media Player | Media Player → **VLC** | Media Player → **VLC** |
| Groove / Media Player (music) | Music → **Elisa** | Music → **Parole** |
| Sound Recorder | Sound Recorder → **GNOME Sound Recorder** | same |
| Camera | Camera → **Kamoso** | Camera → **Cheese** |
| Clipchamp | Video Editor → **Kdenlive** | (install from the App Store) |
| Xbox Game Bar recording | Screen Recorder → **OBS Studio** | (install from the App Store) |
| Paint 3D / Photoshop-like editing | Image Editor → **GIMP**, Digital Painting → **Krita**, Vector Graphics → **Inkscape** | (install from the App Store) |
| PDF in Edge / Acrobat Reader | PDF Reader → **Okular** | PDF Reader → **Atril** |
| Compressed folders / 7-Zip | Archive manager → **Ark** | Archive manager → **Xarchiver** |
| Remote Desktop Connection | Remote Desktop → **KRDC** | Remote Desktop → **Remmina** |
| Microsoft Store | App Store → **Discover** (Debian + Flathub) | App Store → **GNOME Software** (Debian + Flathub) |
| Disk Management | Disk Management → **KDE Partition Manager** | Disk Management → **GParted** |
| Disk Cleanup | Disk Cleanup → **BleachBit** | same |
| Storage usage | Disk usage → **Filelight** | Disk usage → **Baobab** |
| File History / Backup | Backup → **Déjà Dup** | same |
| Credential manager | Password manager → **KeePassXC** | same |
| Printers & scanners | Printers → **Print Manager**, Scanner → **Skanlite** | Printers → **Print Settings**, Scanner → **Simple Scan** |
| On-Screen Keyboard | On-Screen Keyboard → **Onboard** | same |
| Magnifier | Magnifier → **KMag** | Magnifier → **Magnus** |
| Character Map | Character Map → **KCharSelect** | Character Map → **Gucharmap** |
| Emoji panel | Emoji picker (Win+.) → **Plasma Emoji Selector** | Emoji picker (Win+.) → **GNOME Characters** |
| Clipboard history | Win+V → **Klipper** | Win+V → **Clipman** |
| Fonts | Font viewer → **KFontView** | Font viewer → **GNOME Fonts** |
| System Information | System information → **KInfoCenter** | System information → **HardInfo2** |
| Solitaire / Minesweeper / Mahjong / Chess | **KPatience / KMines / KMahjongg / Knights** | **AisleRiot / GNOME Mines / GNOME Mahjongg / GNOME Chess** |
| Running .exe programs | **Wine** (double-click an .exe, or right-click → *Run Windows app (.exe)*) | not included (too slow under emulation) |
| Command Prompt / Terminal | Terminal → **Konsole** | Terminal → **Xfce Terminal** |

File associations are set to these apps: documents to LibreOffice, images to
Photos, video to VLC, music to Music, PDF to the PDF reader, archives to the
archive manager, `.txt` to Notepad, and web pages to Firefox.

---

## Widgets

dotos has a **Widgets board** that slides in from the left. It shows rounded cards
in a two-column grid and follows the dotos light/dark theme and accent colour.

| | Full (Plasma) | Lite (XFCE) |
|---|---|---|
| Implementation | Plasma 6 widget `org.dotos.widgets` in the panel (QML) | `dotos-widgets` (Python + GTK 3) |
| Weather button | left end of the taskbar (temperature + icon) | left end of the taskbar (genmon plugin) |
| Animations | Plasma slide-in | none |

### Opening and closing

* **Open:**
  * **Win+W**
  * click the **weather button** at the left end of the taskbar
  * push the mouse against the **left screen edge**
* **Close:**
  * **Esc**
  * **Win+W** again
  * click anywhere outside the board

### Default widgets

| Widget | What it shows | Data |
|---|---|---|
| Weather | now + 5 days, °C | Open-Meteo (no key) |
| Clock & calendar | time, month view, upcoming events | local calendars of the Calendar app (`.ics` files of Merkuro/KOrganizer or GNOME Calendar) |
| To-do | a local to-do list (`~/.local/share/dotos-widgets/todo.json` in Lite, the widget's settings in full) | local |
| Sticky note | one note | Lite: synced with **Xpad** (Sticky Notes). Full: stored in the widget |
| Photos | slideshow from `~/Pictures` | local |
| Media controls | play/pause/next for any MPRIS player (VLC, Elisa, Firefox…) | `playerctl` |
| System monitor | CPU, RAM, disk, network | Full: KSysGuard sensors. Lite: `/proc` |
| News | headlines; one Croatian and one international source | public RSS feeds |
| Quick links | web shortcuts | local |

Extra widgets in the **+** gallery: **World clock, Timer & stopwatch,
Calculator, Battery, Currency converter** (ECB reference rates), and a **Daily
puzzle** (Lights Out, a new board every day).

### Adding, removing, resizing and moving

* **Add:** open the board → **+** (top right) → choose a widget.
* **Per-card menu (⋯):**
  * *Remove*
  * *Size: small / medium / large*
  * *Move up* / *Move down* (changes its place in the grid)
* Widgets can also be **pinned to the desktop** if you want them there. The
  desktop stays empty by default.
  * Full: right-click the desktop → *Add Widgets…* (KDE native widgets).
  * Lite: card menu → *Pin to desktop*.

### Changing the weather location and units

* The board asks once, the first time it opens. You can change it later:
  * Full: right-click the weather button → **Configure Widgets board… → Weather
    location → Search**.
  * Lite: Start → **Widgets settings → Weather location**.
* You can search for any city; the search uses Open-Meteo geocoding.
  You can also switch to °F.

### Changing the news feeds and quick links

* Full: right-click the weather button → **Configure Widgets board…** and edit the
  feeds and links as `Name | URL` lines.
* Lite: Start → **Widgets settings**, and edit the *News feeds* and *Quick links*
  boxes. Each line is `Name | URL`.
* Defaults:

| Source | URL | Licence of the feed |
|---|---|---|
| Index.hr (Croatian) | `https://www.index.hr/rss` | public RSS (headlines and links only) |
| BBC News – World | `https://feeds.bbci.co.uk/news/world/rss.xml` | public RSS (headlines and links only) |
| Wikinews (English) | `https://en.wikinews.org/w/index.php?title=Special:NewsFeed&feed=rss` | CC BY 2.5 |

### Offline and refresh rules

* With no network, the cards show a friendly **"No connection"** message and the
  last cached data, if there is any.
* Network data is fetched **after** the desktop appears and in the background,
  so it never delays boot or login. Each source is refreshed at most every
  **30 minutes**, and cached in `~/.cache/dotos-widgets/` (Lite) or in the
  widget's configuration (full).

### Turning the board off

* **Full:** right-click the weather button → **Configure Widgets board…** →
  untick **Enabled**. This disables Win+W, the button and the screen edge.
  To remove the board completely, right-click the button → **Remove**.
* **Lite:** Start → **Widgets settings** → untick **Enable the widgets board**
  (or only **Open with the left screen edge**). With the board off, the taskbar
  button is empty and Win+W does nothing.

---

## Troubleshooting

| Problem | Fix |
|---|---|
| **Black screen after the boot menu** | Choose **safe graphics** (`nomodeset`). In VirtualBox, turn off 3D acceleration or use VMSVGA. In UTM, switch the display card between `virtio-ramfb` and `VGA`. |
| Screen does not resize with the window (VirtualBox) | The graphics controller must be **VMSVGA**. Log out and in once. |
| Screen does not resize (UTM) | Use `virtio-ramfb`/`virtio-gpu` and check that `spice-vdagent` is running: `systemctl status spice-vdagentd`. |
| Installer fails at "Bootloader" | The VM firmware and boot mode must match: an EFI VM needs a GPT disk (the installer handles this with "Erase disk"). For BIOS VMs, make sure the disk is not left with a stale GPT from an old install. Log: `~/.cache/calamares/session.log` or `/root/.cache/calamares/session.log` in the live session. |
| Very slow boot on UTM SE | Expected under emulation (see above). Choose the Lite edition, 2 cores and 2–3 GB RAM. Turn off *Retina mode*. |
| No sound | Check the volume in the tray; in VirtualBox use *Intel HD Audio*. |
| Weather / news show "No connection" | Check the network. The data refreshes at most every 30 minutes; saving new feeds in *Widgets settings* (Lite) fetches the news again. |
| Start menu shows real app names after an update | Run `sudo /usr/local/sbin/dotos-app-names` (this also runs automatically after apt). |
| Build fails: `live-build too old` | Use Debian 12+ or Docker. |
| Build fails in Docker on Windows/macOS | Make sure the container is privileged (the script does this) and that Docker Desktop has at least 6 GB of RAM and 60 GB of disk. |
| Build fails with download errors | Try another mirror, e.g. `DOTOS_MIRROR=https://deb.debian.org/debian sudo -E ./build.sh lite`. |

---

## Checking the kit

```bash
bash scripts/validate.sh                 # shellcheck, Python, YAML, JSON, XML, INI, JS, QML syntax, placeholders
bash scripts/check-packages.sh           # every package in packages/*.list.* exists in trixie (+ updates)
bash scripts/check-desktop-ids.sh        # every app in apps.tsv ships its .desktop file in trixie
bash scripts/make-kit-zip.sh             # writes ../dotos-build-kit-<version>.zip
```

---

## Known limitations

* **UEFI boot entry name:** the firmware boot entry on installed systems is called
  `debian`, because Debian's signed shim and GRUB only load from `EFI/debian`. The GRUB
  menu itself says dotos.
* **Centring:** the Start button and taskbar icons are centred with flexible spacers,
  not with an exact centre alignment.
* **Rounded corners** apply to Breeze-decorated windows only (full); Lite uses
  the dotos xfwm4 theme with square corners.
* **Sticky note sync:** in the full edition the note card is stored in the
  widget. KNotes is not in Debian 13, and Akonadi notes are not used. Sticky
  Notes (Xpad) works on its own. In Lite the card is synced with Xpad.
* **Guest Additions** for VirtualBox (shared clipboard and folders) are not included,
  because Debian 13 does not ship them.
* The Lite edition does not include Wine, Kdenlive, OBS, GIMP, Inkscape or Krita,
  because they are too slow under emulation. They can be installed from the App Store.
