-- Regression contract for the temporary MAM persistence probes.
-- A failed read callback carrying non-empty data must never trigger a write.
local MARKER = "MAM_PERSISTENCE_PROBE_V1"
local passed = 0

local function check(label, condition)
    if not condition then
        error("FAIL: " .. label)
    end
    passed = passed + 1
end

local function run_probe(path, load_success, load_data, expected_writes)
    local old_global = GLOBAL
    local old_add_sim_post_init = AddSimPostInit
    local old_print = print
    local writes = 0
    local reads = 0

    local sim = {}
    function sim:GetPersistentString(key, callback)
        reads = reads + 1
        if reads == 1 then
            callback(load_success, load_data)
        else
            callback(true, MARKER)
        end
    end
    function sim:SetPersistentString(key, value, encode, callback)
        writes = writes + 1
        if callback ~= nil then callback(true) end
    end

    GLOBAL = {
        TheSim = sim,
        TheNet = { IsDedicated = function() return false end },
        TheWorld = { ismastersim = true },
    }
    AddSimPostInit = function(callback) callback() end
    print = function() end

    local ok, err = pcall(function()
        local chunk, load_error = loadfile(path)
        assert(chunk ~= nil, load_error)
        chunk()
    end)

    GLOBAL = old_global
    AddSimPostInit = old_add_sim_post_init
    print = old_print

    check(path .. " executes without error", ok)
    check(path .. " writes expected number of times", writes == expected_writes)
end

local probes = {
    "dst-mods/tests/runtime_probes/mam_persistence_probe/modmain.lua",
    "dst-mods/tests/runtime_probes/mam_persistence_probe_client/modmain.lua",
}

for _, path in ipairs(probes) do
    run_probe(path, false, "unexpected-existing-content", 0)
    run_probe(path, nil, "unexpected-existing-content", 0)
    run_probe(path, true, "unexpected-existing-content", 0)
    run_probe(path, false, MARKER, 0)
    run_probe(path, nil, MARKER, 0)
    run_probe(path, true, MARKER, 0)
    run_probe(path, false, nil, 1)
    run_probe(path, nil, nil, 1)
    run_probe(path, true, "", 1)
end

io.write("PASS: ", passed, " MAM persistence probe safety assertions\n")
