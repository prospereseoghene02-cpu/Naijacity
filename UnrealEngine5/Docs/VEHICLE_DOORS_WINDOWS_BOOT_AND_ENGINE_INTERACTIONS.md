# Naija City Vehicle Interaction and Engine-State Specification

Status: implementation specification for the first vehicle-interaction slice.

## Player-facing behaviour

Players can open and close each supported door independently; open and close the rear boot / tailgate; open and close a front boot / frunk on vehicles that have one; roll each supported window up and down, including partial positions where supported; and start or stop the engine.

Players can leave the engine running after exiting and return to the vehicle while it is still running. Exiting must not automatically switch the engine off.

The interaction UI must expose only parts supported by the selected vehicle definition and rig. A two-door car must not show rear-door controls; a vehicle without a front boot must not show a frunk control.

## Interaction design

### In-vehicle controls
- Doors: front left, front right, rear left and rear right.
- Rear boot / tailgate.
- Front boot / frunk only when supported.
- Windows: each supported window, with open / close and optional continuous slider.
- Engine: start / stop state.

Use clear open/close labels and touch-friendly controls. Also support keyboard and controller mappings. Keep controls clear of steering, braking and driving inputs.

### Exterior interaction
- When on foot and within range, show a context prompt for the nearest reachable door, boot or frunk.
- Allow the player to open or close the selected part.
- Show an engine-running indicator and an authorised engine-stop option where appropriate.
- Enforce vehicle locks, ownership and permissions.
- Reject interactions when the player is too far away or in a conflicting animation or ragdoll state.

## Vehicle rig requirements

Each vehicle asset needs validated rig bindings for door hinges, rear boot / tailgate, optional front boot, window glass and window travel. Door handles and lock indicators may be added where modelled.

Use per-vehicle configuration. Do not assume every vehicle has four doors, a front boot or the same window arrangement. Missing bindings disable only the unsupported control and produce a development warning; they must not crash the vehicle.

## Engine lifecycle

Represent engine state separately from player occupancy:
- Off: engine stopped.
- Starting: start transition and audio cue in progress.
- Running: engine operating, occupied or unoccupied.
- Stopping: shutdown transition in progress.

Exiting a vehicle must not automatically stop the engine. It remains running until an authorised player turns it off, fuel or a gameplay rule stops it, or a configured failure condition occurs. Re-entering must preserve the running state and restore the appropriate dashboard and audio state.

When left running, consume fuel at the configured idle rate, keep engine audio active with distance attenuation, and keep idle effects active where supported. Only an authorised player or explicit gameplay system may change engine state. Unattended-idle shutdown is optional per game mode and must not happen silently by default.

## Multiplayer authority and security

The server or authoritative vehicle owner validates proximity, permission, lock state, part support and legal transitions, and rate-limits requests. Replicate door, boot, frunk, window and engine states to relevant clients. Clients may predict cosmetic animation, but must reconcile to authoritative state. Never trust client-supplied ownership or purchase flags.

## Persistence

Engine state should normally reset to Off after a session reload unless a mission/save rule explicitly requires otherwise. Door, boot and window states may reset closed on load for safe spawning. Do not save transient animation progress. Store mission-specific engine continuity explicitly rather than relying on incidental actor state.

## Accessibility and mobile performance

- Use large touch targets and clear state feedback.
- Support keyboard and controller equivalents.
- Keep animations short and interruptible.
- Replicate target states and animate locally rather than replicating per-frame hinge transforms.
- Use LODs and avoid expensive physics for every door or window; enable collision only where gameplay requires it.

## Acceptance tests

1. Each supported door opens and closes independently.
2. Rear boot / tailgate opens and closes on supported vehicles.
3. Front boot / frunk controls appear only on supported vehicles.
4. Each supported window raises and lowers, including partial positions if configured.
5. Exiting with the engine Running leaves it running.
6. Re-entering an unattended running vehicle preserves engine state.
7. An authorised player can switch the engine off.
8. Idle fuel use and engine audio behave correctly while unoccupied.
9. Locked or unauthorised vehicles reject exterior interactions.
10. Unsupported parts never expose active controls.
11. Network clients converge on authoritative states without stuck or duplicated animations.
12. Controls remain usable on the target mobile touch interface.

## Implementation boundary

This document defines behaviour and acceptance criteria. It is not a compiled or playable implementation. Vehicle skeletal meshes, rig bindings, animation assets, interaction component, UMG controls, engine audio and fuel integration, replication, and Unreal Editor tests still need to be implemented in the actual UE project.