---@class Addon
local Addon = select(2, ...)

Addon.Units = Addon.Units or {}

local LQT = Addon.LQT
local Event = LQT.Event
local UnitEvent = LQT.UnitEvent
local Hook = LQT.Hook
local Script = LQT.Script
local SELF = LQT.SELF
local PARENT = LQT.PARENT
local Frame = LQT.Frame
local Texture = LQT.Texture
local MaskTexture = LQT.MaskTexture
local UnitEventBase = LQT.UnitEventBase
local StatusBar = LQT.StatusBar


Addon.Units.HealthBar = Frame { UnitEventBase } {
    SetUnit = function(self, unit)
        self.unit = unit
        self:SetEventUnit(unit, true)
    end,
    Update = function(self)
        self.Bar:SetValue(UnitHealthPercent(self.unit))
        self.MaskLeft:SetSize(self:GetSize())
        self.MaskLeft:SetPoint('BOTTOMLEFT', self.Bar, 'BOTTOMLEFT')
        self.MaskRight:SetSize(self:GetSize())
        self.MaskRight:SetPoint('BOTTOMRIGHT', self.Bar, 'BOTTOMRIGHT')
    end,
    [UnitEvent.UNIT_HEALTH] = SELF.Update,
    -- [UnitEvent.UNIT_MAXHEALTH] = SELF.Update,
    [Event.PLAYER_ENTERING_WORLD] = SELF.Update,

    MaskLeft = MaskTexture
        :Texture'Interface/AddOns/SilverUI/art/hp-sharp',

    MaskRight = MaskTexture
        :Texture'Interface/AddOns/SilverUI/art/hp-sharp',

    [Script.OnSizeChanged] = function(self, w, h)
        self.MaskLeft:SetSize(self:GetParent():GetSize())
        self.MaskRight:SetSize(self:GetParent():GetSize())
    end,

    Bar = StatusBar
        :AllPoints()
        -- :Texture 'Interface/BUTTONS/GreyscaleRamp64'
        -- :Texture 'Interface/TARGETINGFRAME/UI-StatusBar-Glow'
        -- :Texture 'Interface/BUTTONS/UI-Listbox-Highlight2'
        -- :Texture 'Interface/TARGETINGFRAME/UI-StatusBar'
        :StatusBarTexture 'Interface/AddOns/SilverUI/art/bar-shaded'
        :StatusBarColor(0.3, 0.7, 0.1, 1)
        :MinMaxValues(0, 1)

        -- :Texture 'Interface/AddOns/SilverUI/art/bar'
        -- :VertexColor(0.3, 0.7, 0.1, 1)
    {
        function(self, parent)
            local t = self:GetStatusBarTexture()
            t:AddMaskTexture(parent.MaskLeft)
            t:AddMaskTexture(parent.MaskRight)
        end
    }
}


Addon.Units.HealthBarShaped = Addon.Templates.BarShapedMidnightBroke {
    [Hook.SetEventUnit] = function(self, unit)
        self.unit = unit
    end,
    Update = function(self)
        self:SetValue(UnitHealth(self.unit), UnitHealthMax(self.unit))
    end,
    [UnitEvent.UNIT_HEALTH] = SELF.Update,
    [UnitEvent.UNIT_MAXHEALTH] = SELF.Update,
    [Event.PLAYER_ENTERING_WORLD] = SELF.Update,
}
