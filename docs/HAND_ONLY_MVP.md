# A3VR Steam Frame — hand-only MVP

## Goal

The first playable milestone is a pair of independently tracked virtual hands in Arma 3. Do not build or animate a full body, arm IK, shoulder rig, or avatar skeleton in this milestone.

## Required behavior

- Show left and right 3D hand proxies in first-person view, including when no weapon is equipped.
- Drive each hand from its own OpenXR controller pose; keep grip and aim poses separate.
- Validate position and orientation independently for each controller. Never treat a partially valid pose as a fully valid hand.
- Prefer the Valve Frame interaction profile when the active runtime exposes XR_VALVE_frame_controller_interaction and /interaction_profiles/valve/frame_controller_valve.
- Report the active interaction profile and whether inputs are native Frame controls or fallback/emulated controls.
- Report trigger, squeeze/grip, thumbsticks, buttons, and available capacitive/finger state. Unsupported inputs must be explicitly marked unavailable.
- Provide diagnostics with independent left/right validity, position, direction/up axes, and input state.
- Support recentering and independent per-hand calibration offsets. Do not apply weapon calibration offsets to raw hand poses.

## OpenXR pose contract

The native tracker maintains four distinct poses:

| Pose | Meaning | Intended use |
|---|---|---|
| left aim | Left controller pointing/ray pose | UI pointer and diagnostics |
| right aim | Right controller pointing/ray pose | Aim direction and diagnostics |
| left grip | Left physical handle/palm pose | Left visible hand transform |
| right grip | Right physical handle/palm pose | Right visible hand transform and later weapon attachment |

The grip pose is the correct source for palm placement and wrist rotation. The aim pose remains separate for pointing and aiming. Never silently substitute one for the other.

The native Arma extension preserves the existing SQF array fields and appends:
- sample #11: left grip pose
- sample #12: right grip pose

Each pose is serialized as:

`[positionValid, orientationValid, [x,y,z], [directionX,directionY,directionZ], [upX,upY,upZ]]`

Position, direction, and up vectors are converted to Arma axes by the native extension. A consumer must check both validity flags before using the pose. An invalid pose must not be drawn at the origin or treated as a valid hand.

Existing array indices #0 through #10 remain unchanged for compatibility with the current addon.

## Implementation order

1. **Runtime and stereo gate:** establish a stable OpenXR session and two-eye presentation. A grey headset display is a blocker.
2. **Pose telemetry:** publish raw left/right grip and aim poses, validity flags, active profile, and input values through a stable bridge.
3. **Diagnostic visualization:** render simple left/right hand proxies and axes from raw poses. Keep the proxies independent of weapon state.
4. **Pose calibration:** add recentering and independent left/right offsets; verify wrist rotation as well as translation.
5. **Arma hand presentation:** render both hand proxies in first-person stereo with no dependence on the equipped weapon.
6. **Weapon attachment:** only after both hands pass diagnostics, attach the weapon to the right grip; then add the left support hand and two-hand constraints.
7. **Body and IK:** defer body animation, arm IK, and full-body tracking until the hand-only milestone is stable.

## Current code status

- The OpenXR tracker already creates separate aim and grip action spaces for both hands.
- The tracker now stores both physical grip poses in its shared snapshot.
- The extension appends left and right grip poses as fields #11 and #12, leaving existing fields untouched.
- A menu-controlled diagnostic now draws independent left/right grip-position markers and orientation axes from sample fields #11 and #12; the on-screen panel reports aim and grip validity separately.
- Final 3D hand meshes/proxies, live headset validation, and in-game coordinate calibration are **not implemented/verified yet**.
- This source change is not proof of Steam Frame tracking. It must compile, pass automated tests, and then be checked on the actual headset and both controllers.

## Acceptance tests

- Both hands are visible at the same time and remain independently controlled.
- Moving only the left controller moves only the left hand; moving only the right controller moves only the right hand.
- Wrist rotation rotates the corresponding hand correctly on all three axes, including roll.
- Grip and aim poses can be compared live; the selected pose source is visible in diagnostics.
- Tracking loss on one controller does not freeze or corrupt the other hand.
- Hands remain visible with no weapon equipped.
- The display is genuinely stereoscopic; a successful compile alone does not count.
- Test report records runtime, active interaction profile, firmware/runtime versions, pose validity, input availability, and offsets.

## Explicit non-goals

No full body, arm IK, weapon handling, magazine manipulation, reloads, medical interactions, inventory grabbing, or multiplayer synchronization in this milestone.