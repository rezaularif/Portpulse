# PortPulse 0.01

PortPulse is a menu bar app written in [Blood](https://blood-lang.org/). It shows local TCP servers and lets you stop them. Click the pixel whale to see each listener’s port, process ID, runtime and process age. Click the name for the exact start date, bound addresses, working directory, executable and available launch information.

## Use

- The menu scans when you open it. It refreshes every second by default. Choose 1, 2, 5 or 10 seconds in Settings. The countdown restarts when you select an interval. The circular arrow or Command-R refreshes immediately.
- The default filter recognizes common development runtimes. **Show all processes** includes other readable TCP listeners owned by your current account. A listening socket does not guarantee an HTTP service. Clicking the port opens HTTP in the default browser, using HTTPS for 443 and 8443.
- **Stop** opens a confirmation with the process ID and affected ports. **Cancel** or Escape goes back. Confirming requests a graceful shutdown of the entire process with SIGTERM. PortPulse checks the process identity and listeners again before sending the signal. It never escalates to a forced kill.
- The seven pixel mascots are assigned randomly and stay with their listeners across scans. Each makes a different escape in the confirmation view. A stopped marker appears when the listener disappears. The process can ignore SIGTERM or be restarted by a supervisor.
- **Appearance** defaults to System. Light and Dark override it locally. **Animate on stop** controls the send-off. **Animate icons** is the master motion switch. The system’s Reduce Motion setting takes priority.
- Closing the menu suspends scanning. Quitting leaves your servers running.

## Build

Requires Apple silicon, Sequoia 15 or newer, Xcode Command Line Tools and Blood 0.0.25. The app uses AppKit and libproc directly. The build script packages images and signs the app.

```sh
export PATH="$HOME/.blood/bin:$PATH"
blood check
blood lint
blood test
./build.sh
open build/PortPulse.app
```

The default build is ad hoc signed for local testing. To sign with a Developer ID Application identity from your keychain, supply its name or fingerprint.

```sh
SIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" ./build.sh
codesign --verify --deep --strict --verbose=2 build/PortPulse.app
```

Developer ID builds request a secure timestamp and enable the hardened runtime. Notarization is a separate distribution step.

## Implementation

- `main.blood` owns the event loop, stable icon assignments, settings and Stop flow.
- `processes.blood` reads Darwin process and socket records. Its sizes and offsets target the arm64 system SDK. No scanner subprocess, network probing or remote service is used.
- `servers.blood` groups listeners, identifies runtimes and chooses labels. For Node it uses a package or absolute script path when available. Other command-line arguments and environment values are never displayed or logged. A project folder is a naming hint. Process age can be longer than the time the port has been open.
- `cocoa.blood`, `drawing.blood`, `panel.blood` and `farewell.blood` implement the native window, controls, graphics and motion.

Code is covered by the repository license. The compiled artwork includes Nucleo Pixel controls under the Nucleo license. No icon library or raw Nucleo collection is bundled.
