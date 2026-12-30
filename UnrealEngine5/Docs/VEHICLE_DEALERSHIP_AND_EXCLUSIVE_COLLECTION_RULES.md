# Naija City Vehicle Dealership and Exclusive Collection Rules

Status: approved design rules for implementation. This document does not claim that storefront UI, payment processing, vehicle assets, or in-game effects have been built or tested.

## 1. Vehicle acquisition classes

Every vehicle definition must have exactly one acquisition class:

| ID | Player-facing name | Payment source |
|---|---|---|
| `Standard` | Standard Dealership | In-game Naira only |
| `Premium` | Premium Dealership | In-game Naira only |
| `RealMoneyExclusive` | Exclusive Collection | Real money only |

The class is authoritative. A vehicle marked `RealMoneyExclusive` must never expose a Naira price, Naira checkout action, mission reward route, or standard/premium dealership listing. Do not silently convert a failed real-money transaction into an in-game purchase.

## 2. Vehicle body styles

The Exclusive Collection is not SUV-only. It may include:
- Luxury SUVs and protected utility vehicles.
- Luxury sedans.
- Sports cars and grand tourers.
- Other original Nigerian-inspired vehicle body styles.

Each entry must use Naija City's fictional vehicle brand and model names. Do not use real manufacturer/model names or third-party game vehicle names.

## 3. Exclusive vehicle feature tier

Exclusive vehicles are designed to offer a distinct premium feature package, which can include:
- Bullet-resistant body and glazing, represented by gameplay damage-resistance values.
- Reinforced tyres and improved puncture resistance.
- Higher-quality performance tuning, braking, suspension and handling.
- Advanced cameras, dashboard displays and vehicle convenience features.
- Detailed luxury interiors and selectable interior ambient lighting.

These are vehicle-specific features, not a blanket promise that every exclusive car has identical statistics. Balance each vehicle individually. Protection must have limits and must not make the vehicle indestructible.

## 4. Interior ambient lighting

Exclusive vehicles support configurable cabin ambient lighting:
- A curated colour palette plus a custom colour picker where supported.
- Saved selection per owned vehicle.
- Preview in the showroom/customisation UI before purchase where possible.
- Separate channels or zones may be authored for dashboard, doors, footwells and rear cabin.
- Lighting must be cosmetic and must not affect vehicle performance.
- Provide intensity control and an off setting; avoid excessive brightness that obscures driving visibility.

Ambient lighting is an exclusive-collection feature under the current design decision. It must not be assumed for Standard or Premium vehicles unless a later design decision explicitly adds it.

## 5. Dealership presentation

- Standard Dealership: standard catalogue and Naira checkout.
- Premium Dealership: premium catalogue and Naira checkout.
- Exclusive Collection: separate showroom area, display stands, inspection and real-money checkout only.

All three showrooms use inspectable vehicle display stands. The displayed vehicle must match the selected catalogue entry and its actual feature configuration.

## 6. Purchase and entitlement safeguards

Real-money purchases must use the platform's approved store/payment system; never collect or store card details in the game. Grant an exclusive vehicle only after the platform confirms the transaction. Handle pending, cancelled, failed, restored and refunded purchases distinctly. Prevent duplicate grants through a stable product ID and transaction/entitlement validation. Do not claim payment integration is complete until the platform-specific implementation and sandbox tests pass.

For online play, the server must validate the player's exclusive-vehicle entitlement before allowing the vehicle to be spawned or used. Client-side UI state alone is not proof of ownership.

## 7. Acceptance tests

1. Standard and Premium entries show Naira prices and reject real-money-only entitlement paths unless separately configured.
2. Exclusive entries show a real-money product and never show a Naira purchase button or Naira price.
3. An exclusive purchase is not granted for a cancelled, failed or pending transaction.
4. A confirmed and restored entitlement grants access without duplicate vehicle records.
5. A player without entitlement cannot spawn or use an exclusive vehicle in online play.
6. Exclusive catalogue supports SUVs, sedans and sports cars.
7. Ambient colour, intensity and off state persist per owned vehicle.
8. Ambient lighting does not change vehicle handling, speed, armour or damage values.
9. Bullet-resistant protection reduces configured damage but remains destructible.
10. All vehicle names and brands remain original to Naija City.

## 8. Implementation boundary

This specification locks the design and acceptance criteria. The existing repository contains vehicle ownership and garage purchase foundations, but this document alone does not implement catalogue data, UMG screens, platform billing, entitlement verification, ambient-light components, vehicle meshes, or runtime tests. Implement those against the selected Unreal Engine version and the actual vehicle assets, then record build and test results separately.
