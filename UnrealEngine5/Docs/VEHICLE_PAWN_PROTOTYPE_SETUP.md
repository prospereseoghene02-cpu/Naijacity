# Naija City Vehicle Pawn — Prototype Setup

## Scope

`ANaijaCityVehiclePawn` is the first generic physics-driven vehicle pawn and camera prototype. It is not a finished wheel/suspension simulation and has not been compiled or tested in Unreal Editor.

## Create a vehicle Blueprint

1. Generate the real UE5 project from the C++ Third Person template as described in `UE5_PROJECT_CONFIGURATION.md`.
2. Compile the C++ module.
3. Create a Blueprint child of `NaijaCityVehiclePawn` under `Content/NaijaCity/Vehicles/Blueprints`.
4. Assign an original, licensed vehicle body mesh to the inherited `VehicleBody` component.
5. Confirm the mesh has a suitable collision body. The root component must simulate physics and collide with the world.
6. Adjust the mass, drive force, steering torque, brake strength, maximum speed and camera locations for the selected vehicle class.
7. Place a test instance on a simple flat test track and possess it from a player controller for testing.

The prototype uses a single physics body. It does not yet provide separate wheel meshes, suspension, tyre friction tuning, drivetrain simulation, gear shifting, wheel steering animation, damage, lights or vehicle entry/exit.

## Input mappings

Add these legacy Action/Axis mappings in Project Settings → Input. The pawn currently binds the classic `UInputComponent` input system.

| Mapping | Example binding | Meaning |
|---|---|---|
| `VehicleThrottle` | W = +1, S = -1 | Accelerate / reverse |
| `VehicleSteer` | A = -1, D = +1 | Steer |
| `VehicleBrake` | Space = 1 | Brake |
| `VehicleToggleCamera` | C | Switch camera |

The exact steering sign can be adjusted to match the vehicle mesh orientation and desired handling.

## Camera modes

- Chase camera: spring-arm mounted behind the vehicle with camera lag.
- Cockpit camera: fixed camera mounted inside the vehicle body.

The cockpit camera is only a viewpoint placeholder. A real interior mesh, steering wheel, dashboard, seats, mirrors, windows, pedals and animated driver hands must be authored and positioned separately. The camera does not create these interior parts.

## Important physics limitations

The current prototype applies forward/reverse force to one simulated body and yaw torque for steering. Braking currently increases linear damping rather than applying per-wheel brake torque. This is suitable only for an early control/feel test on a simple flat track.

Before production use, replace or extend this with a proper vehicle dynamics solution: wheel collision/suspension, tyre grip, weight transfer, steering geometry, drivetrain and braking. Test stability at low and high speeds and on slopes. Do not use the default force values as final tuning for every vehicle.

## Mobile and performance notes

The current input bindings are desktop test mappings. They are not a mobile touch HUD. A mobile control layer should call the same throttle, steering, brake and camera actions through Blueprint-callable methods or Enhanced Input actions. Profile on real target devices; do not assume desktop physics performance proves iPhone/iPad compatibility.
