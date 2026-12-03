# MAM persistence probe — temporary diagnostic

This is a standalone DST test mod, not part of Metals and More Reforged. It does not alter gameplay, MAM configuration, world data, or other mods.

## What it checks

- Calls `TheSim:GetPersistentString` asynchronously after `AddSimPostInit`.
- On a missing/empty key, writes one fixed marker using `TheSim:SetPersistentString`.
- Checks the write callback and performs an immediate read-back.
- On a later startup, checks whether the exact marker survived the restart.
- Uses a separate namespaced key for `client`, `host`, and `dedicated` contexts.
- Refuses to overwrite a non-empty unexpected value.

The probe uses only a simple relative key name. It does not use `io.open`, path traversal, game configuration files, cluster files, or sandbox escape flags.

## Manual runtime procedure

1. Copy this folder as a standalone mod into the DST mods directory and enable it for the test session.
2. Start a normal client session. Find `[MAM persistence probe]` in the client log.
3. Confirm the first run reports write callback success and immediate read-back success.
4. Fully exit and restart DST with the probe still enabled. Confirm the next startup reports that the marker survived.
5. Repeat in a listen-host session and, separately, on a dedicated server. Keep the corresponding server/client logs distinct.
6. Record platform, DST build, role, exact log lines, and whether the result survived a full process restart.
7. Disable/remove this temporary probe after collecting evidence.

## Interpretation

- `PASS: read-back callback...` proves only immediate read-after-write in that process.
- `PASS: marker survived...` on a later startup is the persistence evidence.
- `FIRST-RUN` means no matching marker was available; it does not prove why it was absent.
- `BLOCKED` or `FAIL` must be recorded as such; do not infer success.
- A client result does not prove host or dedicated-server behavior. Each role has a separate key.
- This probe does not test Workshop update detection, MAM version discovery, popup timing, Steam Cloud, or cross-machine synchronization.

No DST runtime result is claimed by this repository change. CI can check Lua syntax only; the game must execute this probe for runtime evidence.
