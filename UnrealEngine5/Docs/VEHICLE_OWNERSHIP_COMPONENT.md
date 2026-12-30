# Vehicle ownership component — integration notes

## Added source

- `Source/NaijaCity/Public/NaijaCityVehicleOwnershipComponent.h`
- `Source/NaijaCity/Private/NaijaCityVehicleOwnershipComponent.cpp`

The component stores a player's owned vehicle records using stable instance GUIDs and stable vehicle definition IDs. Each record includes paint ID, upgrade levels (0–5), condition values and ownership state. It exposes add, remove, ownership check, record lookup and validated record update functions.

## Integration requirements

1. Add the component to the player state/profile owner chosen by the Story Mode save architecture. Do not attach it to a temporary pawn if ownership must survive character switching.
2. Add a SaveGame object and serialize this component's SaveGame properties through the project's selected save slot flow. The component does not create or write a save slot by itself.
3. Resolve `VehicleDefinitionId` against a trusted vehicle data registry when spawning a vehicle. Never store actor pointers in the save record.
4. On garage purchase, update the record only after the service transaction succeeds. The UI must not directly modify upgrade levels.
5. For future online mode, move ownership and purchase mutation to the authoritative server; client-side component data is not trusted.
6. Add migration/version handling to the owning SaveGame object before shipping persistent saves.

## Current boundaries

This is a data component, not a complete dealership, garage UI, save-slot system, or network authority implementation. It has not been compiled in Unreal Editor. It deliberately does not depend on Chaos headers so it can be reviewed independently of the exact Chaos plugin version.
