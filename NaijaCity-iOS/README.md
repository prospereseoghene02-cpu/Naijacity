# Naija City — Native iOS prototype

This folder contains the native SwiftUI + SceneKit project scaffold for Naija City.

## Xcode project

- Project: `NaijaCity.xcodeproj`
- Scheme: `NaijaCity`
- App entry: `NaijaCity/NaijaCityApp.swift`
- Gameplay view: `NaijaCity/GameplayTestView.swift`
- Bridge, camera and driving upgrades: `NaijaCity/LagosPrototypeUpgrades.swift`
- Optional content storage: `NaijaCity/ContentPackManager.swift`

## Included gameplay systems

- CMS / Marina waterfront scene, lagoon and Cathedral-inspired landmark massing.
- Procedural asphalt and building-window textures.
- Procedural Lekki–Ikoyi-inspired cable bridge deck, twin pylons, guardrails and stay cables.
- Gidi Cruiser-style SUV using `SCNPhysicsVehicle`.
- On-foot Karo test character, entering/exiting and touch controls.
- Day / Sunset / Night lighting.
- Chase, Hood and Cockpit camera presets.
- Comfort and Sport+ drive modes with different engine-force, steering and camera-FOV tuning.

The bridge builder creates a reusable SceneKit node group. The current scene places one span on the CMS approach; it is not yet the complete Lekki–Ikoyi bridge or Third Mainland interchange network.

## Optional content budget

The current planning ceiling is approximately **16 GB installed game content**, not 16 GB of active RAM. Keep the initial app bundle lean and download optional content after installation.

| Content bucket | Planning range |
|---|---:|
| Core app and code | 0.3–0.8 GB |
| Hero vehicles and interiors | 2.0–3.5 GB |
| Lagos map and landmarks | 5.0–7.0 GB |
| Audio and radio stems | 2.5–4.0 GB |
| Weather, skies and VFX | 1.5–2.5 GB |

These ranges total approximately 11.3–17.8 GB. The upper ends cannot all be selected together under a 16 GB ceiling; the final pack catalog must be budgeted and trimmed to stay within the cap. Downloaded content is separate from active memory use, so sector streaming and LODs remain necessary.

## ContentPackManager

`ContentPackManager.swift` stores optional ZIP archives under the app's Application Support directory. It requires HTTPS, checks HTTP success, verifies the expected file size, optionally verifies a SHA-256 checksum, stages a replacement before replacing an older archive, and reports start/completion through its progress callback.

Important: this manager currently **downloads and stores verified ZIP archives**. It does not yet extract them, register their assets with SceneKit, or stream sectors into the running scene. Those are separate content-loader tasks. The progress callback reports start and successful completion, not continuous byte-by-byte progress.

## Codemagic

The root `codemagic.yaml` retains the older Unity workflow and adds a separate native iOS Simulator build workflow named `naijacity-swift-ios-simulator`.

The simulator build is unsigned and produces an iOS Simulator app artifact. It verifies compilation in Codemagic when run, but it is not an installable iPad IPA. Installing on a physical iPad requires a correctly signed iOS app.

## Current prototype limitations

This remains an early native gameplay test, not the finished Naija City art build. The Cathedral, skyline and SUV are procedural placeholder geometry. The bridge is a single prototype span, not a complete bridge/interchange network. The project does not yet include final vehicle models, detailed interiors, production road splines, traffic AI, pedestrian AI, missions, motion-captured animation, audio, online networking or production-grade world streaming.
