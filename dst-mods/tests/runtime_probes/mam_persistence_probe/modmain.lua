-- Temporary diagnostic only. This file does not belong to the MAM runtime.
-- Uses a fixed, namespaced test key; never reads or writes MAM/game config files.
local G = GLOBAL

local KEY_PREFIX = "mam_persistence_probe_20261202_"
local MARKER = "MAM_PERSISTENCE_PROBE_V1"

local function log(message)
    print("[MAM persistence probe] " .. tostring(message))
end

local function safe_role()
    local dedicated = false
    if G.TheNet ~= nil and G.TheNet.IsDedicated ~= nil then
        local ok, result = pcall(G.TheNet.IsDedicated, G.TheNet)
        dedicated = ok and result == true
    end

    if dedicated then
        return "dedicated"
    end

    if G.TheWorld ~= nil and G.TheWorld.ismastersim == true then
        return "host"
    end

    return "client"
end

local function read_back(key, expected)
    local ok, err = pcall(G.TheSim.GetPersistentString, G.TheSim, key, function(read_ok, data)
        if read_ok == true and data == expected then
            log("PASS: read-back callback returned the exact marker.")
        else
            log("FAIL: read-back mismatch; success=" .. tostring(read_ok)
                .. ", data=" .. tostring(data))
        end
    end)

    if not ok then
        log("FAIL: GetPersistentString threw: " .. tostring(err))
    end
end

local function run_probe()
    if G.TheSim == nil or G.TheSim.GetPersistentString == nil
        or G.TheSim.SetPersistentString == nil then
        log("BLOCKED: TheSim persistent-string API is unavailable in this context.")
        return
    end

    local role = safe_role()
    local key = KEY_PREFIX .. role
    log("START role=" .. role .. " key=" .. key)

    local ok, err = pcall(G.TheSim.GetPersistentString, G.TheSim, key, function(load_ok, data)
        if load_ok == true and data == MARKER then
            log("PASS: marker survived a previous game/mod startup for role=" .. role .. ".")
            return
        end

        if load_ok == true and data ~= nil and data ~= "" then
            log("BLOCKED: key already contains unexpected data; refusing to overwrite.")
            return
        end

        log("FIRST-RUN: no matching marker found; attempting one write.")
        local write_ok, write_err = pcall(
            G.TheSim.SetPersistentString,
            G.TheSim,
            key,
            MARKER,
            false,
            function(save_ok)
                if save_ok == true then
                    log("PASS: write callback reported success; checking immediate read-back.")
                    read_back(key, MARKER)
                    log("PENDING: restart the game and inspect this role's next startup log.")
                else
                    log("FAIL: write callback reported failure.")
                end
            end
        )

        if not write_ok then
            log("FAIL: SetPersistentString threw: " .. tostring(write_err))
        end
    end)

    if not ok then
        log("FAIL: GetPersistentString threw: " .. tostring(err))
    end
end

if AddSimPostInit ~= nil then
    AddSimPostInit(run_probe)
else
    log("BLOCKED: AddSimPostInit is unavailable.")
end
