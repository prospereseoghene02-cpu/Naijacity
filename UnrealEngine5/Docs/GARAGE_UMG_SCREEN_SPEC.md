# Naija City Garage UMG Screen — First Story Mode UI Specification

## Goal

Build the first usable garage menu for Story Mode. This screen is a UMG widget layered over a stationary vehicle in a garage service bay. It is not a mock-up of online functionality and does not claim to be implemented until the widget assets are created in a real Unreal project.

## Widget hierarchy

Create `WBP_NaijaCityGarage` with this hierarchy:

```text
WBP_NaijaCityGarage
└── SafeZone
    └── Overlay
        ├── GarageBackground (blur/tinted panel; keep 3D vehicle visible)
        ├── MainHorizontalBox
        │   ├── VehicleSummaryPanel
        │   │   ├── VehicleNameText
        │   │   ├── VehicleClassText
        │   │   ├── CashBalanceText
        │   │   └── ConditionPanel
        │   │       ├── EngineConditionBar
        │   │       ├── BodyConditionBar
        │   │       └── TyreConditionBar
        │   └── ServicePanel
        │       ├── CategoryTabs
        │       │   ├── RepairTab
        │       │   ├── PaintTab
        │       │   └── UpgradeTab
        │       ├── ServiceOptionsList
        │       ├── PriceText
        │       ├── ConfirmationText
        │       ├── ConfirmPurchaseButton
        │       └── CloseGarageButton
        └── StatusMessageText
```

## User flow

1. Player approaches a garage service point and interacts.
2. Game verifies that the player is in the service bay and the selected vehicle is stopped.
3. Open the widget and show the selected vehicle, current Naira balance and condition.
4. Player selects Repair, Paint or Upgrade.
5. Show the selected service, price in Naira and a clear confirmation prompt.
6. On confirmation, call the garage service once. Disable the confirm button while the request is being processed to prevent duplicate clicks.
7. On success, refresh the displayed balance, condition and upgrade level from the authoritative gameplay data.
8. On failure, preserve the balance and vehicle state and show a reason (insufficient cash, vehicle moving, vehicle not owned, invalid option or unavailable service).
9. Close the widget and return input focus to the player.

## Initial Story Mode service catalogue

| Service | Initial rule |
|---|---|
| Full repair | Configurable default price ₦250,000 |
| Paint | Select from approved original Naija City paint IDs; price is data-driven |
| Engine upgrade | Five levels maximum |
| Brake upgrade | Five levels maximum |
| Suspension upgrade | Five levels maximum |
| Handling upgrade | Five levels maximum |

Do not invent final paint prices or upgrade prices in widget logic. Put them in vehicle/service data assets so they can be balanced without editing the widget.

## Visual direction

- Distinct Naija City identity, not a GTA menu copy.
- Dark graphite surfaces, restrained warm highlights and legible white text.
- Large readable touch targets for iPad and controller navigation.
- Vehicle remains visible in the service bay; use the UI as an overlay rather than replacing the 3D scene with a static image.
- Display currency as Naira (₦), with thousands separators.
- Keep the selected option and purchase price visible before confirmation.
- Include keyboard/controller focus and mobile touch support.

## Blueprint integration rules

- The widget reads balance and vehicle data from gameplay components; it must not keep a second independent wallet value.
- The widget does not directly modify the pawn's upgrade values.
- Purchase requests go through the garage service component.
- Refresh the UI from the result after a successful transaction.
- Disable or close the widget if the player leaves the service bay, the vehicle is no longer valid, or the player loses control.
- Prevent double submission.
- The current garage C++ service methods are single-player scaffolding. Before online mode, move purchase validation and wallet mutation to the authoritative server.

## Acceptance checklist

- [ ] Menu opens only at a valid garage service point.
- [ ] Correct vehicle name/identity is displayed.
- [ ] Naira balance matches the player economy component.
- [ ] Condition bars reflect actual vehicle condition.
- [ ] Repair, paint and upgrade categories can be selected.
- [ ] Price is visible before purchase.
- [ ] Confirmation is required.
- [ ] Insufficient funds do not change cash or vehicle.
- [ ] Successful purchase updates cash and vehicle state once.
- [ ] Closing the menu restores player input.
- [ ] UI works with touch, keyboard and controller focus.

## Current status

This document defines the widget build contract. No UMG widget, garage level, vehicle preview asset or compiled UE5 project is present yet. Do not describe the garage UI as implemented until the actual UMG assets are created and tested.
