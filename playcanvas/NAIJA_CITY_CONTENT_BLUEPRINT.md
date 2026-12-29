# Naija City — Content & Gameplay Blueprint

Status: design baseline for the PlayCanvas story-mode build.
Engine: PlayCanvas JavaScript. This document does not change the active engine or replace the existing Unity reference files.

## Source-use rule

The supplied GTA archive manifests and file inventories are reference material for understanding the breadth and organization of an open-world game: vehicle classes, character roles, interiors, clothing, weapons, audio, missions, activities, and world systems. Naija City must use original Nigerian designs, original code, original maps, original characters, and properly licensed or original audio. Do not copy Rockstar models, textures, animations, sounds, scripts, maps, names, or proprietary data into the game.

## Product priority

1. Make a compelling, playable Lagos story-mode slice first.
2. Make the world and driving feel convincing on a real iPad and supported phones.
3. Add the rest of Nigeria in content phases after the Lagos slice is stable.
4. Build online multiplayer only after the single-player foundation is reliable.

## Content systems inferred from the reference inventory

### 1. Vehicle catalogue and ownership

Build an original catalogue with data-driven profiles and separate visual assets:
- Everyday Nigerian transport: danfo minibuses, keke, taxis, delivery vans, buses and motorcycles.
- Private vehicles: compact cars, sedans, SUVs, pickups, estates and executive cars.
- Performance vehicles: sports coupes, supercars and tuned street cars.
- Commercial and utility vehicles: trucks, trailers, tow/recovery vehicles, construction vehicles and emergency fleets.
- Water and air transport: ferries, speedboats, workboats, helicopters and aircraft as later milestones.

Each Naija City vehicle definition should include a unique original ID, class, manufacturer brand created for the game, dimensions, mass target, drivetrain, power/torque targets, braking, steering, suspension, tyre grip, audio profile, seats, doors, damage zones, purchase price, availability and mission restrictions. Reuse the existing VehicleProfiles.js engineering format; do not import GTA vehicle handling files or model identifiers.

### 2. Character and population system

Create reusable original character archetypes and story characters:
- Karo, Zee and Bami as the three playable story protagonists.
- Civilian residents, traders, commuters, drivers, business owners and workers.
- Security staff, police, traffic officers, medical staff and emergency responders.
- Mission contacts, informants, rival operators and faction members.

Separate character identity, appearance, wardrobe, voice, behaviour, schedule and mission role. Story characters need authored dialogue and relationship state. Ambient NPCs need lightweight schedules and local reactions.

### 3. Interiors and properties

Create enterable, purpose-built Nigerian locations:
- Marina offices, banks, hotels and corporate lobbies.
- Lekki and Ikoyi apartments, penthouses and waterfront mansions.
- Shops, workshops, dealerships, restaurants, clubs and markets.
- Police stations, hospitals, garages, warehouses and mission locations.

Interiors should be modular, streamed when needed, and connected to the street by reliable doors and interaction points. Property ownership and business management belong in later progression passes.

### 4. Missions, heists and activities

Use the breadth of the reference activity categories without reproducing their missions:
- Main story missions built around Karo, Zee, Bami and Chief Nwosu.
- Driving, delivery, escort, investigation, infiltration and escape missions.
- Original multi-stage heist scenarios with planning, crew roles, preparation and consequences.
- Street races, time trials, vehicle challenges and legal business activities.
- Side stories and emergent events that make Lagos feel lived in.

Every mission needs a clear objective state machine, checkpoints, fail/retry rules, character reactions, rewards, save-state support and mobile-friendly controls. Keep crime fictional and non-instructional.

### 5. Equipment and combat

Design a compact original equipment catalogue with clear categories, animation requirements, sound requirements, balancing and story restrictions. Story mode may grant mission equipment as authored by the narrative. Any later non-story mode must preserve the user's purchase-before-ownership rule. Do not copy weapon models, names, audio or balancing data from GTA.

### 6. Wardrobe and character customization

Create original clothing sets reflecting contemporary Nigerian life: everyday streetwear, workwear, formal/business clothing, traditional-inspired formal outfits, event clothing, protective/security uniforms and mission disguises. Clothing should be modular and support body/rig constraints. Avoid copying GTA clothing meshes or texture atlases.

### 7. Audio and radio

Build an audio event catalogue for Lagos traffic, engines, tyres, horns, rain, water, footsteps, interiors, crowds, police dispatch and mission cues. Radio stations should represent Nigerian genres (Afrobeats, Afropop, Highlife, Fuji, Gospel, Hip-hop, street-pop and Amapiano-influenced sounds). Use commissioned original music or properly licensed tracks only.

### 8. World simulation

Prioritize the Lagos Island / Marina playable district, then connect original versions of Victoria Island, Ikoyi, Lekki and mainland routes. Build:
- Lane-based traffic with vehicle classes and safe following distances.
- Pedestrian zones and lightweight NPC schedules.
- Weather, time-of-day and wet-road presentation.
- Police response and wanted-state logic for story events.
- Businesses, services, garages and discoverable locations.
- Water edges, bridges, ramps and route navigation.

The long-term national map can expand to all 36 states and the FCT in distinct, staged regions; do not attempt the entire country before the Lagos story slice is fun and stable.

## Story-mode vertical slice

The first complete slice should include:
1. Karo as the player character, with Zee and Bami introduced as controllable story companions in a later pass.
2. A polished Marina hub, one connected street route and one enterable mission interior.
3. A small but varied original fleet: Gidi Cruiser, Lagos Danfo, Island Executive, Mainland Sport and Island Hauler, then expand to motorcycle, pickup, delivery van and boat.
4. One complete mission chain with dialogue, driving, an investigation or meeting, a conflict, a getaway and a consequential choice.
5. Save/load for mission progress, money, owned vehicles and story flags.
6. Touch-first controls, pause/settings, objective display, minimap/navigation and accessible interaction prompts.
7. Device profiling on the actual iPad and compatibility testing on lower-end targets before adding content density.

## Implementation order

### Phase A — Foundation
- Keep PlayCanvas as the active browser-game engine.
- Establish a data registry for vehicles, characters, locations, missions, equipment and audio events.
- Add robust save-state and mission-state systems.
- Preserve the existing vehicle dynamics and suspension work; do not call the current kinematic chassis a finished physics simulation.

### Phase B — Playable story slice
- Improve the Marina district art and navigation.
- Add one complete mission and one enterable interior.
- Add authored dialogue, character switching groundwork and mission consequences.
- Add basic pedestrian and traffic interactions.

### Phase C — World and progression
- Add garages, vehicle ownership, customization, businesses, property and side activities.
- Expand the Lagos districts and transport options.
- Add more story chapters and character arcs.

### Phase D — Content expansion
- Add state-by-state Nigerian regions with distinctive architecture, roads, vegetation, weather and culture.
- Expand vehicles, interiors, wardrobe, ambient characters and licensed/original audio.

### Phase E — Online (later)
- Only after story mode is stable: authoritative server ownership of money, inventory, vehicle ownership, business state, NPC state and mission rewards; anti-cheat validation; persistence; matchmaking and moderation. Do not build online economy logic into the first story-mode milestone.

## Definition of done for each content pack

A pack is not complete because its manifest was read. It is complete only when original Naija City assets or systems are implemented, validated in the running game, checked on target devices, and documented. Reference archives are not game-ready assets and are not to be redistributed or embedded in Naija City.