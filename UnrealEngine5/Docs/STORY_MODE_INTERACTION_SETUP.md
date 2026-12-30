# Story Mode Mission Interaction Setup

This guide explains the reusable interaction component and player interaction input. These C++ files are source additions only; compile and test them in a generated Unreal Engine project before treating them as working gameplay.

## 1. Configure the player input

The character binds the action name `Interact`. In the project's input settings, add an Action Mapping named exactly `Interact` and assign a keyboard key (for example, E) for desktop testing. A future mobile HUD button can invoke the same interaction function through a Blueprint-exposed input event; mobile touch UI is not implemented here.

The character traces forward from the controller's view point using the Visibility channel, up to `InteractionTraceDistance` (default 350 Unreal units).

## 2. Add an interaction to a level actor

1. Select the actor the player should interact with, such as a contact NPC or mission object.
2. Add a `NaijaCityMissionInteractionComponent` to the actor in a Blueprint child or Blueprint instance.
3. Set `InteractionPrompt` to a short player-facing prompt.
4. Set `ObjectiveId` to exactly match an objective ID in the active mission Data Asset.
5. Set `ProgressAmount` (normally 1).
6. Leave `One Time Interaction` enabled for a one-use interaction.

The actor must have collision that blocks the Visibility trace channel. The interaction component itself does not create a mesh or collision shape; it attaches gameplay behavior to the actor.

## 3. What happens when the player interacts

When the player presses the configured Interact action, the character performs a forward Visibility trace. If the first hit actor has a mission interaction component, that component checks that a mission is active and adds the configured progress to the matching objective.

This works for any of the playable character Blueprints that inherit from `ANaijaCityPlayerCharacter`, because each spawned character owns its own mission component. The current implementation stores mission progress on the currently possessed character, so switching protagonists does not yet share one common Story Mode mission state.

## 4. Current limitations and next engineering steps

- `InteractionPrompt` is data only; no on-screen prompt widget is implemented.
- The input mapping must be configured in the project settings.
- The trace uses the Visibility channel and requires the target actor's collision to block it.
- No interaction animation, dialogue system, NPC behavior, or mobile touch button exists yet.
- Mission state currently belongs to each character, not a shared Story Mode manager. This should be centralized before missions depend on progress shared across Karo, Zee and Bami.
- The component currently marks a one-time interaction as used after calling the mission progress function. Ensure its ObjectiveId matches the active mission's objective.
- No compilation or in-editor test has been performed yet.
