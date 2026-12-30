# Garage purchase transaction coordinator

## Added files

- `Source/NaijaCity/Public/NaijaCityGaragePurchaseLibrary.h`
- `Source/NaijaCity/Private/NaijaCityGaragePurchaseLibrary.cpp`

## Purpose

The Blueprint Function Library provides explicit Story Mode purchase entry points for vehicle upgrades and paint. It validates player, ownership component, vehicle, stable vehicle instance ID, price, service speed and available cash before applying a purchase.

Upgrade transactions:
- Require an owned vehicle record.
- Enforce a maximum of five levels per upgrade category.
- Update the saved ownership record and deduct Naira only after validation.
- Apply the runtime vehicle upgrade after the transaction succeeds.

Paint transactions:
- Require a non-empty stable paint ID and a valid material.
- Store the paint ID on the owned vehicle record.
- Deduct Naira and apply the selected material on success.

## Required Blueprint setup

1. Add `UNaijaCityVehicleOwnershipComponent` to the persistent Story Mode player/profile owner (not a temporary pawn if ownership must survive character switching).
2. Assign a stable vehicle instance GUID to each spawned owned vehicle and keep it paired with its ownership record.
3. On the garage confirmation button, call the matching function in this library.
4. Display the returned failure reason when the function returns false.
5. Refresh the wallet, paint selection and upgrade levels from gameplay components after success.
6. Do not let the widget call `ApplyUpgrade`, `SetVehiclePaint` or change the wallet directly.

## Important limitations

- This is a single-player transaction helper, not server-authoritative online economy code.
- Vehicle instance GUID assignment and vehicle-definition spawning still need to be connected to the actual vehicle registry.
- Upgrade strength and prices are supplied by the caller for now; production UI must read these from trusted vehicle/service data assets, not user-editable widget values.
- Paint ID-to-material lookup must be supplied by a trusted data registry.
- The helper has not been compiled or tested in Unreal Editor. It is source work only.
