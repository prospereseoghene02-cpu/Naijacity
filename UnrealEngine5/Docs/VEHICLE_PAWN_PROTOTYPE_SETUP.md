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


## Vehicle systems added in the next implementation pass

- Four wheel contact points now apply spring/damper suspension, tyre lateral resistance, per-wheel drive and braking forces.
- Wheel visual components can be assigned in the vehicle Blueprint and rotate/steer from the vehicle motion.
- Automatic forward gear selection (four simplified forward ratios plus reverse state) changes the drive-force multiplier.
- Brake, reverse and indicator point-light arrays can be assigned to the vehicle Blueprint. Indicators blink when `SetIndicator(-1)` or `SetIndicator(1)` is called; `SetIndicator(0)` turns them off.
- Mobile input can call `SetMobileThrottle`, `SetMobileSteering` and `SetMobileBrake` from touch controls.
- Engine, body and tyre condition values are exposed. `ApplyDamage` reduces body condition; engine and tyre condition can be adjusted by gameplay/Blueprint damage events.
- Engine, brake, suspension and handling upgrades are exposed through `ApplyUpgrade`.
- Vehicle door and window pivots, headlight toggling, paint changes, repair reset and entry/exit remain available.

## Garage service component

Add `UNaijaCityGarageServiceComponent` to a garage/service-station Actor Blueprint. Set its `TargetVehicle` to the vehicle currently parked in the service bay. The component exposes:

- `PurchaseRepair(Vehicle, PlayerCash, RemainingCash)`
- `PurchasePaint(Vehicle, PaintMaterial, Price, PlayerCash, RemainingCash)`
- `PurchaseUpgrade(Vehicle, UpgradeType, Strength, Price, PlayerCash, RemainingCash)`

All purchases reject invalid vehicles, insufficient funds and vehicles moving above the configured service speed. The player character now has a Naira wallet (`PlayerCash`, initial value configurable in the character Blueprint) and its Interact trace can request a paid repair from a garage component's assigned target vehicle. The garage component's paint and upgrade functions are intended to be called by the garage customisation UI Blueprint; they do not yet create that UMG screen automatically.

Suggested initial test prices (editable, not final economy balance):
- Full repair: ₦250,000 default.
- Paint: set per paint material in the UI.
- Engine/brake/suspension/handling upgrades: set per upgrade tier in the UI.

## Blueprint assembly checklist

1. Add four wheel visual meshes and assign them in `WheelVisuals`; align each mesh's local spin axis with the rotation code.
2. Set all four `WheelSetups` local positions, radii and spring/damper values to match the selected car.
3. Assign front/rear indicator lights to `IndicatorLights` in the order expected by the Blueprint (even indices = left, odd indices = right); assign brake and reverse lights.
4. Assign door hinge pivots, window panels, steering-wheel pivot, hand target scene components and headlights.
5. Add a garage actor with `NaijaCityGarageServiceComponent`; assign its parked `TargetVehicle`.
6. Build a UMG garage menu with repair, paint and four upgrade choices. Call the component's purchase functions, then update the wallet display from the returned RemainingCash only on success.
7. Bind mobile touch controls to the three Blueprint-callable mobile input methods and bind camera, exit, doors, windows, headlights and indicators to their respective vehicle actions.
8. Create an Animation Blueprint/Control Rig for driver hand IK. Use the exposed hand targets and steering input; the C++ steering wheel rotation alone does not animate the driver's hands.

## Validation status and remaining production work

These C++ changes are committed source code, not a verified build. The repository still does not contain a generated, runnable UE5 project, imported vehicle meshes, wheel meshes, driver skeletal mesh/animation assets, a garage level, or a finished UMG customisation screen. No Unreal compilation or real-device test has been performed.

The custom raycast vehicle is a development foundation. Before production use it needs tuning and validation for wheel contact stability, tyre slip curves, suspension travel, anti-roll behaviour, drivetrain/differential, braking distribution, collision response, damage effects, wheel alignment and network authority. Indicator and light components need actual Blueprint mesh/material assignments. Driver hand IK requires an authored animation asset. Mobile UI requires touch widgets and real-device performance testing.
