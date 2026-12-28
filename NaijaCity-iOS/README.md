# Naija City — Native iOS prototype

This folder contains the native SwiftUI + SceneKit project scaffold for Naija City.

## Xcode project

- Project: NaijaCity.xcodeproj
- Scheme: NaijaCity
- App entry: NaijaCity/NaijaCityApp.swift
- Gameplay view: NaijaCity/GameplayTestView.swift
- Bridge, camera and driving upgrades: NaijaCity/LagosPrototypeUpgrades.swift
- ZIP archive storage: NaijaCity/ContentPackManager.swift
- Manifest file installer: NaijaCity/PackExtractor.swift
- World-sector streaming: NaijaCity/SectorStreamer.swift
- Streaming/storage HUD: NaijaCity/StreamingHUD.swift

## Included systems

- CMS / Marina waterfront scene, lagoon, Cathedral-inspired landmark massing and office blocks.
- Procedural asphalt and building-window textures.
- Reusable Lekki–Ikoyi-inspired cable bridge deck, twin pylons, guardrails and stay cables.
- Catmull–Rom swept road geometry for the Third Mainland interchange fallback.
- Distance-based CMS, Lekki–Ikoyi and Third Mainland sector loading/unloading.
- Hysteresis radii to avoid repeated load/unload cycles at sector boundaries.
- Background sector asset construction with SceneKit graph attachment on the main queue.
- Optional .scn and .usdz sector assets loaded from installed content-pack directories.
- Gidi Cruiser-style SUV using SCNPhysicsVehicle.
- On-foot Karo test character, entering/exiting and touch controls.
- Day / Sunset / Night lighting.
- Chase, Hood and Cockpit camera presets.
- Comfort and Sport+ drive modes.
- Debug HUD showing resident sector IDs and installed pack storage against a 16 GB planning ceiling.

## Content packs and installation

ContentPackManager.swift stores optional ZIP archives in Application Support and checks HTTPS, HTTP status, expected size and an optional SHA-256 checksum. It can report total installed file bytes.

PackExtractor.swift provides the zero-third-party-library manifest file installer. The manifest lists each file (for example, cms_block.scn, lekki_ikoyi_bridge.usdz, textures or audio) with an HTTPS URL, expected byte count and optional SHA-256. Files are downloaded into a staging directory and the pack is swapped into place only after all entries validate. Relative paths are checked to prevent path traversal.

Important: iOS Foundation does not provide a ZIP extraction API. The manifest installer does not unzip a pack.zip; it downloads individual files directly. If we later choose zipped packs, add a reviewed ZIP library such as ZIPFoundation, or extract assets before hosting them as individual manifest entries.

The HUD reads the installed byte count at startup and shows resident sector names during gameplay. Call refreshInstalledPackStorage() after a pack installation to refresh the displayed storage amount. The progress callback reports completed file transfers, not byte-by-byte network progress.

## Sector definitions

| Sector | Pack ID | Load radius | Unload radius | Fallback |
|---|---|---:|---:|---|
| CMS core | lagos_cms_pack_v1 | 240 m | 320 m | Lightweight CMS block details |
| Lekki–Ikoyi span | bridge_arteries_v1 | 260 m | 350 m | Procedural cable-stayed bridge |
| Third Mainland interchange | third_mainland_pack_v1 | 320 m | 420 m | Curved multi-level ramp mesh |

The bridge and interchange sector roots are positioned at their world centres. Downloaded scene files are expected to be authored around a local origin.

## Content-size planning

The planning ceiling is approximately **16 GB of installed game content**, not 16 GB of active RAM. Sector streaming and LODs remain necessary.

| Content bucket | Planning range |
|---|---:|
| Core app and code | 0.3–0.8 GB |
| Hero vehicles and interiors | 2.0–3.5 GB |
| Lagos map and landmarks | 5.0–7.0 GB |
| Audio and radio stems | 2.5–4.0 GB |
| Weather, skies and VFX | 1.5–2.5 GB |

The maximum values total 17.8 GB, so the final optional pack catalogue must be trimmed or made mutually optional to remain below the 16 GB ceiling.

## Codemagic

The root codemagic.yaml retains the older Unity workflow and adds a separate native iOS Simulator build workflow named naijacity-swift-ios-simulator.

The simulator build is unsigned and produces an iOS Simulator app artifact. It verifies compilation when run in Codemagic, but it is not an installable iPad IPA. Installing on a physical iPad requires a correctly signed iOS app.

## Current prototype limitations

This remains an early native gameplay test, not the finished Naija City art build. The Cathedral, skyline and SUV are procedural placeholder geometry. The bridge builder is a single-span prototype, while the Third Mainland interchange is an early swept-mesh fallback. The content manager does not yet register imported assets with a production asset catalog or stream detailed traffic, pedestrians, missions, online networking, motion-captured animation, audio or the final world art.


## AI traffic and collision promotion

`TrafficManager.swift` adds a lightweight waypoint traffic prototype for the CMS and Lekki–Ikoyi approach:

- Two opposing waypoint lanes based on the supplied CMS/bridge coordinates.
- Eight active traffic cars by default, with a hard cap of sixteen.
- Kinematic SceneKit bodies while following lanes.
- Per-lane forward-gap checks and speed-limit-based target speeds.
- Distance-based remote traffic repositioning.
- SceneKit contact delegate hook that promotes a struck traffic car to a dynamic rigid body and applies an impact impulse.
- A public `onTrafficImpact` callback on the gameplay controller for future character reaction, camera shake or damage systems.

The HUD now reports active traffic and how many vehicles have been promoted to physics. The collision callback currently handles vehicle rigid-body response; it does not yet implement an active-ragdoll character reaction. Traffic paths are an initial CMS / Lekki–Ikoyi test route, not a complete national road graph.
