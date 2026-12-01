---@class Addon
local Addon = select(2, ...)

local LQT = Addon.LQT
local Event = LQT.Event
local UnitEvent = LQT.UnitEvent
local Hook = LQT.Hook
local Script = LQT.Script
local SELF = LQT.SELF
local PARENT = LQT.PARENT
local Style = LQT.Style
local Frame = LQT.Frame
local CheckButton = LQT.CheckButton
local Texture = LQT.Texture
local MaskTexture = LQT.MaskTexture
local FontString = LQT.FontString
local AnimationGroup = LQT.AnimationGroup
local Animation = LQT.Animation

local UnitButton = Addon.Templates.UnitButton
local SettingsWidgets = Addon.SettingsWidgets

---@class SilverUI.Modules.Target: SilverUI.Module
local Module = Addon:Module 'Target'

Module:Profiles {
    Default = {
        enabled = true,
        above = true,
    }
}

Module:SettingsUI {

    Frame:Size(4, 4),

    FontString
        :Font('Fonts/FRIZQT__.ttf', 16, '')
        :TextColor(1, 0.8196, 0)
        :Text 'Target Frame',

    SettingsWidgets.CheckBox
        :Label 'Enable'
        :Get(function(self) return Module.profile.enabled end)
        :Set(function(self, value) Module.profile.enabled = value end),

}

function Module:OnLoad()
    if self.profile.enabled then
        local Hider = Frame
            :Hide()
            .new()

        Style
            :UnregisterAllEvents()
            :Parent(Hider)(TargetFrame)

        Module.UnitTarget
            .BOTTOM:TOP(SilverUIPlayerFrame, 0, -16.5)
            :EventUnit 'target'
            .new(UIParent, 'SilverUITargetFrame')
    end
end

Module.UnitTarget = UnitButton { LQT.UnitEventBase }
    :Size(300, 20)
    :Attribute('unit', 'target')
    :Alpha(0.75)
    :FrameLevel(10)
{
    [Event.PLAYER_TARGET_CHANGED] = function(self)
        self:UpdateName()
        self.HpText:SetText(UnitHealth('target'))
        self.PowerText:SetText(UnitPower('target'))
    end,
    [UnitEvent.UNIT_HEALTH] = function(self)
        self.HpText:SetText(UnitHealth('target'))
        self:UpdateName()
    end,
    [UnitEvent.UNIT_POWER_FREQUENT] = function(self)
        self.PowerText:SetText(UnitPower('target'))
    end,

    [Script.OnEnter] = function(self)
        self.HpText:SetAlpha(1)
        self.PowerText:SetAlpha(1)
    end,
    [Script.OnLeave] = function(self)
        self.HpText:SetAlpha(0)
        self.PowerText:SetAlpha(0)
    end,

    [Hook.SetEventUnit] = function(self, unit)
        -- self.Auras:SetEventUnit(unit)
    end,

    UpdateName = function(self)
        local name, surname = UnitFullName('target')
        self.Name:SetText(
            (name or '') .. ' ' .. (surname or '')
            -- string.format(
            --     '%s |cffbb3333%d',
            --     UnitName('target') or '',
            --     UnitHealth('target')/math.max(1, UnitHealthMax('target')) * 100
            -- )
        )
    end,

    Background = Texture
        :AllPoints(PARENT)
        :Texture 'Interface/AddOns/SilverUI/art/target-shadow'
        :TexCoord(0, 1, 1, 0),

    Name = FontString
        .CENTER:CENTER(0, 2)
        :Font('Fonts/FRIZQT__.ttf', 11, ''),

    HpText = FontString
        .LEFT:LEFT(30, 2)
        :Alpha(0)
        :Font('Fonts/FRIZQT__.ttf', 11, ''),

    PowerText = FontString
        .RIGHT:RIGHT(-30, 2)
        :Alpha(0)
        :Font('Fonts/FRIZQT__.ttf', 11, ''),

    -- Auras = Addon.Units.Auras
    --     :AllPoints(),
    -- [Event.PLAYER_TARGET_CHANGED] = function(self)
    --     self.Auras:SetEventUnit('target')
    -- end,

    TargetOfTarget =  UnitButton { LQT.UnitEventBase }
        .BOTTOM:TOP()
        :Size(300, 20)
        :Attribute('unit', 'targettarget')
    {
        Name = FontString
            .CENTER:CENTER(0, 2)
            :Font('Fonts/FRIZQT__.ttf', 11, ''),
        UpdateName = function(self)
            local name, surname = UnitFullName('targettarget')
            self.Name:SetText(
                (name or '') .. ' ' .. (surname or '')
            )
            -- self.Name:SetText(
            --     -- string.format(
            --         -- '%s |cffbb3333%d',
            --         UnitName('targettarget') or ''
            --         -- UnitHealth('targettarget')/math.max(1, UnitHealthMax('targettarget')) * 100
            --     -- )
            -- )
        end,
        [Event.PLAYER_TARGET_CHANGED] = function(self)
            self:UpdateName()
        end,
        [UnitEvent.UNIT_HEALTH] = function(self)
            self:UpdateName()
        end,
    }
}


