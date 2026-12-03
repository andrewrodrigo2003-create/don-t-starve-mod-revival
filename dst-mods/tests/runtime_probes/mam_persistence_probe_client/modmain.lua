-- Temporary client-only diagnostic. Separate from the server probe and MAM runtime.
local G = GLOBAL

local KEY = "mam_persistence_probe_20261202_client"
local MARKER = "MAM_PERSISTENCE_PROBE_V1"

local function log(message)
    print("[MAM persistence probe client] " .. tostring(message))
end

local function read_back()
    local ok, err = pcall(G.TheSim.GetPersistentString, G.TheSim, KEY, function(read_ok, data)
        if read_ok == true and data == MARKER then
            log("PASS: immediate read-back returned the exact marker.")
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
        log("BLOCKED: TheSim persistent-string API is unavailable in this client context.")
        return
    end

    log("START role=client key=" .. KEY)
    local ok, err = pcall(G.TheSim.GetPersistentString, G.TheSim, KEY, function(load_ok, data)
        if load_ok == true and data == MARKER then
            log("PASS: client marker survived a previous full game restart.")
            return
        end
        if load_ok == true and data ~= nil and data ~= "" then
            log("BLOCKED: key contains unexpected data; refusing to overwrite.")
            return
        end

        log("FIRST-RUN: no matching client marker found; attempting one write.")
        local write_ok, write_err = pcall(
            G.TheSim.SetPersistentString, G.TheSim, KEY, MARKER, false,
            function(save_ok)
                if save_ok == true then
                    log("PASS: write callback reported success; checking immediate read-back.")
                    read_back()
                    log("PENDING: fully restart the client and inspect the next startup log.")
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
