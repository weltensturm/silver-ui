---@class Addon
local Addon = select(2, ...)

Addon.Assets = {}

Addon.Assets.StatusBars = {}

local _silverui_bars = {
    {'SilverUI Bar Shaded', 'Interface/AddOns/SilverUI/art/bar-shaded'},
    {'SilverUI Bar Inset', 'Interface/AddOns/SilverUI/art/bar-inset'},
    {'SilverUI Bar Modern', 'Interface/AddOns/SilverUI/art/bar-modern'},
}

---@return boolean
function LoadBarsLsm()

    if not LibStub then -- TODO: embed libstub
        return false
    end

    local lsm = LibStub:GetLibrary("LibSharedMedia-3.0")

    if not lsm then
        return false
    end

    for _, bar in pairs(_silverui_bars) do
        lsm:Register('statusbar', bar[1], bar[2])
    end

    local sortedBars = {}

    for name, path in pairs(lsm:HashTable("statusbar")) do
        table.insert(sortedBars, { path, name })
    end

    table.sort(sortedBars, function(a, b) return a[2] < b[2] end)

    for _, entry in ipairs(sortedBars) do
        entry[2] = '|T' .. entry[1] .. ':0:2|t ' .. entry[2]
    end

    Addon.Assets.StatusBars = sortedBars

    return true
end

function LoadBarsFallback()

    local sortedBars = _silverui_bars

    table.insert(sortedBars, {})

    table.insert(sortedBars, {'Blizzard', 'Interface/TargetingFrame/UI-StatusBar' })
    table.insert(sortedBars, {'Blizzard Character Skills Bar', 'Interface/PaperDollInfoFrame/UI-Character-Skills-Bar' })
    table.insert(sortedBars, {'Blizzard Raid Bar', 'Interface/RaidFrame/Raid-Bar-Hp-Fill' })
    table.insert(sortedBars, {'Solid', 'Interface/Buttons/WHITE8X8' })

    table.sort(sortedBars, function(a, b) return a[2] < b[2] end)

    for _, entry in ipairs(sortedBars) do
        entry[2] = '|T' .. entry[1] .. ':0:2|t ' .. entry[2]
    end

    Addon.Assets.StatusBars = sortedBars
end


if not LoadBarsLsm() then
    LoadBarsFallback()
end

