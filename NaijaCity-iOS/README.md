# Naija City — Native iOS prototype

This folder contains the first native SwiftUI + SceneKit app scaffold for Naija City.

## Xcode project

- Project: `NaijaCity.xcodeproj`
- Scheme: `NaijaCity`
- Main view: `NaijaCity/GameplayTestView.swift`
- App entry: `NaijaCity/NaijaCityApp.swift`

The test view includes a CMS / Marina environment blockout, lagoon, Cathedral-inspired landmark silhouette, office blocks, a Gidi Cruiser-style SUV using `SCNPhysicsVehicle`, an on-foot player capsule, touch controls and Day / Sunset / Night lighting.

## Codemagic

The root `codemagic.yaml` retains the old Unity workflow and adds a separate native iOS Simulator build workflow named `naijacity-swift-ios-simulator`.

The simulator build is unsigned and produces an iOS Simulator `.app` artifact. It verifies that the native Swift project compiles in Codemagic, but it is not an installable iPad IPA. Installing on a physical iPad requires a correctly signed iOS app.

## Current prototype limitations

This is a first native gameplay test, not the finished Naija City art build. The Cathedral, skyline and SUV are procedural placeholder geometry. It does not yet contain the final vehicle model, detailed cockpit, bridge spline network, traffic AI, pedestrian AI, missions, animation assets or production streaming.
