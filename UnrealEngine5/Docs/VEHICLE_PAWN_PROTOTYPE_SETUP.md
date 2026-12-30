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


## Expanded vehicle feature hooks

The vehicle pawn has now been extended with the following first-pass systems:

- Four configurable wheel contact points with line traces, spring/damper forces, lateral tyre resistance and per-wheel drive/brake flags.
- Chase and cockpit cameras.
- Player interaction can possess a stationary vehicle; the vehicle's `VehicleExit` action returns possession to the previous character.
- Optional headlight point lights and a headlight toggle.
- Optional steering-wheel pivot driven by steering input.
- Configurable door pivots with open/close animation.
- Configurable window panel components with raise/lower animation.
- Vehicle condition value, a repair/reset function and a paint-material setter.
- Exposed hand-target scene components for a future character/vehicle animation Blueprint.

## Required Blueprint setup for the expanded features

Create a child Blueprint and assign:
- A vehicle body mesh with collision suitable for physics simulation.
- Four wheel contact positions matching the vehicle's actual wheel centres. Adjust radius, rest length, spring, damper and drive/brake/steer flags.
- Door pivot components positioned at each hinge and add them to `DoorPivots` in consistent order.
- Window panel components and add them to `WindowPanels`; these components must be authored so their local Z movement matches the window travel direction.
- Steering wheel pivot and driver hand target scene components.
- Correctly positioned headlight components or replace the simple point lights with authored light assemblies.

Add input mappings:
- `VehicleThrottle`: W/S or mobile throttle/reverse.
- `VehicleSteer`: A/D or mobile steering.
- `VehicleBrake`: Space or mobile brake.
- `VehicleToggleCamera`: C.
- `VehicleExit`: E.
- `VehicleHeadlights`: L.

The player character's existing `Interact` trace now attempts to enter a hit vehicle pawn. The player must be close enough for the existing interaction trace and the vehicle must be nearly stationary.

## Honest implementation boundary

These additions are a first-pass custom raycast vehicle foundation, not a production-validated vehicle simulation. They still require compilation and tuning in the exact UE5 version. The force model is simplified and does not yet include a validated tyre slip curve, anti-roll bars, differential/gearbox, wheel rotational animation, ABS/traction control, collision damage, indicator blinking, or a tested mobile touch HUD.

The steering wheel pivot is rotated from input, but driver hand animation is not automatic: create an Animation Blueprint/Control Rig that uses the exposed hand targets and steering input to pose the character's arms and hands. Door/window motion requires the Blueprint child to assign the correct pivot/panel components.

The headlight toggle uses basic point lights; brake lamps, reverse lamps and turn-signal lamp meshes/materials still need authored components and blink timing. The repair function resets the condition value and physics velocity and restores the default paint; it is not yet a full garage economy or damage-repair gameplay loop. The paint setter changes material slot 0 only; use a dedicated material instance and correct slot mapping for each vehicle.

No source change should be described as compiled, playable or validated until opened and built in Unreal Editor and tested on a real device.
