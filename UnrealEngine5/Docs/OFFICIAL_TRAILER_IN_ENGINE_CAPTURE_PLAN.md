# Naija City Official Trailer — In-Engine Capture Plan

Status: production specification. The trailer must use real-time footage captured from the actual Naija City game running in Unreal Engine 5. AI-generated scenes, still-image collages, stock footage and mock gameplay are not acceptable substitutes.

## Creative target
- Deliver a polished, realistic open-world game reveal trailer with the visual quality of a premium game announcement.
- Show the actual game world, actual game characters, actual vehicles and actual gameplay systems.
- Keep Nigerian identity central: Lagos architecture, roads, traffic, signage, vegetation, waterfront and everyday street life.
- Use original Naija City assets and fictional vehicle brands. Do not use GTA/Rockstar footage, assets, logos or protected designs.
- Any shot showing a feature that is not implemented and working in the captured build must be labelled as a concept or omitted from the gameplay trailer.

## Proposed 75–90 second edit

### 0:00–0:08 — Lagos reveal
- Dawn aerial establishing shot over the Lagos waterfront and skyline.
- Camera glides toward an original bridge and road network, then cuts to street-level traffic.
- On-screen title: NAIJA CITY.

### 0:08–0:20 — The city
- Ground-level tracking shots of pedestrians, danfo-style public transport, cars and street vendors.
- Show distinct Lagos streets, local signage and believable traffic behaviour.
- Include a short shot of the Lekki–Ikoyi-inspired bridge and Victoria Island-inspired skyline only after these locations exist in the build.

### 0:20–0:32 — The protagonists
- Introduce Karo, Zee and Bami using their approved final character models.
- Capture actual idle, walk and run animations, facial performance and natural interactions.
- Do not use placeholder mannequins or T-pose characters in the final trailer.

### 0:32–0:47 — Driving and vehicles
- Show original Naija City vehicles driving through the city in real gameplay.
- Include exterior chase-camera shots, cockpit view, steering and instrument display.
- Show door, window and boot interactions only when the feature is implemented and works in the captured build.
- Show the engine remaining on after the player exits only after this behaviour is implemented and verified.

### 0:47–1:02 — Story tension
- Use actual Story Mode locations, character performances and mission gameplay.
- Build tension through editing, camera placement, lighting and sound design.
- Do not stage or depict unfinished mission mechanics as completed gameplay.

### 1:02–1:15 — Action and pursuit
- Capture real vehicle pursuit, police response and driving gameplay from a stable build.
- Use safe, readable camera framing and avoid showing bugs, clipping or broken animations.

### 1:15–1:25 — Final reveal
- Cut to the strongest real in-engine city and character shots.
- End on the original Naija City logo and the line: 'Your city. Your story.'
- Add a small disclosure only if the edit includes clearly identified pre-rendered concept shots.

## Capture standards
- Capture directly from Unreal Engine 5 using Sequencer/Movie Render Queue for cinematic shots and direct gameplay capture for interactive sequences.
- Use a consistent target resolution and frame rate for the final edit; prefer 4K/60 capture where the actual hardware and build can sustain it, otherwise use a stable supported setting.
- Record clean footage without editor panels, debug overlays, placeholder widgets or unrelated desktop UI.
- Use real-time lighting and assets from the project. Do not composite AI-generated characters or environments into gameplay footage.
- Record separate clean audio stems where possible: game ambience, engine audio, effects, music and voice-over.
- Use licensed or original music and sound effects.
- Review every shot for animation quality, collisions, rendering artefacts, frame pacing and continuity before approval.

## Required build and assets before capture
- A real UE5 project that opens and compiles in Unreal Editor.
- A playable Lagos environment slice with final-quality materials, lighting and traffic dressing.
- Imported, licensed character source assets for Karo, Zee and Bami, with verified rigs and animations.
- At least one original drivable vehicle with a finished exterior and interior.
- Working player movement, vehicle entry/exit and stable driving controls.
- A working camera/Sequencer setup and a repeatable capture map or level.
- Story Mode scenes and gameplay systems included in the edit must be implemented and testable.

## Current project boundary
The GitHub repository currently contains source scaffolding and implementation specifications, not a verified runnable Unreal Engine project. No authentic gameplay trailer can be captured until a real UE5 project is generated, opened, compiled and run with the required assets. This document is the approved capture plan; it is not a video or proof of completed gameplay.

## Approval checklist
- [ ] Real UE5 project opens and compiles.
- [ ] Lagos capture level runs reliably.
- [ ] Karo, Zee and Bami final models and animations are approved.
- [ ] Vehicle and driving shots are captured from the running game.
- [ ] Any doors/windows/boot/engine persistence shots are verified in-game.
- [ ] Story/action shots show implemented gameplay only.
- [ ] Music and all third-party assets are licensed.
- [ ] Final edit is reviewed on the target mobile devices.