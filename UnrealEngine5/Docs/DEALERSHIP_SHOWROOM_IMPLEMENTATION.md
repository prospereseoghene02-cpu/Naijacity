# Naija City Dealership Showroom Implementation

Status: implementation specification for the first Story Mode dealership slice.

## Showroom layout

Build three clearly separated showroom zones. Each zone uses physical vehicle display stands with enough space for the player to walk around and inspect the vehicle.

### Standard Dealership
- Displays only catalogue entries whose acquisition class is `Standard`.
- Shows fictional vehicle name, body style, performance summary, condition/specification summary and Naira price.
- Primary action: Buy with Naira.
- On successful purchase, add the vehicle to the player's owned-vehicle records and deduct the configured Naira price.

### Premium Dealership
- Displays only entries whose acquisition class is `Premium`.
- Uses a more luxurious showroom presentation and display stand treatment.
- Shows the same key vehicle information plus premium equipment.
- Primary action: Buy with Naira.
- Premium vehicles remain earnable through normal in-game Naira progression.

### Exclusive Collection
- A separate showroom area with distinct display stands and premium lighting.
- Displays only `RealMoneyExclusive` entries.
- Includes SUVs, sedans, sports cars and other approved body styles; never restrict the collection to SUVs.
- Shows exclusive features such as bullet-resistant protection, reinforced tyres, advanced performance specification and selectable cabin ambient lighting.
- Primary action: purchase through the platform real-money store.
- Never show a Naira price or Naira checkout action for an exclusive vehicle.

## Vehicle display stand actor / Blueprint requirements

Create a reusable Blueprint actor named `BP_NaijaCityVehicleDisplayStand` when the UE project is available in the Editor. It should expose:
- Vehicle definition Data Asset reference.
- Display vehicle class / preview pawn class.
- Display transform and rotation controls.
- Optional slow turntable rotation.
- Interaction trigger for inspect / open catalogue details.
- Showroom zone class filter.
- A safe preview mode: displayed vehicle cannot be possessed, driven, damaged or added to ownership.
- Mobile-friendly interaction prompt and camera framing.

The display stand must validate that the referenced definition belongs to the zone's acquisition class before showing its purchase action. A mismatch should hide checkout and report a configuration error rather than offer the wrong payment route.

## Purchase flow

1. Player approaches a display stand and selects Inspect.
2. Show vehicle details and available features.
3. For Standard or Premium, show the Naira price and call `PurchaseCatalogueVehicleWithNaira`.
4. For Exclusive, open the platform store product identified by `RealMoneyProductId`.
5. Grant the exclusive vehicle only after a trusted platform/server entitlement verifier confirms the purchase. A client-side success message or UI flag is never sufficient.
6. Show a success/failure message and update the garage list.

## Exclusive interior ambient-light customisation

- Ambient lighting is available only on definitions with `bSupportsInteriorAmbientLighting`.
- Provide colour presets, custom colour selection, intensity slider and Off.
- Persist selected colour and intensity per owned vehicle instance.
- Suggested independently configurable zones: dashboard, front doors, footwells and rear cabin.
- Preview changes in the showroom inspection camera.
- Lighting is cosmetic only; it must not affect speed, handling, armour or damage resistance.

## Bullet-resistant vehicle feature

- Use per-definition protection values; do not apply a universal invulnerability flag.
- Bullet-resistant protection reduces eligible damage according to configured resistance and durability rules.
- Glass, tyres, body and other damage channels may have different resistance values in the final vehicle implementation.
- The vehicle remains destructible and repairable under game rules.

## Acceptance checks

- Standard stand rejects Premium and Exclusive definitions.
- Premium stand rejects Standard and Exclusive definitions.
- Exclusive stand rejects Standard and Premium definitions.
- Standard and Premium purchases use Naira only.
- Exclusive purchases cannot call the Naira purchase function.
- Failed Naira purchases do not deduct cash or leave an owned-vehicle record.
- Exclusive entitlement is not granted while a store transaction is pending, cancelled or failed.
- A confirmed entitlement is idempotent: repeated restore callbacks do not create duplicate ownership records.
- The display vehicle is a non-drivable preview and does not create a garage ownership record.
- Ambient-light choices persist per owned exclusive vehicle and remain cosmetic.
- All displayed vehicle brands and models are original Naija City designs.

## Current implementation boundary

The C++ catalogue definition and Naira purchase entry point are in source control. The actual UE level, display stand Blueprint, UMG screen, platform store integration, entitlement verifier, saved ambient-light preferences, vehicle assets and compiled gameplay tests are not yet implemented. Do not describe the dealership as playable until those pieces are built and verified in Unreal Editor.
