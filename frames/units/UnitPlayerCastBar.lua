---@class Addon
local Addon = select(2, ...)

Addon.Units = Addon.Units or {}

local LQT = Addon.LQT
local UnitEvent = LQT.UnitEvent
local SELF = LQT.SELF
local PARENT = LQT.PARENT
local Frame = LQT.Frame
local Texture = LQT.Texture
local FontString = LQT.FontString
local StatusBar = LQT.StatusBar


local IsRetail = WOW_PROJECT_ID == WOW_PROJECT_MAINLINE


Addon.Units.PlayerCastBar = Frame { LQT.UnitEventBase } {
    SetUnit = function(self, unit)
        self.unit = unit
        self:SetEventUnit(unit)
        self:Update()
    end,

    Update = function(self)
        local channeling, casting
        local castID
        local name, text, texture, startTimeMS, endTimeMS, isTradeSkill, notInterruptible, spellId, a, empower
            = UnitChannelInfo(self.unit)
        channeling = name
        if not name then
            name, text, texture, startTimeMS, endTimeMS, isTradeSkill, castID, notInterruptible, spellId
                = UnitCastingInfo(self.unit)
            casting = name
        end

        if casting or channeling then
            self.Text.Text:SetText(text)
            if notInterruptible then
                self.Text.Text:SetTextColor(0.8, 0.8, 0.8, 0.8)
                self.Bar.Spark:SetVertexColor(1, 0.95, 0.95, 1)
            else
                self.Text.Text:SetTextColor(1, 1, 1, 1)
                self.Bar.Spark:SetVertexColor(1, 1, 1, 1)
            end
            if casting then
                self.Bar:SetTimerDuration(
                    UnitCastingDuration('player'),
                    Enum.StatusBarInterpolation.Immediate,
                    Enum.StatusBarTimerDirection.ElapsedTime
                )
            else
                self.Bar:SetTimerDuration(
                    UnitChannelDuration('player'),
                    Enum.StatusBarInterpolation.Immediate,
                    Enum.StatusBarTimerDirection.RemainingTime
                )
            end
            self.Bar:Show()
            self.Text:Show()
        else
            self.Text:Hide()
            self.Bar:Hide()
        end
    end,

    [UnitEvent.UNIT_SPELLCAST_START] = SELF.Update,
    [UnitEvent.UNIT_SPELLCAST_DELAYED] = SELF.Update,
    [UnitEvent.UNIT_SPELLCAST_STOP] = SELF.Update,
    [UnitEvent.UNIT_SPELLCAST_CHANNEL_START] = SELF.Update,
    [UnitEvent.UNIT_SPELLCAST_CHANNEL_UPDATE] = SELF.Update,
    [UnitEvent.UNIT_SPELLCAST_CHANNEL_STOP] = SELF.Update,
    [UnitEvent.UNIT_SPELLCAST_EMPOWER_START] = IsRetail and SELF.Update,
    [UnitEvent.UNIT_SPELLCAST_EMPOWER_UPDATE] = IsRetail and SELF.Update,
    [UnitEvent.UNIT_SPELLCAST_EMPOWER_STOP] = IsRetail and SELF.Update,

    Bar = StatusBar
        :AllPoints()
        :StatusBarTexture 'Interface/AddOns/SilverUI/art/bar'
        :StatusBarColor(1, 1, 1, 0.75)
    {
        Spark = Texture
            .CENTER:RIGHT(PARENT:GetStatusBarTexture())
            :Size(16, 16)
            :Texture'Interface/AddOns/SilverUI/art/castbar-spark',
    },

    Text = Frame:AllPoints(PARENT) {
        Text = FontString
            .CENTER:CENTER(0, -7)
            :Font('Fonts/FRIZQT__.ttf', 8.5)
            :ShadowColor(0, 0, 0, 0.7)
            :ShadowOffset(1, -1)

    }
}

