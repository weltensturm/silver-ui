---@class Addon
local Addon = select(2, ...)

Addon.Units = Addon.Units or {}

local LQT = Addon.LQT
local Override = LQT.Override
local Script = LQT.Script
local Style = LQT.Style


Addon.Units.HealthLoss = Addon.Units.HealthBar {

    ['.Bar'] = Style
        :StatusBarColor(1, 0, 0)
        :MinMaxValues(0, 1, Enum.StatusBarInterpolation.Immediate)
    {
        function(self)
            self:GetStatusBarTexture():SetBlendMode('ADD')
        end
    }
}
