-- Hyprland entry point.
-- Common behaviour is shared by every graphical host.
-- Hardware-specific differences live under hosts/.

local hostnameFile =
    assert(
        io.open("/etc/hostname", "r"),
        "Unable to read /etc/hostname"
    )

local hostname =
    assert(
        hostnameFile:read("*l"),
        "Unable to read hostname"
    )

hostnameFile:close()

require("common.appearance")
require("common.theme")
require("common.input")
require("common.binds")
require("common.rules")

local supportedHosts = {
    yoga = true,
    legion = true,
}

local profile =
    supportedHosts[hostname]
        and hostname
        or "generic"

local host = require("hosts." .. profile)

local function showDefaultWorkspace(monitor, first, last)
    local active = monitor.active_workspace
    if not active or (active.is_empty and active.id and (active.id < first or active.id > last)) then
        monitor:set_workspace(tostring(first))
    end
end

local function assignWorkspaces()
    local monitors = hl.get_monitors()
    if #monitors == 0 then return end

    table.sort(monitors, function(a, b) return a.name < b.name end)
    local primary = (host.primaryOutput and hl.get_monitor(host.primaryOutput)) or monitors[1]
    local secondary = monitors[1].name ~= primary.name and monitors[1] or monitors[2]

    for id = 1, 10 do
        local output = (id > 5 and secondary) or primary
        hl.workspace_rule({
            workspace = tostring(id),
            monitor = output.name,
            default = id == 1 or (id == 6 and secondary ~= nil),
        })
    end

    -- Rules decide where new workspaces open. Move existing ones too when
    -- applying the split to a running session or reconnecting an output.
    for id = 1, 10 do
        local workspace = hl.get_workspace(tostring(id))
        local output = (id > 5 and secondary) or primary
        if workspace and workspace.monitor and workspace.monitor.name ~= output.name then
            hl.dispatch(hl.dsp.workspace.move({ workspace = tostring(id), monitor = output.name }))
        end
    end

    -- A newly connected monitor can start on an empty fallback workspace
    -- before the split is installed. Leave occupied workspaces visible.
    if secondary then
        showDefaultWorkspace(primary, 1, 5)
        showDefaultWorkspace(secondary, 6, 10)
    end
end

hl.on("config.reloaded", assignWorkspaces)
hl.on("hyprland.start", assignWorkspaces)
hl.on("monitor.added", assignWorkspaces)
hl.on("monitor.removed", assignWorkspaces)
