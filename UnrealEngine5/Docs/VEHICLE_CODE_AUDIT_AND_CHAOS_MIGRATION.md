# Naija City Vehicle Code Audit and Chaos Vehicles Migration Plan

## Audit scope

Reviewed on the current `main` branch:
- `Source/NaijaCity/Public/NaijaCityVehiclePawn.h`
- `Source/NaijaCity/Private/NaijaCityVehiclePawn.cpp`
- `Source/NaijaCity/Public/NaijaCityGarageServiceComponent.h`
- `Source/NaijaCity/Private/NaijaCityGarageServiceComponent.cpp`
- `Source/NaijaCity/Public/NaijaCityPlayerCharacter.h`
- `Source/NaijaCity/Private/NaijaCityPlayerCharacter.cpp`

This was a source-level review only. No Unreal Engine installation or compiler was available, so this is not a successful build report.

## Findings and corrections required

1. **Custom raycast vehicle is not production-ready.** It uses visibility-channel line traces and simplified spring/side-force approximations. It has no wheel slip curves, anti-roll bars, differential, torque curve, transmission ratios, ABS, traction control, robust collision response or validated handling model.
2. **Reverse gear is only a state variable.** The current automatic gear code sets `CurrentGear` to -1 but the force multiplier path does not model reverse gearing/torque correctly. Reverse must be implemented explicitly in the drivetrain or delegated to Chaos Vehicles.
3. **Steering is applied twice conceptually.** Front wheel force direction changes and a body yaw torque is also applied. Tune or remove the extra torque when migrating to a wheel-based vehicle system; do not stack both without measured validation.
4. **Wheel visual animation is approximate.** It assumes wheel radius 34 cm and fixed front indices. It needs per-wheel radius, local spin axis, steer flags and suspension position; prefer wheel animation driven by Chaos wheel state.
5. **Indicator and lamp implementation is placeholder-level.** Point lights do not replace lamp meshes/material emissive states, and indicator state must be explicitly set/reset by controls. A production implementation needs lamp component references and tested blink timing.
6. **Driver hand animation is not implemented.** Hand target scene components alone do not pose a skeletal mesh. Add a Control Rig/Animation Blueprint using IK and actual vehicle steering data.
7. **Door/window motion is component-driven.** Blueprint children must supply hinge pivots and glass components; window motion currently assumes local Z. Verify per asset.
8. **Garage wallet handling needs a single authority.** The current service component accepts a cash value and returns a balance; the UI/gameplay caller must apply that balance only after a successful purchase. Online mode must never trust a client-provided cash value.
9. **Garage interaction currently triggers the repair function directly.** It is a temporary interaction path, not a finished menu. Replace it with a garage UI flow that selects repair, paint and upgrade options, previews prices, confirms purchases, then updates the wallet and vehicle.
10. **Damage model is incomplete.** `ApplyDamage` currently reduces body condition only. Collision zones, engine/tyre damage, cosmetic deformation and repair pricing based on damage remain to be designed.
11. **Input mapping is not configured by code.** The project must define the legacy mappings or migrate all player/vehicle input to Enhanced Input. Mobile UI should call stable Blueprint-callable vehicle control functions and release input to zero on touch end.
12. **Vehicle entry/exit needs safety checks.** Add occupancy state, a valid exit-position sweep, animation/door sequencing, controller restoration and prevention of multiple controllers entering one vehicle.

## Recommended Chaos Vehicles architecture

Use the UE5 Chaos Vehicles plugin as the vehicle simulation foundation, subject to the exact engine version and plugin availability.

Planned asset and code structure:

```text
UnrealEngine5/
  Config/
    DefaultEngine.ini
  Source/NaijaCity/
    Public/
      Vehicles/
        NaijaCityChaosVehiclePawn.h
        NaijaCityVehicleWheelFront.h
        NaijaCityVehicleWheelRear.h
        NaijaCityVehicleAnimInstance.h
      Garage/
        NaijaCityGarageServiceComponent.h
        NaijaCityVehicleOwnershipComponent.h
    Private/
      Vehicles/
        NaijaCityChaosVehiclePawn.cpp
        NaijaCityVehicleWheelFront.cpp
        NaijaCityVehicleWheelRear.cpp
        NaijaCityVehicleAnimInstance.cpp
      Garage/
        NaijaCityGarageServiceComponent.cpp
        NaijaCityVehicleOwnershipComponent.cpp
  Content/NaijaCity/Vehicles/
    Meshes/
    Physics/
    Wheels/
    Blueprints/
    Animation/
    Materials/
  Content/NaijaCity/Garage/
    UI/
    Blueprints/
```

### Chaos setup gates

1. Generate a real UE5 C++ project from the intended engine version.
2. Enable Chaos Vehicles plugin in the project and confirm its exact module names from the installed engine version.
3. Add the corresponding module dependency to Build.cs only after confirming the installed plugin module descriptor.
4. Import an original licensed vehicle skeletal mesh with correct bone hierarchy and a Physics Asset.
5. Create front and rear Chaos wheel classes with correct radius, width, suspension, steering and brake settings.
6. Create the vehicle animation Blueprint to update wheel rotation, steering and suspension from Chaos movement component data.
7. Configure torque curve, transmission, differential, engine, brakes, steering and tyre friction.
8. Create a test track with flat ground, slopes, bumps and collision obstacles.
9. Validate acceleration, braking, reverse, turning, rollover, suspension travel and camera behaviour.
10. Profile on target hardware before making performance claims.

### Garage UI and economy flow

The garage menu should:
- Detect and display the vehicle in the service bay.
- Show current vehicle condition and upgrade levels.
- Preview paint choices on the actual vehicle.
- Show each service price in Naira.
- Require a confirmation step before spending.
- Reject purchases when the vehicle is moving, not in the bay or the player lacks funds.
- Apply wallet deduction and vehicle changes as one successful transaction.
- Save ownership, paint and upgrade state.
- In online mode, perform all purchase validation and wallet mutation on the authoritative server.

Initial single-player service price may remain configurable at ₦250,000 for a full repair; final balancing is pending.

## Do not claim completion yet

No Chaos Vehicles pawn, wheel Blueprint, animation Blueprint, garage UMG screen, imported vehicle asset or generated `.uproject` has been created by this audit. The existing custom pawn remains as a reference/fallback until a real UE5 project can compile and validate the Chaos implementation. This document is a plan and audit, not evidence of a successful build.
