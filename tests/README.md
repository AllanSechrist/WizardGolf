# Three-character sandbox regression checks

Baseline on refactor at 6450e37 (finish thief), Godot 4.8 stable. Startup succeeded. Before the fixes 19 of the initial 25 assertions failed, including cascading failures. The sandbox had four registered enemies but five instances. Spells and abilities reset late, rejected casts could change state, and a stale notification could advance the party.

Use the Godot 4.8 executable from the project root after importing the project.

    godot --headless --fixed-fps 60 --script res://tests/phase_one.gd
    godot res://scenes/levels/sandbox/sandbox.tscn

Expect CHECKS 31 FAILURES 0. The last three checks intentionally warn about missing CharacterData, an empty party and missing EnemyData. Normal sandbox startup should be quiet. The test drives states, timers and contact events directly. Verify rendering and real input timing manually.

## Playtest

- Tab through Warrior, Wizard and Thief. Confirm blank, Fireball and Caltrops icons respectively.
- Fireball immediately after launch. Verify trail, contact kills, wall stop and next-round availability.
- Drop one caltrop while rolling. Repeated attempts should leave movement intact. Replace an unused trap next round. Confirm single-use kills score once.
- Press 1 shortly before contact at speed. A hit throws backwards and allows another throw immediately. Missing the 0.15 s window gives 0.35 s cooldown.
- Check leap landing, wall clearance, stomps, knockback and selection lock.
- Play three rounds in different orders. Wait for moving or sinking enemies before selection advances. Confirm four enemies and one point per defeat. After the last kill the current shot finishes, selection locks and the camera stays available.

## Phase 2

    godot --headless --fixed-fps 60 --script res://tests/phase_two.gd

Expect CHECKS 48 FAILURES 0. This suite drives state transitions and enemy events directly. It covers immediate cast completion, duplicate defeats, clearing during fireball, leap, charging and pocket resolution, and unloading during settlement.

For manual testing, finish separate runs by Fireball, stomp and pocket. Verify that each awards the fourth point once, preserves the final turn number, clears selection and prints one level-cleared message. Camera controls should remain available. Restart the sandbox for a fresh run.
