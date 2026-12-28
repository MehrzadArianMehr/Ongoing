<a href="https://github.com/MehrzadArianMehr/Ongoing/releases/latest"><img src="docs/readme/hero.png" width="100%" alt="Ongoing. Close the lid. The render goes on."></a>

<p align="center">
  <a href="https://github.com/MehrzadArianMehr/Ongoing/releases/latest">Download ›</a>&nbsp;&nbsp;&nbsp;&nbsp;<a href="#install">How to start ›</a>
  <br>
  <sub>macOS 15 or later · Intel and Apple Silicon</sub>
</p>

<p align="center">
  <img src="docs/readme/stat-1.png" width="49%" alt="">
  <img src="docs/readme/stat-2.png" width="49%" alt="">
</p>

<br>

Ongoing keeps your Mac awake for creative work. It notices when a supported app or render is running and keeps the Mac awake, even with the lid closed. You don't have to start a timer first.

## What it does

- **Notices the work.** Open Blender, After Effects or another supported app, or start a render from the command line, and Ongoing protects it on its own.
- **Lets you close the lid.** The Mac goes on working. The screen and keyboard light go dark, the sound is muted and Low Power Mode comes on. Open the lid and everything comes back.
- **Knows when to stop.** About 30 seconds after the last app or render quits, sleep is back to normal.
- **Looks after the battery and the heat.** See [Safeguards](#safeguards).
- **Has a timer too.** Start a session by hand from the menu bar, for an hour, a night or a few days.

The window shown above is the **Popover** style, under **Settings › Menu bar**. The other styles keep the controls in the menu bar itself.

## Supported work

| App | What Ongoing watches for |
| --- | --- |
| Blender | The app, and Blender running in the background |
| Autodesk Maya | The app, `mayabatch` and Maya's `Render` command |
| Adobe After Effects | The app, `aerender` and `aerendercore` |
| Adobe Premiere Pro | The app and Adobe Media Encoder |
| Maxon Cinema 4D | The app and its command-line render worker |
| Autodesk 3ds Max | 3ds Max runs on Windows. Ongoing keeps a running Parallels, VMware Fusion, VirtualBox or UTM virtual machine awake, but can't see whether 3ds Max is running inside it. |

An open supported app counts as work, even when it is idle. If you end an automatic session yourself, or a safeguard ends it, Ongoing doesn't start it again for the same work until those apps have quit. Sessions you start by hand work on their own.

## When the lid closes

- The display and keyboard light turn off. Their brightness is saved first and comes back when you open the lid.
- Sound is muted, and unmuted when the lid opens.
- Low Power Mode comes on, so a closed Mac doesn't run at full speed.
- Slack, WhatsApp and Discord are paused. You can change this list under **Edit Apps**.
- With an external display connected, the Mac is in use at a desk, so none of this happens.

Every step can be turned off in Settings. The details are in [What happens when the lid closes](docs/lid-close.md).

## Safeguards

| When | Ongoing |
| --- | --- |
| The battery is below 40% | turns on Low Power Mode |
| The battery is below 10% | ends the session and lets the Mac sleep |
| The Mac gets seriously hot | turns on Low Power Mode until it has cooled down |
| The heat becomes critical | ends the session and lets the Mac sleep |

You can change both battery levels in Settings. If Ongoing quits unexpectedly, a small recovery service puts the sleep settings back. [How recovery works](docs/recovery.md) explains it.

## Install

1. In [Releases](https://github.com/MehrzadArianMehr/Ongoing/releases/latest), download the ZIP for **Apple Silicon**, **Intel** or **Universal**, and the `SHA256SUMS` file.
2. In Terminal, run `shasum -a 256` followed by the ZIP's path, and check that the result matches the line for your ZIP.
3. Unzip it and double-click **Install Ongoing.command**, then confirm in Terminal. The first install asks for your administrator password once, to allow the four `pmset` commands Ongoing needs.
4. Open your creative app or start a render. Before you close the lid, check that the menu bar shows Ongoing is awake.

The app isn't notarized by Apple. If macOS blocks the first launch, choose **System Settings › Privacy & Security › Open Anyway**.

Try a short render first. Some GPU, remote or virtual machine renders can stop for reasons Ongoing can't control.

### Updates

A few times a day Ongoing asks GitHub for a new version, checks the download and installs it. It never updates during a session, and it doesn't ask for your password again. Turn this off, or check by hand, in **Settings › Updates**.

### Coming from Insomniacs

Ongoing and Insomniacs share the same recovery service and install location, so installing Ongoing replaces Insomniacs and keeps its settings. Use one of them at a time. For compatibility the app is still called `Insomnia.app` on disk. macOS shows it as **Ongoing**.

## Build from source

You need Swift 6.1 or later and the macOS 15.5 SDK or newer.

```bash
./scripts/build-app.sh --universal --output .build/ongoing-release
```

## More

- [Install, upgrade and uninstall](docs/install.md): every file Ongoing installs, and how to remove it.
- [What happens when the lid closes](docs/lid-close.md)
- [How recovery works](docs/recovery.md)
- [Optional extras](docs/extras.md): iPhone hotspot handoff, browser throttling, configuration and privacy.

## License

© 2026 Mehrzad ArianMehr. Ongoing builds on [Insomniacs](https://github.com/MehrzadArianMehr/Insomnia) and on [Insomnia by Krish Garg](https://github.com/krishhgg/Insomnia), and is released under the [MIT License](LICENSE).
