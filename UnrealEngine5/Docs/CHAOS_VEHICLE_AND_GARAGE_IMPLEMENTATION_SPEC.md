# Naija City — Chaos Vehicle and Garage Implementation Specification

## Status and scope

This is the implementation contract for the first drivable Story Mode vehicle and its garage workflow. It is deliberately engine-version-neutral until the project is generated in the exact UE5 version that will be used. It does not claim that Chaos Vehicles is enabled, compiled, or running.

The existing `ANaijaCityVehiclePawn` is retained as a prototype/reference. Do not delete it until a replacement Chaos vehicle passes the acceptance tests in this document.

## 1. Runtime vehicle architecture

### Primary actor

Create `ANaijaCityChaosVehiclePawn` as the player-possessable vehicle actor. It owns presentation, interaction, camera switching and occupant state. It must not implement a second custom tyre/suspension simulation alongside Chaos.

Required responsibilities:
- Own the vehicle skeletal mesh and Chaos wheeled movement component.
- Expose stable Blueprint-callable throttle, steering, brake, handbrake and gear input functions for keyboard/controller and mobile HUD.
- Clamp inputs and return all controls to zero on unpossess, exit, pause and input cancellation.
- Expose current speed, gear, engine state, wheel contact state and vehicle condition for HUD/animation.
- Support chase and cockpit cameras.
- Enforce a single driver and safe entry/exit.
- Keep visual systems (lamps, doors, windows, mirrors) separate from the physics component.

### Wheel configuration

Create separate front and rear wheel configuration classes only if the selected UE5 Chaos API supports the intended subclassing pattern. Otherwise use data-driven wheel setup assets and the engine's supported wheel class.

Front axle requirements:
- Steering enabled with a tunable maximum angle.
- Service brake and handbrake response.
- Correct radius, width, mass and suspension travel for the actual mesh.

Rear axle requirements:
- Steering disabled for the initial standard vehicle.
- Drive configuration follows the vehicle's drivetrain asset.
- Service brake and handbrake response.

Do not assume wheel order or a fixed wheel radius. Configure each wheel against the imported skeletal mesh's wheel bones and measured dimensions.

### Vehicle tuning data

Each vehicle model must have a tuning asset with:
- Vehicle identity (original Naija City fictional brand/model identifier).
- Mass and centre-of-mass offset.
- Engine torque curve and maximum RPM.
- Gear ratios, reverse ratio, final drive and shift thresholds.
- Differential type and front/rear torque split.
- Maximum steering angle and steering response curve.
- Brake torque, handbrake torque and ABS setting where supported.
- Wheel radius/width, suspension spring/damping and travel.
- Tyre friction/lat-long grip configuration supported by the selected Chaos version.
- Camera offsets and cockpit camera transform.
- Vehicle condition limits and service prices.

All values must be measured/tuned against the actual mesh and a repeatable test track. The numbers in the old custom pawn are not validated tuning values and must not be copied as production defaults.

## 2. Vehicle animation and cockpit

The vehicle animation layer reads wheel state from the Chaos movement component and drives:
- Wheel spin per wheel using its actual radius.
- Front wheel steering angle.
- Per-wheel suspension compression.
- Brake/handbrake visual state if the mesh has animated elements.
- Steering wheel rotation.
- Driver hand IK targets and upper-body pose through the chosen Animation Blueprint/Control Rig workflow.

The hand target scene components in the old pawn are not an animation implementation. The imported character skeleton, retargeting compatibility, Control Rig/IK setup and animation assets must be validated.

Cockpit asset requirements:
- Driver seat and correct seated transform.
- Steering wheel, pedals, gear selector and dashboard meshes.
- Functional camera placement with no clipping through the cabin.
- Material/emissive slots for headlights, brake lamps, reverse lamps and indicators.
- Door hinge pivots and window meshes authored per vehicle; do not assume a shared local axis across all models.

## 3. Entry and exit state machine

Use explicit states:
- `Unoccupied`
- `Entering`
- `Occupied`
- `Exiting`

Rules:
1. Entry is allowed only when the vehicle is stopped, the seat is available and the character can reach the entry point.
2. Reserve the driver seat before starting the entry sequence.
3. Disable conflicting character movement/input during the transition.
4. Attach/position the character using authored seat and animation data.
5. Possess the vehicle only when the transition is ready.
6. Exit is allowed only at a validated clear location. Sweep/check the proposed exit capsule against world collision before moving the character.
7. Restore character possession and movement only after the exit transition.
8. Clear occupant references and all vehicle input on successful exit.
9. Handle interruption, destruction, streaming and controller loss without leaving the character or vehicle in a stuck state.

The first prototype may use a simple snap-to-seat transition, but it must still enforce occupancy and safe exit checks.

## 4. Garage interaction and purchase transaction

The garage UI is a separate UMG screen, not a direct repair call from the world interaction trace.

### Garage screen sections
- Vehicle identity and preview.
- Condition: body, engine, tyres.
- Repair quote.
- Paint selection and preview.
- Upgrade categories: engine, brakes, suspension, handling.
- Current upgrade level and next-level preview.
- Naira balance and purchase confirmation.
- Clear success/failure feedback.

### Transaction contract

The garage service must validate all of the following before applying changes:
- A valid owned vehicle is in the service bay.
- Vehicle speed is below the configured service threshold.
- The selected option is valid and available.
- Price is non-negative and player balance is sufficient.
- The purchase has not already been submitted.

For single-player, the service operation must calculate the new balance, apply the vehicle change, and commit the balance only on success. Avoid a UI-side sequence that can deduct cash and then fail to apply the upgrade.

For future online mode, the server owns vehicle ownership, price validation, wallet balance, purchase idempotency and persisted upgrade state. Never accept a client-provided cash balance as authority.

### Upgrade persistence

Represent upgrades as stable identifiers and levels rather than only adding arbitrary floats to the pawn at runtime. A saved vehicle record should include:
- Stable vehicle instance ID.
- Vehicle definition/model ID.
- Ownership status.
- Paint/customisation ID.
- Engine, brake, suspension and handling upgrade levels.
- Condition values.
- Garage/service history only if required by gameplay.

The runtime vehicle derives effective tuning from its base vehicle definition plus saved upgrade levels. Loading the same save must reproduce the same setup.

## 5. Save/load boundary

Keep persistent ownership/customisation data separate from transient runtime state. Do not save raw actor pointers or assume an actor remains valid across level travel.

Use the project's chosen SaveGame/profile architecture once the generated project and save slot policy are established. Save schema must be versioned so future tuning fields can be added without invalidating older player saves.

## 6. Required test track and acceptance gates

Build a small isolated vehicle test map before integrating the vehicle into the Lagos story level.

| Test | Pass condition |
|---|---|
| Start/stop | Vehicle accelerates smoothly and returns to rest without drifting on flat ground |
| Reverse | Reverse input produces controlled backward movement with correct reverse indication |
| Gear shifts | Forward shifts are repeatable and do not cause extreme speed/torque spikes |
| Steering | Vehicle turns predictably at low and high speeds without unexplained yaw torque |
| Braking | Service brake stops the vehicle consistently; handbrake produces a controllable rear lock/slide where configured |
| Suspension | All wheels respond to bumps and slopes without visible mesh separation or unstable oscillation |
| Collision | Vehicle remains stable after low-speed and moderate-speed impacts |
| Entry | Only one character can enter; input is disabled during transition |
| Exit | Exit is rejected when blocked and succeeds at a clear location |
| Cockpit | Camera, steering wheel, dashboard and driver pose align with the actual imported asset |
| Garage | Insufficient funds, invalid vehicle and moving-vehicle purchases are rejected without changing cash or vehicle |
| Persistence | Saved paint and upgrade levels restore identically after reload |

Record engine version, device/build target, test conditions and results. A source commit alone does not count as a passed test.

## 7. Required inputs before engine-specific code

Before adding Chaos-specific C++ includes, module dependencies or project plugin settings, confirm:
1. Exact UE5 version (for example, 5.x.y).
2. Whether the Chaos Vehicles plugin is installed and enabled in that engine build.
3. The plugin descriptor's actual runtime module names.
4. Whether the generated project uses the standard Chaos wheeled vehicle classes or a project-specific wrapper.

Then implement against that installed version's headers and official documentation. Do not guess module names or copy code from a different UE5 release.

## 8. Current limitations

- No generated `.uproject` is present in this repository.
- No UE5 compiler/build output has been supplied.
- No imported vehicle skeletal mesh, wheel bones, Physics Asset, animation Blueprint, Control Rig or garage UMG assets are present.
- This document is a grounded implementation specification, not a working vehicle or completed garage.


## 9. Epic documentation references checked

The architecture above follows Epic's standard Chaos Vehicles workflow, not the separate Chaos Modular Vehicles workflow:

- Standard vehicle setup: https://dev.epicgames.com/documentation/unreal-engine/how-to-set-up-vehicles-in-unreal-engine
- Standard vs. modular system overview: https://dev.epicgames.com/documentation/unreal-engine/chaos-modular-vehicles-overview
- Standard vehicle conversion guidance: https://dev.epicgames.com/documentation/unreal-engine/how-to-convert-physx-vehicles-to-chaos-in-unreal-engine

Epic's standard setup guide identifies the skeletal mesh, Physics Asset, Animation Blueprint, vehicle Blueprint, wheel Blueprints and engine torque curve as the core vehicle assets. It also describes the Wheel Controller animation workflow and wheel bone assignments. The modular system instead builds a vehicle from Geometry Collections and simulation components; that is not the first-car path selected here.

These references currently resolve to UE 5.9 documentation. They are guidance, not confirmation that the user's eventual installed engine is 5.9. Recheck API headers, plugin descriptor and module dependencies against the exact installed UE5 version before adding Chaos-specific C++ code.
