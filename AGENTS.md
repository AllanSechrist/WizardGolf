# Wizard Pool - Codex project instructions

Wizard Pool (Godot project name: Explosion-type; Git repository: WizardGolf) is a 2D, turn-based, physics-driven Godot 4.8 game. Allan is the game director. Existing code and authored resources are the source of truth. Do not assume unimplemented designs.

## Architecture and design guardrails
- The sandbox entry point is res://scenes/levels/sandbox/sandbox.tscn. No main scene is currently configured; use the sandbox for manual testing.
- GameManager coordinates score, turn, outcome and presentation; PartyManager owns character selection/acted actors and the turn lifecycle; EnemyManager owns enemy registration, defeats and settlement. Preserve one score/defeat, input locks and natural shot cleanup before advancing.
- PlayerCharacter uses the finite state machine and resource-driven movement, spells and abilities. Treat authored CharacterData as a template; runtime mutable spell/ability/move resources are per actor. Preserve the resource/presentation boundaries and existing state signals. Keep GDScript style and UID sidecars.
- Current sandbox roster: Warrior (leap), Wizard (Fireball), Thief (Caltrops and timed Throw). Preserve game feel, existing inputs, physics constants, cooldowns and balance unless Allan approves a design change. Do not restore retired spin or curve mechanics without approval.
- HUD/player presentation and trajectory preview should reflect gameplay state, not own it. Only cache static geometry when the level guarantees fixed obstacles.

## Working with agents
- Use wizard_artist for approved art assets, sprite sheets, VFX and animation; use wizard_audio for approved sound effects, ambience, music direction and audio integration. Coordinate presentation/event changes with existing specialists; keep all gameplay behavior untouched unless separately approved.
- Before asset creation, confirm the scoped brief, existing visual/audio references, tools, and provenance. Use actual previews and in-game checks when possible; avoid unsolicited replacement. Use ImageGen when applicable and the Sound plugin for original music and nonmusical audio generation by default. If Sound is unavailable, omit generated audio and request the plugin when needed; never substitute music generators or directly compose music via code, MIDI, or notation.
- The main Codex chat coordinates; use wizard_architect for read-only architecture/planning, wizard_designer for read-only design analysis, wizard_gameplay for scoped implementation, wizard_ui for scoped presentation, and wizard_qa for independent read-only review.
- For simple work use the main agent. Start with at most two active specialists when helpful; use parallel work only when independent. Assign an objective, allowed scope, acceptance criteria and expected result. Coordinate shared-file changes sequentially.
- Inspect relevant current files before acting. Prefer a small reversible plan; obtain approval before changing design/balance, core architecture, engine/project dependencies, or unrelated systems. Protect existing user changes.
- Do not commit, push, merge, publish, add global settings or install plugins without explicit permission.

## Verification
- Read tests/README.md for authoritative current test commands and expected results. Use the verified Godot 4.8 console executable if available (on Allan's Windows machine it is in OneDrive/Desktop/Godot Versions/Godot_v4.8-stable_win64.exe/).
- Regression runs from project root: godot --headless --fixed-fps 60 --script res://tests/phase_one.gd; repeat for phase_two through phase_six as relevant. Phase five checks dependencies and may have a growing assertion count. Benchmarks are not guaranteed performance or FPS targets.
- Use a manual sandbox playtest for rendering, timing and game feel. Clearly state which checks ran or were skipped. Report changed files, observed evidence, risks, and human playtest criteria.

## First suggested task
Ask Codex to use wizard_architect and wizard_qa as separate read-only agents to map the current execution path and identify up to three evidence-backed risks. Wait for both reports and propose one small reversible development task; do not edit before scope is approved.
