---@class Addon
local Addon = select(2, ...)

---@class Addon.Templates
Addon.Templates = Addon.Templates or {}


local LQT = Addon.LQT
local Override = LQT.Override
local Hook = LQT.Hook
local UnitEvent = LQT.UnitEvent
local Script = LQT.Script
local SELF = LQT.SELF
local PARENT = LQT.PARENT
local Frame = LQT.Frame
local FontString = LQT.FontString
local Texture = LQT.Texture
local StatusBar = LQT.StatusBar


Addon.Templates.CastSparkOnly = Frame { LQT.UnitEventBase }
    :IgnoreParentAlpha(true)
{

    [Hook.SetEventUnit] = function(self, unit)
        self.unit = unit
        self:SetAlpha(0)
        self:UpdateCastBar()
    end,

    UpdateCastBar = function(self)
        local channeling, casting
        local castID
        local name, text, texture, startTimeMS, endTimeMS, isTradeSkill, notInterruptible, spellId
            = UnitChannelInfo(self.unit)
        channeling = name
        if not name then
            name, text, texture, startTimeMS, endTimeMS, isTradeSkill, castID, notInterruptible, spellId
                = UnitCastingInfo(self.unit)
            casting = name
        end

        if casting or channeling then
            self.Text:SetText(text)
            self.Bar:Show()
            self.Text:SetVertexColorFromBoolean(
                notInterruptible,
                {r=1, g=0.5, b=0.5, a=1},
                {r=1, g=1, b=0, a=1}
            )
            self.Bar.Spark:SetVertexColorFromBoolean(
                notInterruptible,
                {r=1, g=0.2, b=0.2, a=1},
                {r=1, g=1, b=1, a=1}
            )
            self.Bar:SetReverseFill(channeling and true or false)
            self.Bar:SetMinMaxValues(startTimeMS, endTimeMS)
            self:SetAlpha(1)
            self.endTime = GetTime() + 999999
        else
            -- self.Bar:Hide()
            -- self.Bar:SetWidth(1)
            self.endTime = GetTime()
        end

    end,

    [UnitEvent.UNIT_SPELLCAST_START] = SELF.UpdateCastBar,
    [UnitEvent.UNIT_SPELLCAST_DELAYED] = SELF.UpdateCastBar,
    [UnitEvent.UNIT_SPELLCAST_STOP] = SELF.UpdateCastBar,
    [UnitEvent.UNIT_SPELLCAST_CHANNEL_START] = SELF.UpdateCastBar,
    [UnitEvent.UNIT_SPELLCAST_CHANNEL_UPDATE] = SELF.UpdateCastBar,
    [UnitEvent.UNIT_SPELLCAST_CHANNEL_STOP] = SELF.UpdateCastBar,

    [UnitEvent.UNIT_SPELLCAST_INTERRUPTED] = function(self)
        self.Text:SetText 'Interrupted'
        self.endTime = GetTime()
    end,

    [Script.OnUpdate] = function(self)
        if self:GetAlpha() == 0 then return end
        local time = GetTime()
        if self.Bar:IsShown() then
            self.Bar:SetValue(time * 1000)
        end
        self:SetAlpha(1 - Clamp((time - self.endTime)*2, 0, 1)^2)
    end,

    Bar = StatusBar
        :AllPoints()
        :StatusBarTexture 'Interface/CastingBar/UI-CastingBar-Spark'
        :StatusBarColor(1, 1, 1, 0)
    {
        Spark = Texture
            :Size(7, 14)
            :Texture 'Interface/CastingBar/UI-CastingBar-Spark'
            :BlendMode 'ADD'
        {
            function(self)
                self:SetPoint('CENTER', self:GetParent():GetStatusBarTexture(), 'RIGHT')
            end
        }
    },
    Text = FontString
        .TOP:CENTER()
        :Font('Fonts/FRIZQT__.ttf', 10, '')
        :Alpha(0.7)
        :ShadowOffset(1, -1)
}
