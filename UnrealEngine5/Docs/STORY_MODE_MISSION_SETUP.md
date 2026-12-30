# Story Mode Mission Setup

This guide describes how to connect the C++ mission framework in the Unreal Editor. The source files are a code scaffold and have not yet been compiled in an Unreal Engine installation.

## 1. Create a mission definition

1. Compile the project after generating it from a real Unreal Engine C++ project.
2. In the Content Browser, create a Data Asset using `NaijaCityMissionDefinition`.
3. Give it a unique `MissionId`, a player-facing `MissionTitle`, and a short `MissionBrief`.
4. Add objectives. Every objective needs a unique `ObjectiveId`, a description, and a required count of at least 1.
5. Save the Data Asset.

Example first playable mission data (design example, not an existing asset):

- Mission ID: `STORY_LAGOS_FIRST_MEETING`
- Title: `A New Beginning`
- Objective `REACH_MEETING_POINT`: Reach the meeting point (required count 1).
- Objective `TALK_TO_CONTACT`: Speak to the contact (required count 1).

## 2. Add a mission trigger to the level

1. Create a Blueprint child of `NaijaCityMissionTrigger`.
2. Place an instance in the level at the mission start location.
3. Assign the mission Data Asset to `Mission To Start`.
4. Adjust the box extent and placement so the player can enter it naturally.
5. Keep `Trigger Once` enabled for a normal one-time mission start.
6. Ensure the player character's collision capsule generates overlap events and the trigger's collision response overlaps the Pawn channel.

The trigger currently starts missions only for actors derived from `ANaijaCityPlayerCharacter`. Make sure Karo, Zee and Bami's configured character Blueprints derive from that class.

## 3. Report objective progress

The player character exposes `GetMissionComponent`. From a gameplay Blueprint, get the controlled Naija City player character, call `GetMissionComponent`, then call `AddObjectiveProgress` with the exact objective ID and the amount earned.

For example, when the player reaches the meeting point, add progress to `REACH_MEETING_POINT`. When the contact interaction finishes, add progress to `TALK_TO_CONTACT`.

Do not increment progress every frame. Call it once when the relevant gameplay event has actually completed.

## 4. Connect the HUD

Bind to the mission component's `OnObjectiveUpdated` and `OnMissionCompleted` events. Use the objective index to look up the matching description in the active mission definition. Display the mission title, brief, objective text and progress in the HUD.

## Current limitations

- The mission framework is local-only; online authority and replication are not implemented.
- There is no mission save/resume system yet.
- There is no automatic objective detection; gameplay events or Blueprint interactions must call `AddObjectiveProgress`.
- There is no mission failure, branching, rewards, or checkpoint logic yet.
- The project has not been compiled or tested in Unreal Editor. No claim of playable functionality is made until that happens.
