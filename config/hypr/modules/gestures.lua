------------------
---- GESTURES ----
------------------

-- Scroll windows horizontally (Niri-style scrolling layout): 3 fingers left/right
hl.gesture({ fingers = 3, direction = "horizontal", action = "scroll_move" })
-- Workspace switch: 4 fingers left/right
hl.gesture({ fingers = 4, direction = "horizontal", action = "workspace" })

-- Pre-create workspaces 1-5 so gesture swipes can always live-track to them
for i = 1, 6 do
    hl.workspace_rule({ workspace = tostring(i), persistent = true })
end

-- local function minimize_all()
--     local ws = hl.get_active_workspace()
--     if not ws then return end
--
--     local windows = hl.get_windows()
--     for _, w in pairs(windows) do
--         if w.workspace.id == ws.id then
--             -- Tag the window with its source workspace ID before hiding it
--             local tag = "minimized-ws-" .. ws.id
--             hl.dispatch(hl.dsp.window.tag({ tag = tag, window = w }))
--             hl.dispatch(hl.dsp.window.move({ workspace = "special:minimized", follow = false, window = w }))
--         end
--     end
-- end

-- local function unminimize_all()
--     local min_ws = hl.get_workspace("special:minimized")
--     if not min_ws or min_ws.windows == 0 then return end
--
--     local ws = hl.get_active_workspace()
--     if not ws then return end
--
--     local tag = "minimized-ws-" .. ws.id
--
--     local windows = hl.get_windows()
--     for _, w in pairs(windows) do
--         if w.workspace.name == "special:minimized" then
--             -- Only restore windows that were minimized FROM this workspace
--             for _, t in pairs(w.tags or {}) do
--                 if t == tag then
--                     hl.dispatch(hl.dsp.window.move({ workspace = ws.id, follow = false, window = w }))
--                     hl.dispatch(hl.dsp.window.clear_tags({ window = w }))
--                     break
--                 end
--             end
--         end
--     end
-- end

-- hl.gesture({ fingers = 3, direction = "down", scale = 1.6, action = minimize_all })
-- hl.gesture({ fingers = 4, direction = "down", scale = 1.6, action = minimize_all })
-- hl.gesture({ fingers = 3, direction = "up",   scale = 1.6, action = unminimize_all })
-- hl.gesture({ fingers = 4, direction = "up",   scale = 1.6, action = unminimize_all })

-- Lucid workspace overview (lucidbar/Workspaces.qml): swipe down to open it,
-- up to dismiss. Vertical only, so the 3 & 4 finger horizontal workspace
-- swipes above are untouched. Directional open/close rather than a toggle so
-- the gesture is deterministic - swiping up on an already-closed overview is a
-- harmless no-op. Also reachable via SUPER + W (see modules/binds.lua).
local function overview(action)
    return function()
        hl.dispatch(hl.dsp.exec_cmd("qs ipc call workspaces " .. action))
    end
end

hl.gesture({ fingers = 4, direction = "down", scale = 1.6, action = overview("open") })
hl.gesture({ fingers = 4, direction = "up",   scale = 1.6, action = overview("close") })

-- Special workspaces switch: 3 fingers down/up cycles enabled special workspaces
-- (from lucid-specials.lua) and back to the normal workspace.
local SPECIAL_ORDER = { "special", "music", "comms", "todo", "sysmon" }
local SPECIAL_DATA = (os.getenv("HOME") or "") .. "/.config/hypr/lucid-specials.lua"

local function enabled_specials()
    local chunk = loadfile(SPECIAL_DATA, "t", {})
    local ok, cfg = false, nil
    if chunk then ok, cfg = pcall(chunk) end
    local ws_map = (ok and type(cfg) == "table" and type(cfg.workspaces) == "table") and cfg.workspaces or nil

    local list, seen = {}, {}
    for _, name in ipairs(SPECIAL_ORDER) do
        seen[name] = true
        if not ws_map or type(ws_map[name]) ~= "table" or ws_map[name].enabled ~= false then
            list[#list + 1] = name
        end
    end
    if ws_map then
        local extra = {}
        for name, ws in pairs(ws_map) do
            if not seen[name] and type(ws) == "table" and ws.enabled ~= false then
                extra[#extra + 1] = name
            end
        end
        table.sort(extra)
        for _, name in ipairs(extra) do list[#list + 1] = name end
    end
    return list
end

local function cycle_special(delta)
    return function()
        local list = enabled_specials()
        if #list == 0 then return end

        local shown = hl.get_active_special_workspace()
        local cur = shown and (shown.name:gsub("^special:", "")) or nil

        -- index 0 = normal workspace (no special open), 1..#list = special workspaces
        local idx = 0
        if cur then
            for i, name in ipairs(list) do
                if name == cur then idx = i; break end
            end
            -- if an unlisted special workspace is open (e.g. special:minimized),
            -- swiping up closes it; swiping down jumps into the first listed one
            if idx == 0 and delta < 0 then
                hl.dispatch(hl.dsp.workspace.toggle_special(cur))
                return
            end
        end

        local count = #list + 1
        local next_idx = (idx + delta) % count
        if next_idx == 0 then
            if cur then hl.dispatch(hl.dsp.workspace.toggle_special(cur)) end
        else
            local target = list[next_idx]
            if LucidSpecials and LucidSpecials.toggle then
                LucidSpecials.toggle(target)()
            else
                hl.dispatch(hl.dsp.workspace.toggle_special(target))
            end
        end
    end
end

hl.gesture({ fingers = 3, direction = "down", scale = 1.6, action = cycle_special(1) })
hl.gesture({ fingers = 3, direction = "up",   scale = 1.6, action = cycle_special(-1) })