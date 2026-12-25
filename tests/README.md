# Three-character sandbox regression checks

Baseline on refactor at 6450e37 (finish thief), Godot 4.8 stable. Startup succeeded. Before the fixes 19 of the initial 25 assertions failed, including cascading failures. The sandbox had four registered enemies but five instances. Spells and abilities reset late, rejected casts could change state, and a stale notification could advance the party.

Use the Godot 4.8 executable from the project root after importing the project.

    godot --headless --fixed-fps 60 --script res://tests/phase_one.gd
    godot res://scenes/levels/sandbox/sandbox.tscn

Expect CHECKS 31 FAILURES 0. The last three checks intentionally warn about missing CharacterData, an empty party and missing EnemyData. Normal sandbox startup should be quiet. The test drives states, timers and contact events directly. Verify rendering and real input timing manually.

## Playtest

- Tab through Warrior, Wizard and Thief. Confirm Leap, Fireball and Bomb icons respectively, with Throw at bottom right for the Thief.
- Fireball immediately after launch. Verify trail, contact kills, wall stop and next-round availability.
- Drop one bomb while rolling. Repeated attempts should leave movement intact. Replace an unused trap next round. Confirm single-use kills score once.
- Press 1 shortly before contact at speed. A hit throws backwards and allows another throw immediately. Missing the 0.15 s window gives 0.35 s cooldown.
- Check leap landing, wall clearance, stomps, knockback and selection lock.
- Play three rounds in different orders. Wait for moving or sinking enemies before selection advances. Confirm four enemies and one point per defeat. After the last kill the current shot finishes, selection locks and the camera stays available.

## Phase 2

    godot --headless --fixed-fps 60 --script res://tests/phase_two.gd

Expect CHECKS 75 FAILURES 0. Zero and negative settlement speeds fall back to the EnemyData default at runtime. Positive speeds and authored data stay unchanged. Stationary enemies allow turn progression while moving or sinking enemies still block it. Late contacts with dead or sinking enemies must leave player velocity and the Throw window unchanged. Live enemies must still receive momentum and throws. This suite drives state transitions and enemy events directly. It covers immediate cast completion, duplicate defeats, clearing during fireball, leap, charging and pocket resolution, and unloading during settlement.

For manual testing, finish separate runs by Fireball, stomp and pocket. Verify that each awards the fourth point once, preserves the final turn number, clears selection and prints one level-cleared message. Camera controls should remain available. Restart the sandbox for a fresh run.

## Phase 3

    godot --headless --fixed-fps 60 --script res://tests/phase_three.gd

Expect CHECKS 18 FAILURES 0. The tests use temporary character definitions in memory. The sandbox roster stays unchanged. Check real launches, resuming after Bomb, Fireball contact and wall stop, and leap timing in the sandbox.

### Adding actions

- Set CharacterData.move_style to a MoveStyle resource. Leaving it empty uses rolling. Override create_state(resuming) to return a fresh PlayerActionState. A resumed movement should keep current velocity and avoid replaying launch effects.
- Spell.create_cast_state defaults to instant casting. Override it for specialized movement or interactive input. The player validates and casts once before state entry.
- A movement that supports casting overrides allows_cast and emits cast_requested. Finish the action with movement_finished, or emit resume_requested from a spell to return to movement. Override on_enemy_contact only when the action handles the hit.
- Treat authored data as templates. Change numeric stats on the actor and settings on its runtime spell, ability or movement resource. Nested assets such as textures and PackedScenes remain shared.

## Phase 4

    godot --headless --fixed-fps 60 --script res://tests/phase_four.gd

Expect CHECKS 19 FAILURES 0. Run at 60 fixed FPS for tween and meter checks. Headless tests inspect node state and preview coordinates. Verify actual rendering and responsiveness in the sandbox.

- Warrior aiming shows the full-charge landing point. During charging the direction locks and the point tracks power. Check landing near walls. The inner disc marks the stomp radius and the outer ring shows the knockback query radius.
- Wizard and Thief retain full-power dotted aim previews. Dots disappear when charging. Check one launch burst per roll, no second burst after Bomb and a moving Fireball trail.
- Switch rapidly and verify one reticle, the correct spell, fading on use and reset next round. Check for lingering wand, meter or marker after a clear.

## Phase 5

After importing with Godot 4.8, run the dependency checks from the project root.

    godot --headless --script res://tests/phase_five.gd

Expect zero failures. The check count grows as resources are added. This loads gameplay scripts and definitions, instantiates scenes outside the tree, checks saved dependencies and UIDs, and checks that active input actions have bindings. Run phases 1â€“4 as well for gameplay coverage.

### Project layout

- Manager scripts live in custom_components/managers. The reusable EnemyManager scene stays in scenes/managers.
- Character definitions reference spells under custom_resources/spells and abilities under custom_resources/abilities. Bomb uses the caltrops folder. Throw is bound to the ability action.
- Keep script UID sidecars with their scripts. Verify moved dependencies after a clean import and check the sandbox for missing resources.

## Phase 6

Run with Godot 4.8 from the project root after import.

    godot --headless --fixed-fps 60 --script res://tests/phase_six.gd
    godot --headless --fixed-fps 60 --script res://tests/benchmark.gd
    godot --windowed --disable-vsync --fixed-fps 60 --script res://tests/benchmark.gd

Expect 13 checks and zero failures from phase_six. The benchmark prints timings without machine-specific pass thresholds. Keep the mouse still. Fixed FPS advances the simulation by 1/60 s per step without waiting for real time. Frame intervals are wall-clock samples between process frames, including scheduling and rendering overhead. These are not GPU timings or a prediction of gameplay FPS.

Only put a level root in the static_preview_geometry group when world-layer obstacles stay fixed. Remove the group for moving walls or destructible terrain. Charging and non-world masks always recalculate. For manual playtesting, hold aim, pan and recenter, then change direction slightly. Check dots against walls and make sure the leap marker follows the charge and disappears on release.

### Reference measurements

Windows, Godot 4.8 stable, D3D12 Forward+, RTX 3060 Laptop GPU. Baseline commit 01e559e. In a single rendered run with three alternating pairs, each sample used 30 warm-up and 180 measured frames. Fixed rolling aim medians in microseconds were 735, 730, 732 uncached and 363, 367, 371 cached. Corresponding p95 values were 3076, 2350, 2314 and 2362, 2117, 1573. Moving aim still runs the full simulation.

In that run, median frame intervals were 700 us for a stationary Fireball emitter and 833 us with repeated bursts. The trail was freed. Moving 4, 32 and 128 enemies took 333, 402 and 913 us per frame respectively. The benchmark uses separated, off-camera actors to isolate physics rather than crowded collisions. All-settled scans took 0.90, 6.00 and 23.88 us. No particle or enemy tuning was changed.

After teardown at iterations 5 and 30, both samples had 2 nodes, 0 orphans and 1605 objects. Static memory rose 288 bytes. This short test cannot rule out long-session leaks. Load, instantiate and free took a median 45.1 ms versus 2.68 ms when retaining the PackedScene. Consider retention if a future restart flow needs it. The benchmark alone retains a scene for comparison.

## Pixel feedback

    godot --headless --fixed-fps 60 --script res://tests/pixel_feedback.gd

Expect 12 checks and zero failures. Run the sandbox with headphones to check the grab slap and looping Fireball against the 75 ms hit stop. A missed throw is silent. Watch the cracks fade over three seconds. Append `-- --fsm-debug` to the game command to show the per-actor state labels.
