# Naija City — Unreal Engine 5 project setup

## Purpose

Create the first real Unreal Engine project for Naija City as a separate workspace. This setup must not replace or delete the existing Unity, native iOS/SceneKit, or PlayCanvas work in this repository.

## Project identity

- Project name: `NaijaCity`
- Workspace: `UnrealEngine5/`
- Initial game mode: Story Mode
- First playable region: a compact, original Lagos Island district
- Main playable characters: Karo, Zee, and Bami
- Initial milestone: a real, playable vertical slice, not a mock-up

## Project creation requirements

Generate the project using a compatible installed Unreal Engine 5 release and the **Games → Third Person → C++** project template.

Recommended initial project choices:
- Project name: `NaijaCity`
- Project location: repository's `UnrealEngine5/` directory
- Target platform: initially Desktop for editor development; configure mobile scalability and device targets as a separate validation step
- Quality preset: Scalable
- Starter Content: enabled only if useful for temporary greyboxing; replace all placeholder content before presenting the game as production-ready
- Ray tracing: disabled
- Blueprint/C++: C++ project, with Blueprints available for authored content

Do not hand-author a fake project and call it runnable. The generated `.uproject`, engine version association, module files, target files, and build configuration must come from the actual UE5 project-generation workflow.

## Initial module and folder organization

Keep Naija City content under a dedicated root:

```text
UnrealEngine5/
├── NaijaCity.uproject
├── Config/
├── Content/
│   └── NaijaCity/
│       ├── Characters/
│       │   ├── Player/
│       │   ├── NPC/
│       │   └── Animation/
│       ├── Environments/
│       │   └── Lagos/
│       ├── Vehicles/
│       │   ├── Blueprints/
│       │   ├── Meshes/
│       │   └── Materials/
│       ├── Gameplay/
│       │   ├── Missions/
│       │   ├── Interaction/
│       │   └── SaveGame/
│       ├── UI/
│       ├── Audio/
│       └── Maps/
└── Source/
    └── NaijaCity/
```

## First C++ gameplay systems

Build these in dependency order:
1. Game module, GameInstance, and Story Mode GameMode.
2. Player character and Enhanced Input mapping for movement, camera, interaction, and vehicle entry/exit.
3. Character roster and controlled character switching for Karo, Zee, and Bami.
4. Vehicle interaction and a first original fictional vehicle with enter/exit and basic driving.
5. Mission state and checkpoint/save data.
6. Lagos test map, then a small authored district with roads, buildings, traffic, pedestrians, and mission objectives.

Use original fictional vehicle makes and model names. Do not use real-world manufacturer/model names or Rockstar/GTA vehicle names in the game.

## Performance and platform gates

- Design scalable content from the beginning; do not assume the high-end iPad target proves compatibility with iPhone XR.
- Profile CPU, GPU, memory, loading, thermal behavior, and frame pacing on real devices.
- Treat iPhone XR support as an explicit performance-validation gate, not a promise.
- Keep the agreed 8 GB content-delivery target in view, with streamed/optional content planned deliberately.
- Do not claim an installable iOS build exists until an actual signed IPA has been built and verified.
- iOS packaging/signing and Android packaging must be validated with the appropriate toolchains.

## Asset and licensing gate

Before importing any character, vehicle, music, or environment asset:
- Locate the actual source files, not only screenshots.
- Confirm the asset's license and permitted commercial/game use.
- Check mesh, skeleton, materials, textures, animation clips, scale, and mobile cost.
- Keep proprietary GTA V files and unlicensed third-party assets out of the project.

## Current status

This document is an implementation specification. It does not itself create a runnable UE5 project. The real project must be generated and opened in a compatible UE5 installation before source code or assets can be compiled and validated.
