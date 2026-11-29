# A3VR Steam Frame — hand-only MVP

## Goal

The first playable milestone is a pair of independently tracked virtual hands in Arma 3. Do not build or animate a full body in this milestone.

## Required behavior

- Show a left and a right 3D hand in first-person view, including when no weapon is equipped.
- Drive each hand from its own OpenXR controller pose. Keep grip and aim poses separate and expose both for diagnostics.
- Validate position and orientation independently for left and right controllers. A valid position with invalid orientation (or the reverse) must be reported, not silently treated as a valid full pose.
- Use the Valve Steam Frame interaction profile when the active runtime exposes `XR_VALVE_frame_controller_interaction` and `/interaction_profiles/valve/frame_controller_valve`.
- Report the active interaction profile and whether the runtime is exposing native Frame controls or a fallback/emulated profile.
- Read trigger, squeeze/grip, thumbsticks, buttons, and available capacitive/finger state. Keep unsupported inputs explicitly unavailable.
- Provide a diagnostic mode that displays both hand models plus controller position/orientation axes and a compact status readout for each hand.
- Allow recentering and configurable per-hand pose offsets. Do not apply a weapon calibration offset to the raw hand pose.

## Implementation order

1. **Runtime and stereo gate:** establish a stable OpenXR session and two-eye presentation. A grey headset display is a blocker; do not proceed as if the VR view works.
2. **Pose telemetry:** publish raw left/right grip and aim poses, validity flags, active profile, and input values through a stable bridge.
3. **Diagnostic visualization:** render simple left/right hand proxies and axes from the raw poses. Keep the proxies independent of weapon state.
4. **Pose calibration:** add recentering and independent left/right offsets; verify wrist rotation as well as translation.
5. **Arma hand presentation:** render the two hand proxies in the first-person view with correct stereo depth and no dependence on the equipped weapon.
6. **Weapon attachment:** only after both hands pass the diagnostic test, attach the weapon to the right hand; then add the left support hand and two-hand constraints.
7. **Body and IK:** defer body animation, arm IK, and full-body tracking until the hand-only milestone is stable.

## Acceptance tests

- Both hands are visible at the same time and remain independently controlled.
- Moving only the left controller moves only the left hand; moving only the right controller moves only the right hand.
- Wrist rotation rotates the corresponding hand correctly on all three axes.
- Grip and aim poses can be compared live; the selected pose source is visible in diagnostics.
- Tracking loss on one controller does not freeze or corrupt the other hand.
- The display is genuinely stereoscopic; a successful compile alone does not count.
- Test report records runtime, active interaction profile, headset firmware/runtime versions, pose validity, input availability, and any offsets.

## Explicit non-goals for this milestone

No full body, arm IK, weapon handling, magazine manipulation, reloads, medical interactions, inventory grabbing, or multiplayer synchronization. These are later milestones.

## Current implementation status

This document defines the target and acceptance criteria. The inherited OpenXR tracker contains controller action-space and pose infrastructure, but the hand proxies, live diagnostic visualization, and verified Steam Frame rendering path are not yet demonstrated. Passing CI is not hardware validation.
