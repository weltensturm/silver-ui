---@class Addon
local Addon = select(2, ...)

Addon.Units = Addon.Units or {}

local LQT = Addon.LQT
local SELF = LQT.SELF
local Event = LQT.Event
local Override = LQT.Override
local Script = LQT.Script
local Style = LQT.Style


Addon.Units.HealthPrediction = Addon.Units.HealthBar {

    [Override.Update] = function(self)
        local health = UnitHealth(self.unit)
        local healthMax = UnitHealthMax(self.unit)
        local incoming = UnitGetIncomingHeals(self.unit) or 0
        if incoming > 0 then
            self.Bar:Show()
            local ratio = 1 - (health + incoming) / math.max(0.1, healthMax)
            self.MaskLeft:SetPoint('BOTTOMLEFT', self:GetParent(), 'BOTTOMLEFT',
                                   self:GetWidth()*ratio/2, 0)
            self.MaskRight:SetPoint('BOTTOMRIGHT', self:GetParent(), 'BOTTOMRIGHT',
                                    -self:GetWidth()*ratio/2, 0)
        else
            self.Bar:Hide()
        end
    end,
    [Event.UNIT_HEAL_PREDICTION] = SELF.Update,

    ['.Bar'] = Style
        :VertexColor(0, 1, 0, 0.2)
        :BlendMode 'ADD'
}
