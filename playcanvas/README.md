# Naija City — PlayCanvas Test

This folder is the first browser-based PlayCanvas test for Naija City. It is separate from the existing Unity project files so the Unity C# work remains preserved.

## What this test is for

- Check that the PlayCanvas Engine loads in Safari and other modern mobile browsers.
- Show a readable startup error with browser, screen and WebGL details if loading fails; show a warning if Safari loses the graphics context.
- Test third-person follow camera and basic on-foot movement with a procedural arm-and-leg walking cycle (the static remote T-pose character has been removed).
- Test entering and exiting the original Gidi Cruiser blockout, now with door seams, handles, wheel-arch trim, roof details and lower skid plates.
- Test progressive acceleration, service braking before reverse, reverse speed limiting, speed-sensitive steering and touch controls.
- Test the initial Lagos Island / Marina street layout and HUD.
- View a new Marina office entrance inspired by the supplied screenshot: bronze-framed glass lobby doors, a pale-stone forecourt with dark brick tile bands, security bollards, clipped tropical planters and Karo in a tailored charcoal suit. The opening camera now frames Karo against this entrance.
- View first-pass Lekki–Ikoyi Link Bridge and Third Mainland Bridge/interchange landmark geometry.
- Drive up the Marina-to-Lekki–Ikoyi access ramp; vehicle height follows sampled bridge and ramp surfaces.
- Reach the Third Mainland interchange ramps through their ground-level approach roads.
- See up to sixteen lightweight moving cars and yellow danfo buses travelling in both directions on the Marina boulevard, Lekki–Ikoyi Link Bridge and Third Mainland mainline. Traffic vehicles now have distinct glazing, pillars, grille bars, headlamps, tail lamps, bumpers and alloy hubs.
- Traffic vehicles now ease off when they approach another vehicle in the same lane, using a simple distance-based following gap.

## Run it

Serve this folder from a web server (do not open index.html as a local file). The page imports the pinned PlayCanvas Engine 2.24.2 module from jsDelivr.

When GitHub Pages is enabled for this repository, the test page is intended to be available at:

https://prospereseoghene02-cpu.github.io/Naijacity/

The deployment workflow publishes only this playcanvas/ folder.

## Controls

Desktop: W A S D or arrow keys to move / drive; E or the on-screen button to enter or exit the Gidi Cruiser. While driving, W accelerates, S brakes/reverses, and A / D steer.

Touch: drag the left virtual joystick to walk. Use the on-screen DRIVE, BRAKE, LEFT and RIGHT controls while in the SUV. Tap ENTER GIDI CRUISER / EXIT VEHICLE.

## Scope and known limitations

This is a GAMEPLAY GREYBOX, not the finished Naija City art build. The bridge layouts and access roads are first-pass gameplay-scale approximations, not survey-accurate reconstructions. Elevated road height-following is a simple position sampler, not a complete suspension or tyre-contact simulation. Moving traffic is lane-following visual traffic with basic same-lane following gaps; it does not yet include collision detection/response, traffic lights, overtaking, or full traffic rules and signal control at every interchange. The Third Mainland mainline and both interchange ramp directions now have separate lane paths. The buildings, avatar and vehicles are procedural geometry. The new lobby/forecourt and tailored Karo outfit are a visual-quality pass using primitive meshes; they are not scanned or final production assets. This first pass does not yet include final character/vehicle assets, proper wheel suspension physics, traffic AI, collision response, mission scripting, interiors, audio, save data, multiplayer or production optimization.

An original Gidi Cruiser handling profile now separates throttle, service braking, reverse, rolling resistance and speed-sensitive steering from the scene loop. The SUV and danfo blockouts also have additional original exterior details, and moving traffic vehicles have more complete front/rear lighting, glazing, trim and wheel hubs. This remains kinematic arcade handling, not tyre-contact or suspension physics. Next passes should replace the blockout vehicle meshes with original detailed Nigerian vehicle art, add wheel/suspension and collision physics, and profile performance on iPad and lower-end phones.

The Unity files in Assets/ are intentionally retained and are not loaded by this PlayCanvas test.

## Visual milestone — Karo character and camera refinement

- Refined Karo's lightweight procedural suit rig with shirt collar, tie knot/blade, jacket buttons, neck, ears, simple facial features, shirt cuffs, hands and polished shoes. This remains a placeholder rig, not a production skinned human model.
- Reframed the third-person camera with a closer over-shoulder composition and damped follow motion to keep Karo legible while showing more of the Marina environment.
- Narrowed the camera field of view slightly for a less distant, less distorted character presentation.
- Browser entry cache version: `main.js?v=17`.

This milestone is source-committed but not yet verified in Safari or on a physical iPad. The procedural character is still a visual prototype; the next asset milestone is a proper skinned and textured character model with authored walk/run/idle animations.


## Marina playable-boundary and camera pass (v18)

- Karo's on-foot framing is closer and slightly higher in screen composition, and the lightweight character rig is scaled modestly for readability.
- On-foot movement is constrained to the Marina boulevard/pavements, the glass-lobby forecourt, and bridge/ramp deck surfaces. Grass and unbuilt terrain are blocked.
- Movement resolves each axis independently at the walkable boundary so Karo can slide along an edge rather than stopping completely.
- The page imports `main.js?v=18` to avoid reusing the previous cached module.
- This is still a procedural character blockout and greybox environment. Bridge seam geometry and real-device appearance still require a fresh Safari recording to assess.


## Mobile optimization reference pass (v19)

The Dropbox phone-profile reports were reviewed for optimization principles, not for copying proprietary game assets. Naija City now has a small device-quality profile:

- `high`, `balanced`, and `compatibility` tiers select pixel ratio, traffic count, fog distance and camera far clip together.
- Automatic selection uses available device memory and CPU-core hints when the browser exposes them; unknown values default to balanced.
- Manual testing overrides are available with `?quality=high`, `?quality=balanced`, or `?quality=compatibility`.
- The compatibility tier is intended to reduce GPU fill cost and traffic update work on older devices; it is not a guarantee of a particular frame rate.
- The phone-build report demonstrates the value of classifying texture payloads and reducing oversized audio streams. Naija City will use original assets and licensed audio, with platform-specific texture/audio variants rather than Rockstar files.

The current prototype still needs real-device profiling before any tier can be called validated.


## Original vehicle engineering catalogue (v20)

- Added `src/vehicles/VehicleProfiles.js` with original first-pass profiles for the Gidi Cruiser, Lagos Danfo, Island Executive, Mainland Sport and Island Hauler.
- Each profile records vehicle class, drivetrain, dimensions, wheelbase, mass, engine power/torque targets, speed and handling targets, plus suspension and tyre-grip targets.
- The Gidi Cruiser's live arcade handling now reads from this catalogue. The other profiles are authored starting data and are not yet connected to drivable vehicle entities.
- Suspension and tyre fields are data only at this milestone; the current driving model remains kinematic and does not yet simulate wheel contact, suspension travel or physical tyre forces.
- These values are original gameplay tuning estimates, not verified real-world specifications and not copied vehicle metadata.
- Browser entry cache version: `main.js?v=20`.

This source change is committed, but it has not yet been browser-tested or validated on a physical iPad/iPhone.


## Wheel steering and suspension travel pass (v21)

- Added `src/vehicles/VehicleSuspension.js`, a lightweight per-wheel road-height travel solver.
- The Gidi Cruiser now samples the bridge/ramp surface at each wheel corner and smoothly adjusts each wheel's local vertical position within its configured suspension travel.
- Front wheels now visibly steer independently of the chassis heading; all four wheels rotate according to road speed and tyre radius.
- This is a visual wheel-travel approximation. It is not yet a full spring-force, damper-force, tyre-contact, collision or rigidbody simulation.
- Browser entry cache version: `main.js?v=21`.

The source is committed but still requires browser testing and a fresh physical-device recording before it can be considered validated.

## Spring/damper wheel response pass (v22)

- Replaced the simple eased wheel-height offset with a per-wheel spring/damper integration.
- Each wheel now uses the vehicle profile's front or rear spring rate, damping value, sprung-mass estimate and suspension-travel limit.
- The solver uses small substeps to reduce instability during mobile frame-time spikes.
- The chassis remains kinematic and follows the sampled road/bridge height. This is not yet a full rigidbody chassis, tyre-contact, anti-roll, collision or four-wheel force simulation.
- Browser entry cache version: `main.js?v=22`.

This source change is committed but not yet browser-tested or validated on a physical iPad/iPhone. The next step is a real-device recording over the Marina road and bridge to check wheel movement, body stability and frame rate.



## Story-mode milestone — Marina First Run (v23)

- Added an original data-driven StoryMission state machine in `src/story/StoryMission.js`.
- The first playable mission now progresses through approaching the Gidi Cruiser, entering it, driving from Marina onto the Lekki–Ikoyi Link Bridge, and reaching the far-shore checkpoint.
- Completing the route awards an original Naija City mission reward of ₦25,000 and updates the wallet HUD from ₦150,000 to ₦175,000.
- Connected mission progression to on-foot proximity and vehicle position in `src/main.js`; refreshed the page cache version to `main.js?v=23`.
- This is the first mission gameplay loop, not the complete Karo/Zee/Bami story chapter. Dialogue, branching consequences, save/load, character switching, combat, and mission interiors remain future work.
- Code is committed but has not yet been browser-tested or tested on a physical iPad. The far-shore trigger uses the current gameplay-scale bridge coordinates.


## Story dialogue milestone (v24)

- Added an original four-line opening exchange between Karo, Zee and Bami when Karo enters the Gidi Cruiser.
- Added a mobile-friendly dialogue panel with speaker name and a Continue / Start Drive action.
- Vehicle movement is held while the opening conversation is on screen; the Marina driving objective begins after the final line.
- This is opening mission setup, not a complete story chapter. Voice acting, cinematic camera cuts, branching dialogue, mission persistence and real-device validation remain future work.
- Browser entry cache version: `main.js?v=24`.


## Story companion character pass (v25)

- Added visible procedural Zee and Bami companion blockouts to the Marina office forecourt beside Karo's starting location.
- The companions have distinct original clothing colours and separate scene entities, making the opening group visible in the world rather than only in dialogue text.
- They are still low-detail placeholder geometry: no facial animation, locomotion, pathfinding, voice audio, interaction prompts or companion-follow behaviour yet.
- Browser entry cache version: `main.js?v=25`.
- Not yet verified in a browser or on a physical device.


## Companion interaction pass (v26)
- Added a contextual on-foot TALK button that appears when Karo is close to Zee or Bami.
- Zee and Bami each have a short, separate conversation sequence using the existing dialogue panel.
- Finishing a companion conversation returns to free movement without advancing or replacing the main Marina mission stage.
- The talk control is hidden while driving or while another dialogue is active; the existing vehicle enter/exit control remains separate.
- This pass uses the existing procedural companion blockouts. It does not yet add companion movement, follow behaviour, voice acting, facial animation, or final character models.


## Companion follow pass (v27)
- Zee and Bami now have articulated arm and leg pivots for a basic procedural walking cycle.
- After the opening group conversation completes, both companions enter follow mode when Karo is on foot.
- They maintain separate trailing positions, turn toward their movement direction, and stop when close to their follow slots.
- Follow movement is constrained by the existing walkable-area checks. They do not yet follow into vehicles, use navmesh/pathfinding, avoid dynamic obstacles, or react to branching mission events.
- The browser source has been committed; runtime behaviour still needs Safari and physical-device testing.
