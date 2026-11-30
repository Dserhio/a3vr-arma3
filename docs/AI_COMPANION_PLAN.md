# A3VR AI Companion — prototype plan

Status: design specification only. This document does not claim that an AI companion is implemented or running in Arma 3.

## Goal

Add an optional AI squad companion to the A3VR / Steam Frame project. The companion should eventually be able to speak with the player, understand a small set of game events, remember the current mission context, and appear as an in-world character. It must remain optional and must not interfere with the core VR tracking work.

## Development order

### Phase 0 — keep the VR foundation stable
- Finish and validate independent left/right controller pose tracking.
- Keep the hand-only MVP and its diagnostics independent of the companion.
- Do not make the companion a dependency for launching Arma 3.

### Phase 1 — desktop conversation prototype
- A separate Windows companion process, not code injected into Arma 3.
- Text chat first; voice input/output is a later opt-in capability.
- A small, explicit set of commands and responses.
- A visible connection/status indicator and a clear way to stop the companion.
- No always-on microphone, background recording, or automatic upload of audio.

### Phase 2 — safe game-event bridge
- Use a documented, narrow message format between Arma 3 and the companion.
- Initially send only non-sensitive events such as mission started, player injured, objective updated, and mission ended.
- Validate message size, type, and rate; reject unknown commands.
- The companion may suggest actions, but must not execute game commands or control the player without explicit confirmation.

### Phase 3 — in-game presence
- Add a simple visible avatar/marker and basic non-verbal reactions.
- Later explore head/hand gaze and gestures after Steam Frame hand tracking is reliable.
- Keep avatar rendering separate from AI conversation logic.

### Phase 4 — voice and persistent character
- Add push-to-talk voice input and spoken responses only after the text prototype works.
- Make memory inspectable and editable; store only user-approved preferences and mission notes.
- Provide a reset/delete mechanism and clear controls for any external AI service.
- Do not present the companion as a real person or imply it has human feelings.

## Proposed architecture

```
Arma 3 / A3VR
    |
    | allow-listed mission events (local IPC)
    v
A3VR Companion Bridge
    |
    v
Companion Desktop App
    |-- conversation and dialogue state
    |-- optional AI provider adapter
    |-- user-approved memory store
    |-- optional push-to-talk audio
    v
Later: in-game avatar / voice playback
```

The first implementation should use a local, documented IPC mechanism (for example, a localhost-only named pipe or loopback socket) with strict input validation. The exact transport must be chosen after reviewing the existing extension and launcher architecture. Do not introduce remote process injection, memory writing, or unrestricted command execution.

## Initial acceptance criteria

- Arma 3 starts and runs normally when the companion is absent or disabled.
- The companion can be started and stopped independently.
- Text conversation works without microphone permission.
- Only allow-listed game events are accepted.
- No game-changing action is performed without explicit player confirmation.
- Logs avoid recording private conversation content by default.
- The project documents setup, limitations, and how to disable the feature.

## Current limitations

This is a plan, not a working feature. No AI model, voice service, avatar, or Arma bridge has been integrated yet. The first deliverable should be a standalone text-only Windows prototype; integrating it into Arma before the VR tracking pipeline is stable would make debugging harder.
