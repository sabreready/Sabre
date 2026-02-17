# Animal Companion Mod — dylib

## Features
- 🐾 **Floating toggle button** — tap to open/close mod menu
- ⭐ **Spinning items** — scrollable rail of items with rotation + glow animations
- 👾 **Monster spawner** — spawns a random monster with on-screen flash card

## How to Build
1. Install [Theos](https://theos.dev/docs/installation)
2. Clone/place this folder anywhere
3. Run: `make package`
4. Output `.deb` / `.dylib` is in `packages/`

## How to Install (KSign / SideLoadly)
- **KSign**: Add the `.dylib` as an injection target on the Animal Companion IPA
- **SideLoadly**: Use "Advanced Options" → inject dylib → point to the built `.dylib`

## Adding Real Spawn Offsets
In `Tweak.mm`, find `triggerMonsterSpawn:` and uncomment the spawn hook block.
Replace `0xYOUROFFSET` with the address from IDA Pro / Ghidra after reversing the game binary.

For il2cpp games use:
```objc
void *fn = il2cpp_resolve_icall("YourNamespace.MonsterManager::Spawn");
```

## File Structure
```
AnimalCompanionMod/
├── Tweak.h       — helpers, base address, monster name list
├── Tweak.mm      — all mod logic and UI
├── Makefile      — Theos build config
└── control       — package metadata
```
