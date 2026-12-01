---@class Addon
local Addon = select(2, ...)

Addon.Units = Addon.Units or {}

local LQT = Addon.LQT
local Hook = LQT.Hook
local Script = LQT.Script
local UnitEvent = LQT.UnitEvent
local SELF = LQT.SELF
local Style = LQT.Style
local Frame = LQT.Frame
local StatusBar = LQT.StatusBar


Addon.Units.Shield = Frame { LQT.UnitEventBase } {
    [Hook.SetEventUnit] = function(self, unit)
        self.unit = unit
        self:Update()
    end,

    Update = function(self)
        if not self.unit then return end
        self.Bar:SetMinMaxValues(0, UnitHealthMax(self.unit))
        self.Bar:SetValue(UnitGetTotalAbsorbs(self.unit))
    end,

    [Script.OnSizeChanged] = SELF.Update,
    [UnitEvent.UNIT_ABSORB_AMOUNT_CHANGED] = SELF.Update,

    Bar = StatusBar
        :AllPoints()
        :StatusBarTexture 'Interface/AddOns/SilverUI/art/bar-absorb'
        :MinMaxValues(0, 1)
        :Value(0)
        -- :VertexColor(0.5, 0.5, 1, 0.8)
    {
        function(self)
            self:GetStatusBarTexture():SetBlendMode('ADD')
        end
    }
}
