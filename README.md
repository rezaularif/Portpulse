<p align="center">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="docs/portpulse.png">
    <img src="docs/portpulse.gif" width="100%" alt="PortPulse — local servers in your menu bar. A fox reacts to Stop, runs away after confirmation, and leaves a Stopped marker on port 3000.">
  </picture>
</p>

<p align="center">
  <strong>PortPulse 0.01</strong> &nbsp;·&nbsp; Written in <a href="https://blood-lang.org/">Blood</a> &nbsp;·&nbsp; Apple silicon &nbsp;·&nbsp; <a href="LICENSE">MIT</a>
</p>
<p align="center">
  <a href="#quick-start">Quick start</a> &nbsp;·&nbsp;
  <a href="#find-a-server">Find a server</a> &nbsp;·&nbsp;
  <a href="#meet-the-mascots">Meet the mascots</a> &nbsp;·&nbsp;
  <a href="#settings">Settings</a>
</p>

**What’s using port 3000?** Click the whale in your menu bar. PortPulse shows which local processes are listening, where they started, and how long they've been running. Open a server in your browser or stop it without hunting for a process ID.

## Quick start

Download **[PortPulse.dmg](https://github.com/rezaularif/Portpulse/releases/latest/download/PortPulse.dmg)** (~105 KB, Apple silicon, macOS Sequoia 15+) from [Releases](https://github.com/rezaularif/Portpulse/releases/latest) and drag **PortPulse.app** to **Applications**. Because release builds are ad hoc signed, run `xattr -cr /Applications/PortPulse.app` (or right-click → **Open**) on first launch.

Or build from source with Xcode Command Line Tools and [Blood 0.0.25](https://blood-lang.org/):

```sh
git clone https://github.com/rezaularif/Portpulse.git
cd Portpulse
export PATH="$HOME/.blood/bin:$PATH"
./build.sh
open build/PortPulse.app
```

`./build.sh` outputs both `build/PortPulse.app` and `build/PortPulse.dmg`. Look for the **pixel whale** in the menu bar. PortPulse scans when you open the menu and pauses when you close it. Quitting PortPulse leaves your servers running.

## Find a server

<p align="center">
  <img src="docs/services.png" width="45%" alt="The light menu showing six of twelve sample servers, with ports, process IDs, uptime and a scrollbar.">
  &nbsp;&nbsp;
  <img src="docs/settings.png" width="45%" alt="Dark Settings with the five-second refresh interval selected and both animation switches enabled.">
</p>

| Click | What happens |
| --- | --- |
| **Server name** | See the listening address, exact start time, working folder, executable, and available parent app or script details. |
| **Port** | Open the address in your browser. PortPulse uses HTTPS for 443 and 8443, and HTTP otherwise. Some TCP services don't speak HTTP. |
| **Refresh** or <kbd>⌘</kbd> + <kbd>R</kbd> | Scan immediately. The next automatic scan follows your selected interval. |
| **Stop** | Review the process ID and affected ports. Choose **Cancel** or press <kbd>Esc</kbd> to go back. |

> [!IMPORTANT]
> Confirming **Stop** asks the **entire process** to quit, including any other ports it owns. PortPulse rechecks the listener and process identity before sending `SIGTERM`. It never forces a shutdown. If the process keeps listening, you'll see a notice.

The name can come from a package, script, or project folder. Hover over any truncated server name to smoothly scroll the full name into view. If a name looks unfamiliar, check **Details** before stopping it. **Up** measures the age of the process, which may have started before it opened the port.

## Meet the mascots

Seven pixel mascots share the list. PortPulse picks randomly from the least-used characters, then remembers each one by process ID, start time, and port. Your fox stays a fox when the list refreshes.

1. **Open the menu.** The whale bobs through a 16-frame wave, then settles.
2. **Hover over a row.** Move across the name, port, or Stop button to see the mascot react.
3. **Confirm Stop.** The mascot jumps at the red exclamation mark and makes its escape. The penguin slides left, the frog hops right, and the bee flies up and away.
4. **Watch the list.** When the listener closes, the count drops and a **Stopped** marker takes its place for just under a second.

<details>
<summary><strong>Watch all seven escapes</strong> · 13-second animation</summary>

<p align="center">
  <img src="docs/escapes.gif" width="352" alt="Seven versions of the same confirmation. Each mascot startles, then bounces, slides, or flies out of view.">
</p>

The demo repeats one sample server so you can compare the seven exits. In the app, you see only the mascot assigned to that listener.

</details>

## Settings

| Setting | Choose how PortPulse behaves |
| --- | --- |
| **Refresh interval** | Pick **1s**, **2s**, **5s**, or **10s**. The default is one second. A new selection restarts the countdown immediately. |
| **Show all processes** | Expand the default list of development servers to include other readable TCP listeners owned by your account. |
| **Animate on stop** | Switch off the escape while keeping hover reactions. Confirmation still appears. |
| **Animate icons** | Turn all app motion on or off. The system's **Reduce Motion** setting takes priority. |
| **Appearance** | Follow **System** by default, or choose **Light** or **Dark** just for PortPulse. |

Your choices persist between launches. **Reset defaults** restores the original settings.

## Inside PortPulse

<details>
<summary><strong>How scanning and animation work</strong></summary>

- [processes.blood](processes.blood) reads process and socket records directly through `libproc`. Scanning runs locally, without probing ports or contacting a remote service.
- [servers.blood](servers.blood) groups listening sockets by process and port, preserves IPv4 and IPv6 addresses, and chooses display names. For Node, it looks for a package or absolute script path. Other arguments and environment variables stay out of the UI and logs.
- [main.blood](main.blood) schedules scans, handles clicks, and keeps mascot assignments stable. [cocoa.blood](cocoa.blood) connects the Blood code to AppKit.
- [drawing.blood](drawing.blood) and [panel.blood](panel.blood) draw the menu from a [sprite sheet](Assets/Harbor.png). Each whale frame lasts 55 ms. Hover reactions use 16 poses over 640 ms.
- [farewell.blood](farewell.blood) gives each mascot its own direction, bounce, and silhouette. The first 240 ms are the startled reaction. The escape accelerates from there. A separate check confirms that the listener closed before the **Stopped** marker appears.

</details>

<details>
<summary><strong>Run checks and sign a build</strong></summary>

```sh
blood check
blood lint
blood test --release
```

The [build script](build.sh) compiles PortPulse with `--opt=z --lto=full`, strips local symbols, packages `build/PortPulse.app` and `build/PortPulse.dmg`, and applies an ad hoc signature for local use. To sign with a Developer ID Application identity from your keychain, replace the example identity below.

```sh
SIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" ./build.sh
codesign --verify --deep --strict --verbose=2 build/PortPulse.app
```

Developer ID builds enable the hardened runtime and request a secure timestamp. Notarization is a separate step.

</details>

---

Code is licensed under [MIT](LICENSE). The bundled artwork includes Nucleo Pixel controls under the Nucleo license.
