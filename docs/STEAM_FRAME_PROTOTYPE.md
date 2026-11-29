# A3VR Steam Frame — native OpenXR prototype

## Purpose

This branch is the isolated Steam Frame development line. It does not modify `main` or `vrmod-development`. The latter remains the reference/fallback implementation.

The first objective is to validate the Steam Frame OpenXR route independently of gameplay: runtime discovery, headset session, stereo swapchains, head pose, left/right grip and aim poses, controller actions, and haptics. Arma integration is a later milestone.

## What the inherited prototype already contains

The starting point is commit `f20f8e46a95e746411799aa330c5709fe3bcfdeb`.

The first gameplay-facing target is the **hand-only MVP** defined in [HAND_ONLY_MVP.md](HAND_ONLY_MVP.md): two independent visible hands, separate aim/grip telemetry, and no full body or IK until the hands pass hardware validation. The native tracker already enumerates OpenXR extensions and optionally enables `XR_VALVE_frame_controller_interaction`; suggests `/interaction_profiles/valve/frame_controller_valve`; creates separate aim and grip action spaces for both hands; creates D3D11 OpenXR resources and per-eye swapchains; and exposes tracking through the Arma extension and shared state.

These are source-code capabilities, not proof of successful Steam Frame operation. The previous grey headset image means the render/presentation path must be diagnosed before gameplay controls are considered working.

## Prototype milestones

1. **Runtime handshake** — report the active OpenXR runtime, HMD system, enabled extensions, and session state. Fail clearly if SteamVR is not the active runtime or D3D11 requirements cannot be met.
2. **Controller profile** — verify that the active profile is the Valve Frame profile, then verify valid left/right aim and grip poses independently.
3. **Input and haptics** — validate trigger, squeeze, thumbsticks, buttons, and both haptic outputs. Do not silently treat an emulated gamepad as native controller tracking.
4. **Stereo presentation** — verify two valid eye views, swapchain acquisition, rendering, release, and submission. A grey display is a failed milestone.
5. **Arma bridge** — only after the standalone OpenXR path passes, connect the tested poses and actions to Arma through its supported extension API.
6. **Weapon interaction** — implement right-hand orientation, two-hand grip, reload and inventory interactions after the above tests pass.

## Safety and scope

- No remote DLL injection, remote memory writes, or remote thread creation.
- Use the documented Arma extension interface for game communication.
- Keep SteamVR/OpenXR runtime selection explicit and observable.
- Never mark a milestone complete from a successful compile alone.
- Hardware validation requires a real Steam Frame headset and controllers.

## Current status

This is a development branch and a reproducible build starting point. It is not yet a verified Steam Frame release. The cloud workflow compiles, runs the existing automated tests, and packages an installable diagnostic build.
