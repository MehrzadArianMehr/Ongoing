<a href="https://github.com/MehrzadArianMehr/Ongoing/releases/latest"><img src="docs/readme/hero.png" width="100%" alt="Ongoing. Close the lid. The render goes on."></a>

<p align="center">
  <a href="https://github.com/MehrzadArianMehr/Ongoing/releases/latest">Download ›</a>&nbsp;&nbsp;&nbsp;&nbsp;<a href="#install-and-use">How to start ›</a>
  <br>
  <sub>macOS 15 or later · Intel and Apple Silicon</sub>
</p>

<p align="center">
  <img src="docs/readme/stat-1.png" width="49%" alt="">
  <img src="docs/readme/stat-2.png" width="49%" alt="">
</p>

<br>

Ongoing keeps the Mac awake for creative work. It watches for supported apps and render workers and starts an awake session before you close the lid. You don't have to set a countdown first.

The window in the picture is the **Popover** style, under **Settings › Menu bar**. The other styles keep the controls in the menu bar itself.

## Supported work

| Workflow | What Ongoing watches for |
| --- | --- |
| Blender | The app, including background `blender` processes |
| Autodesk Maya | The app, `mayabatch`, and Maya’s `Render` command |
| Adobe After Effects | The app and `aerender` / `aerendercore` |
| Adobe Premiere Pro | The app and Adobe Media Encoder |
| Maxon Cinema 4D | The app and its command-line render worker |
| Autodesk 3ds Max | Runs on Windows. Ongoing can keep a recognized running Parallels, VMware Fusion, VirtualBox, or UTM VM awake on the Mac side. It can't see whether 3ds Max is running inside Windows. |

An open supported app counts as work, even when idle. Ongoing releases automatic protection about 30 seconds after the last recognized app or worker exits. If you manually end an automatic session or a power/heat safeguard ends it, protection won't restart for the same workload until the detected apps and workers have quit. Manually started timed sessions still work independently.

## Install and use

1. In [Releases](https://github.com/MehrzadArianMehr/Ongoing/releases), choose **Intel**, **Apple Silicon**, or **Universal**, all for **macOS 15 or later**.
2. Download the ZIP and `SHA256SUMS`. Run `shasum -a 256 YOUR-DOWNLOAD.zip` and compare the output with the corresponding entry.
3. Unzip and double-click **Install Ongoing.command**, then confirm in Terminal. On first install the script needs an administrator password to set up its four `pmset` permissions.
4. Start your creative app or render. Confirm the awake countdown is active before closing the lid. Settings shows the currently detected work and includes an automatic-protection switch.

Ongoing leaves supported rendering processes running and skips lid-triggered Low Power Mode while protecting a workload. Battery and temperature safeguards still apply. Some GPU, display-dependent, remote or VM renders can stall for reasons outside Ongoing's control; try a short render on the specific Mac and renderer first.

Ongoing keeps itself up to date: a few times a day it asks GitHub for a new version, checks the download, and runs its installer. It never does so during a session. Updating needs no password: the permission from the first installation is used again. Turn this off, or check by hand, in Settings › Updates.

**Ongoing and Insomniacs share the same sleep recovery service and installation path.** Installing this edition replaces the earlier app while preserving its settings. Use one edition at a time. The local bundle retains the `Insomnia.app` filename for upgrade compatibility; macOS displays **Ongoing**.

The app is ad-hoc signed and not notarized. If macOS blocks the first launch, verify the download and review the block in **System Settings → Privacy & Security → Open Anyway**.

## Build from source

With Swift 6.1+ and the macOS 15.5 SDK or newer:

```bash
./scripts/build-app.sh --universal --output .build/ongoing-release
```

Ongoing is based on [Insomniacs](https://github.com/MehrzadArianMehr/Insomnia) and [Insomnia by Krish Garg](https://github.com/krishhgg/Insomnia). See the [MIT license](LICENSE).
