# Hand Pose Pipeline Audit

Branch: `steam-frame-native-prototype`

This audit records the current source-level hand-pose path. It is not a claim of successful runtime tracking on Steam Frame hardware.

## Current data path

1. `OpenXrTracker::create_actions()` creates one pose action for controller aim and a separate pose action for controller grip.
2. The runtime creates two action spaces for each action, one for each hand.
3. During each OpenXR frame, the runtime checks whether each action is active and calls `xrLocateSpace` against the LOCAL reference space.
4. The results are stored independently as:
   - `TrackingSnapshot::left_hand` / `right_hand` — aim poses.
   - `TrackingSnapshot::left_grip` / `right_grip` — physical grip poses.
5. The extension serializes the legacy sample first, then appends left grip at SQF index `#11` and right grip at `#12`. Existing indices `#0` through `#10` remain unchanged.
6. `fn_trackingDebugLoop.sqf` reads indices `#11` and `#12` and draws temporary markers and orientation axes when the session-only diagnostic option is enabled.

## Steam Frame binding

The runtime checks whether `XR_VALVE_frame_controller_interaction` is advertised. If present, it enables the extension and suggests the profile `/interaction_profiles/valve/frame_controller_valve`, including both aim and grip pose paths.

This is conditional. If the SteamVR/OpenXR runtime does not advertise that extension, the dedicated Valve profile is not suggested. Other controller profiles are suggested as compatibility fallbacks, but their grip-path coverage varies.

## Important limitations found

- The current Draw3D markers are diagnostic probes, not 3D hand models.
- The left-hand finger curl values are currently approximated from button/touch inputs; this is not full skeletal finger tracking.
- A successful native build only verifies compilation and packaged tests. It does not prove that the Steam Frame runtime activates the Valve profile or returns valid grip poses.
- The debug display reports whether each pose is valid, but does not yet identify the active interaction profile or print the raw grip pose values.
- No changes should be made to weapon aiming based only on the diagnostic hand pose until both hands are confirmed stable in-game.

## Next implementation sequence

1. Add explicit runtime diagnostics for the advertised Valve interaction-profile extension and active controller profile, where the OpenXR runtime exposes that information.
2. Verify both grip poses are valid and update smoothly on the actual headset.
3. Add a temporary hand-shaped wireframe visualization driven by the grip pose, keeping it separate from weapon logic.
4. Replace the wireframe with proper hand meshes and controller-driven finger animation.
5. Only then attach the weapon to the right-hand grip and implement two-handed support.

## Acceptance checks

- Left and right grip poses can be valid independently.
- Rotating either wrist visibly rotates the corresponding hand visualization.
- Losing one controller does not freeze or corrupt the other hand.
- Aim pose and grip pose remain distinct.
- Diagnostic mode is off by default and does not affect normal gameplay.
