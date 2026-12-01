---@class Addon
local Addon = select(2, ...)

local LQT = Addon.LQT
local query, Style, Frame = LQT.query, LQT.Style, LQT.Frame


local hide = Frame:Hide().new()

hooksecurefunc('ToggleWorldMap', function()
    WorldMapFrame:ClearAllPoints()
    WorldMapFrame:SetPoint('CENTER', UIParent, 'CENTER')
end)
WorldMapFrame:SetScale(0.85)
WorldMapFrame.BlackoutFrame:SetParent(hide)

