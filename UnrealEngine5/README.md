# Naija City — Unreal Engine 5 workspace

This directory is reserved for the separate Unreal Engine 5 implementation of Naija City.

## Separation and preservation

- This workspace is independent of the existing Unity project under `Assets/`.
- The native iOS/SceneKit work under `NaijaCity-iOS/` remains preserved.
- The PlayCanvas work under `playcanvas/` remains preserved.
- Do not copy third-party game files, proprietary assets, or assets without verified licenses into this project.

## Planned Unreal project layout

```text
UnrealEngine5/
├── NaijaCity.uproject       # Add after Unreal Engine 5 project is generated
├── Config/
├── Content/
│   └── NaijaCity/
│       ├── Characters/
│       ├── Environments/
│       ├── Vehicles/
│       ├── Audio/
│       ├── UI/
│       └── Gameplay/
├── Source/
└── Docs/
```

## Current status

**Planning scaffold only.** This folder is not yet a runnable Unreal project: the `.uproject`, engine-generated source files, content, and build configuration must be created using a compatible Unreal Engine 5 installation.

## First production targets

1. Establish the UE5 project and target platforms.
2. Audit original/licensed character and vehicle assets.
3. Build the first Lagos Story Mode production environment.
4. Implement character switching, vehicle entry/exit, driving, missions, and save/load.
5. Profile performance on target iPhone/iPad hardware before committing to device support.

All existing projects remain reference material; no existing project files are replaced by this scaffold.
