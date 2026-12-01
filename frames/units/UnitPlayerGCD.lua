---@class Addon
local Addon = select(2, ...)

local LQT = Addon.LQT
local SELF = LQT.SELF
local Event = LQT.Event
local Script = LQT.Script
local Frame = LQT.Frame
local Texture = LQT.Texture
local StatusBar = LQT.StatusBar


local IsRetail = WOW_PROJECT_ID == WOW_PROJECT_MAINLINE


local GCD_SPELL_ID = 61304


local GetSpellCooldown = C_Spell.GetSpellCooldown or function(...)
    local start, duration, enabled, modrate = _G.GetSpellCooldown(...)
    return {
        startTime = start,
        duration = duration,
        enabled = enabled,
        modRate = modrate
    }
end


Addon.Units.GCD = Frame {
    gcdSpell = 0,
    gcdStart = 0,
    gcdDuration = 0,

    inGcd = false,
    lastUpdate = 0,

    Bar = StatusBar
        :AllPoints()
        :StatusBarTexture 'Interface/CastingBar/UI-CastingBar-Spark'
        :StatusBarColor(1, 1, 1, 0)
    {
        Spark = Texture
            :Size(14, 28)
            :Texture 'Interface/CastingBar/UI-CastingBar-Spark'
            :BlendMode 'ADD'
        {
            function(self)
                self:SetPoint('CENTER', self:GetParent():GetStatusBarTexture(), 'RIGHT')
            end
        }
    },

    [Event.SPELL_UPDATE_COOLDOWN] = function(self, spellId, baseSpellId, category, startRecoveryCategory, itemId)
        local id = spellId or baseSpellId
        if id then
            local cd = GetSpellCooldown(id)
            if cd and cd.isOnGCD then
                self.inGcd = id
                self.Bar:Show()
                self.Bar:SetTimerDuration(C_Spell.GetSpellCooldownDuration(id, false))
            end
        end
    end,

    Update = function(self)
        local casting = select(1, UnitCastingInfo('player')) or select(1, UnitChannelInfo('player'))
        if casting then
            self.Bar:Hide()
        else
            local cd = GetSpellCooldown(self.inGcd)
            if not cd or not cd.isOnGCD then
                self.Bar:Hide()
            end
        end
    end,

    [Event.UNIT_SPELLCAST_START] = SELF.Update,
    [Event.UNIT_SPELLCAST_CHANNEL_START] = SELF.Update,
    [Event.UNIT_SPELLCAST_EMPOWER_START] = SELF.Update,

    [Script.OnUpdate] = function(self)
        local time = GetTime()
        if self.inGcd and self.lastUpdate + 0.01 < time then
            self.lastUpdate = time
            self:Update()
        end
    end,

}
