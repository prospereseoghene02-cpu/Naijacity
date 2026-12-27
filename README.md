# Naija City — Fresh Project

Independent new iOS game project. It does not depend on ConfigStudio.

## Current prototype
- SwiftUI main menu
- Nigeria catalogue: all 36 states and Abuja FCT
- Search by state/capital and filter by geopolitical zone
- Initial SceneKit Lagos free-roam test scene
- Basic touch movement controls
- XcodeGen project definition
- Codemagic unsigned build workflow

## Build with Codemagic
1. Create a NEW GitHub repository named `NaijaCity`.
2. Upload the contents of this folder to the repository root (not the containing folder).
3. In Codemagic, add the new repository as a NEW application.
4. Select workflow `ios-naija-city`.
5. Start the build and inspect the logs.

## Important build/distribution note
This workflow produces an unsigned `.app` artifact for build validation. It is not a signed, installable iPhone/iPad app. Device installation and TestFlight distribution require appropriate Apple signing/provisioning.

## Prototype limitations
The current SceneKit scene uses procedural placeholder geometry. The character is a capsule, buildings are block shapes, and the movement controls are a first-pass prototype. It does not yet contain production art, detailed Lagos districts, traffic AI, missions, vehicles, multiplayer, purchases, or the full national 3D map.

## Targets
- iPhone XR and newer, subject to performance optimization.
- iPad, including 13-inch iPad Pro M4.
- Android will require a separate Android renderer/build target; this iOS project does not itself build Android.
