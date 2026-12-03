# MAM persistence probe — temporary diagnostic

These are two standalone diagnostic mods, not part of Metals and More Reforged. They do not alter gameplay, MAM configuration, world data, or other mods.

## Why there are two probes

DST separates client-only mods from server mods. A single mod declared as server-only cannot establish that its code ran in a player's client context. Therefore this probe is split:

- `mam_persistence_probe_client/`: `client_only_mod = true`, `all_clients_require_mod = false`. Tests the local player's client process.
- `mam_persistence_probe/`: `client_only_mod = false`, `all_clients_require_mod = false`. Tests the server simulation; it logs `host` or `dedicated` according to the runtime context.

Do not enable the client-only probe as a server mod to infer client behavior. Do not change either modinfo flag for the test.

## What each probe checks

- Calls `TheSim:GetPersistentString` asynchronously after `AddSimPostInit`.
- On a missing/empty key, writes one fixed marker using `TheSim:SetPersistentString`.
- Checks the write callback and performs an immediate read-back.
- On a later full game-process startup, checks whether the exact marker survived.
- Uses distinct, fixed namespaced keys for client, host and dedicated contexts.
- Refuses to overwrite a non-empty unexpected value.

The probes use simple relative key names. They do not use `io.open`, path traversal, game configuration files, cluster files, or sandbox escape flags.

## Manual runtime procedure

1. Copy both folders into the DST mods directory as separate local mods.
2. Enable `MAM Persistence Probe Client` in the local **Client Mods** tab.
3. Enable `MAM Persistence Probe` in the **Server Mods** tab for a listen-host world. Start the world and inspect the host/server log.
4. Fully exit DST, restart it, and repeat. A later startup must report the matching marker survived.
5. For dedicated-server coverage, enable only the server probe in the dedicated server's mod configuration. Inspect its server log, fully restart the server process, and inspect the next startup.
6. Record platform, DST build, role, exact log lines, and whether the marker survived a full process restart.
7. Disable/remove both temporary probes after collecting evidence.

## Interpretation

- `PASS: immediate read-back...` proves only immediate read-after-write in that process.
- `PASS: ... survived a previous full game restart` is the persistence evidence for that context.
- `FIRST-RUN` means no matching marker was available; it does not prove why it was absent.
- `BLOCKED` or `FAIL` must be recorded as such; do not infer success.
- Client, host and dedicated results are independent. A pass in one context does not prove another.
- This does not test Workshop update detection, MAM version discovery, popup timing, Steam Cloud, or cross-machine synchronization.

No DST runtime result is claimed by this repository change. CI can check Lua syntax only; the game must execute each probe for runtime evidence.
