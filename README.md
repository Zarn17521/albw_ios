# ALBW iOS

An independent iOS adaptation project for the open-source `albw-native` port.

**Target:** iPhone 15 (A16, arm64/arm64e), landscape, Metal, touch-first controls, 30/60 FPS pacing.

## Project status

This repository is an iOS foundation, not a playable port yet. The upstream project currently targets Linux and uses SDL3/OpenGL; its game code has a 32-bit memory/layout assumption. iOS integration therefore needs a deliberate architecture/ABI compatibility investigation before game code can be linked. A Metal view or successful CI build alone does not mean the game is running.

## Principles

- Keep this repository separate from upstream; do not modify the upstream repository.
- Do not include ROMs, keys, proprietary game assets, or user save data.
- The user supplies their own legally obtained game dump. Any future import path must validate locally and never upload game data.
- Keep the native game core, iOS platform layer, renderer, input, and save-data adapter as separate modules.
- Do not integrate ZN's Library RAM Donor until the game core runs and a stable allocator interface has been demonstrated.
- Preserve upstream license and attribution; review all upstream file-level licensing before importing code.

## Planned milestones

1. **Foundation:** iOS project structure, arm64 build checks, CI, and architecture notes.
2. **Platform layer:** lifecycle, file access, touch input, orientation, and save locations.
3. **Renderer:** Metal presentation path and a verified frame loop.
4. **Core compatibility:** resolve the upstream 32-bit assumptions and port only the required interfaces.
5. **Game integration:** load user-provided data locally and reach the title screen.
6. **Device validation:** test on iPhone 15 A16 at 30 FPS, then evaluate 60 FPS.
7. **Optional integration:** ZN's Library adapter after the above gates pass.

## Upstream

- https://github.com/spacestate1/albw-native

The upstream README documents the supported European release and its own build requirements. This project does not redistribute game data or claim compatibility until tested.

## Build

The initial CI validates the Swift/iOS foundation only. It does not build a playable IPA yet.
