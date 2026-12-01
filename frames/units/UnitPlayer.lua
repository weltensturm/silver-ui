---@class Addon
local Addon = select(2, ...)

Addon.Units = Addon.Units or {}

local LQT = Addon.LQT
local query = LQT.query
local Event = LQT.Event
local UnitEvent = LQT.UnitEvent
local Script = LQT.Script
local Hook = LQT.Hook
local SELF = LQT.SELF
local PARENT = LQT.PARENT
local Style = LQT.Style
local Frame = LQT.Frame
local CheckButton = LQT.CheckButton
local Texture = LQT.Texture
local FontString = LQT.FontString
local Button = LQT.Button

local Signal = Addon.Signal
local color = Addon.util.color

local IsRetail = WOW_PROJECT_ID == WOW_PROJECT_MAINLINE

local CfgHealthBarTexture = Signal('Interface/AddOns/SilverUI/art/bar-inset')
local CfgPowerBarTexture = Signal('Interface/AddOns/SilverUI/art/bar-inset')
local CfgSecondaryPowerBarTexture = Signal('Interface/AddOns/SilverUI/art/bar-inset')
local CfgSkin = Signal('Modern')

---@class SilverUI.Modules.UnitPlayer: SilverUI.Module
local Module = Addon:Module 'Player Frame'

Module:Profiles {
    Default = {
        enabled = true,
        healthBarTexture = CfgHealthBarTexture:Get(),
        powerBarTexture = CfgPowerBarTexture:Get(),
        secondaryPowerBarTexture = CfgSecondaryPowerBarTexture:Get(),
        skin = CfgSkin:Get(),
    }
}

function Module:OnLoad()
    if self.profile.enabled then
        Frame {
            HideBlizzard = function(self, frame)
                Style:Parent(self):UnregisterAllEvents()(frame)
                query(frame, '.CheckButton'):UnregisterAllEvents():Hide()
            end,
        }
        :HideBlizzard(PlayerCastingBarFrame or CastingBarFrame)
        :HideBlizzard(PlayerFrame)
        :Hide()
        .new()

        if Module.profile.skin == 'Classic' then
            Module.UnitPlayerClassic
                .BOTTOM:BOTTOM(0, 45)
                :Scale(1.25)
                .new(UIParent, 'SilverUIPlayerFrame')
        else
            Module.UnitPlayer
                .BOTTOM:BOTTOM(0, 45)
                :Scale(1.25)
                .new(UIParent, 'SilverUIPlayerFrame')
        end

        CfgHealthBarTexture:Set(Module.profile.healthBarTexture)
        CfgHealthBarTexture:Hook(function(value) Module.profile.healthBarTexture = value end)

        CfgPowerBarTexture:Set(Module.profile.powerBarTexture)
        CfgPowerBarTexture:Hook(function(value) Module.profile.powerBarTexture = value end)

        CfgSecondaryPowerBarTexture:Set(Module.profile.secondaryPowerBarTexture)
        CfgSecondaryPowerBarTexture:Hook(function(value)
            Module.profile.secondaryPowerBarTexture = value
        end)

        CfgSkin:Set(Module.profile.skin)
        CfgSkin:Hook(function(value) Module.profile.skin = value end)
    end
end


local BarTextureOptions = {}
if LibStub then -- TODO: embed libstub
    local lsm = LibStub:GetLibrary ("LibSharedMedia-3.0")
    if lsm then
        local options = lsm:HashTable("statusbar")
        for name, path in pairs(options) do
            table.insert(BarTextureOptions, { path, name })
        end
        table.sort(BarTextureOptions, function(a, b) return a[2] < b[2] end)
        for _, entry in ipairs(BarTextureOptions) do
            entry[2] = '|T' .. entry[1] .. ':0:2|t ' .. entry[2]
        end
    end
end

local DropdownBarButton = Style {
    -- barbg = Texture:AllPoints(),
    [Hook.SetEntry] = function(self, _label, value)
        -- self.barbg:SetTexture(value)
    end,
}

Module:SettingsUI {

    [1] = Frame:Size(4, 4),

    [2] = FontString
        :Font('Fonts/FRIZQT__.ttf', 16, '')
        :TextColor(1, 0.8196, 0)
        :Text 'Player Frame',

    [3] = CheckButton
        :Size(24, 24)
        :NormalTexture 'Interface/Buttons/UI-CheckBox-Up'
        :PushedTexture 'Interface/Buttons/UI-CheckBox-Down'
        :HighlightTexture 'Interface/Buttons/UI-CheckBox-Highlight'
        :CheckedTexture 'Interface/Buttons/UI-CheckBox-Check'
        :DisabledCheckedTexture 'Interface/Buttons/UI-CheckBox-Check-Disabled'
        :HitRectInsets(-4, -100, -4, -4)
    {
        function(self)
            self:SetChecked(Module.profile.enabled)
        end,
        [Script.OnClick] = function(self)
            Module.profile.enabled = self:GetChecked()
        end,
        Label = FontString
            .LEFT:RIGHT()
            :Font('Fonts/FRIZQT__.ttf', 12, '')
            :Text 'Enable'
    },

    [4] = BarTextureOptions and Addon.SettingsWidgets.Dropdown
        :ButtonStyle(DropdownBarButton)
        :Options(BarTextureOptions)
        :Label 'Health Bar'
        :Bind(CfgHealthBarTexture),

    [5] = BarTextureOptions and Addon.SettingsWidgets.Dropdown
        :ButtonStyle(DropdownBarButton)
        :Options(BarTextureOptions)
        :Label 'Power Bar'
        :Bind(CfgPowerBarTexture),

    [6] = BarTextureOptions and Addon.SettingsWidgets.Dropdown
        :ButtonStyle(DropdownBarButton)
        :Options(BarTextureOptions)
        :Label 'Secondary Power Bar'
        :Bind(CfgSecondaryPowerBarTexture),

    [7] = Addon.SettingsWidgets.Dropdown
        :Label 'Style'
        :ButtonStyle(Style)
        :Options {
            { 'Classic', 'Classic' },
            { 'Modern', 'Modern' },
        }
        :Bind(CfgSkin),
}


Module.UnitPlayer = Addon.Templates.UnitButton { Addon.Templates.PixelAnchor }
    :Attribute('unit', 'player')
    :Size(300, 300/4)
    :HitRectInsets(20, 20, 25, 25)
{
    Border = Frame
        :AllPoints(PARENT)
        :FrameLevel(5)
    {
        BarOverlay = Texture
            :Texture 'Interface/AddOns/SilverUI/art/playerframe'
            :AllPoints(PARENT)
            :VertexColor(0.1, 0.1, 0.1, 0.7)
    },

    Background = Frame
        :AllPoints(PARENT)
    {
        BarBackground = Texture
            :AllPoints(PARENT)
            :Texture 'Interface/AddOns/SilverUI/art/playerframe-bg'
            :VertexColor(0.1, 0.1, 0.1, 0.9)
    },

    HealthLoss = Addon.Units.HealthLoss
        .TOPLEFT:TOPLEFT(21, -38.5)
        .BOTTOMRIGHT:BOTTOMRIGHT(-21, 21.5)
        :FrameLevel(2)
        :Unit 'player',

    -- HealthPrediction = Addon.Units.HealthPrediction
    --     .TOPLEFT:TOPLEFT(21, -38.5)
    --     .BOTTOMRIGHT:BOTTOMRIGHT(-21, 21.5)
    --     :FrameLevel(2)
    --     :Unit 'player'
    -- {
    --     [CfgHealthBarTexture] = function(self, value)
    --         self.Bar:SetStatusBarTexture(value)
    --     end
    -- },

    HealthBar = Addon.Units.HealthBar
        .TOPLEFT:TOPLEFT(21, -38.5)
        .BOTTOMRIGHT:BOTTOMRIGHT(-21, 21.5)
        :FrameLevel(3)
        :Unit 'player'
    {
        [CfgHealthBarTexture] = function(self, value)
            self.Bar:SetStatusBarTexture(value)
        end
    },

    Shield = IsRetail and Addon.Units.Shield
        .TOPLEFT:TOPLEFT(21, -38.5)
        .BOTTOMRIGHT:BOTTOMRIGHT(-21, 22)
        :FrameLevel(4)
        :EventUnit 'player'
    {
        [Event.PLAYER_ENTERING_WORLD] = SELF.Update,
    },

    PowerBar = Addon.Units.PlayerPowerBar
        .CENTER:CENTER(0, 6)
        :Size(237.5, 7.1)
        -- .TOPLEFT:TOPLEFT(31.5, -26)
        -- .BOTTOMRIGHT:BOTTOMRIGHT(-31.5, 39)
        :EventUnit 'player'
    {
        [CfgPowerBarTexture] = function(self, value)
            self:SetStatusBarTexture(value)
        end
    },

    -- SecondaryPower = Addon.Units.PlayerSecondaryPower
    --     :AllPoints(PARENT)
    --     :Unit 'player'
    -- {
    --     ['.bar > .bar'] = Style {
    --         [CfgSecondaryPowerBarTexture] = function(self, value)
    --             print("SECONDARY POWER BAR", value)
    --             self:SetTexture(value)
    --         end
    --     }
    -- },

    CastBar = Addon.Units.PlayerCastBar
        .TOPLEFT:TOPLEFT(30, -40)
        .BOTTOMRIGHT:BOTTOMRIGHT(-30, 40)
        :FrameLevel(6)
        :Unit 'player',

    GCD = Addon.Units.GCD
        .TOPLEFT:TOPLEFT(30, -33)
        .BOTTOMRIGHT:BOTTOMRIGHT(-30, 35)
        :FrameLevel(11),

    VehicleExit = Button { LQT.UnitEventBase }
        .TOPRIGHT:TOPRIGHT()
        :Size(32, 32)
        :RegisterForClicks('LeftButtonUp')
        :Hide()
        :EventUnit 'player'
    {
        Bg = Texture
            :AllPoints()
            :ColorTexture(0.7, 0.3, 0.3),
        UpdateShow = function(self)
            self:SetShown(CanExitVehicle())
        end,
        [UnitEvent.UNIT_ENTERED_VEHICLE] = SELF.UpdateShow,
        [UnitEvent.UNIT_EXITED_VEHICLE] = SELF.UpdateShow,
        [Script.OnClick] = function(self)
            if UnitOnTaxi("player") then
                TaxiRequestEarlyLanding();
            else
                VehicleExit();
            end
        end,
    }
}

Module.UnitPlayerClassic = Addon.Templates.UnitButton { Addon.Templates.PixelAnchor }
    :Attribute('unit', 'player')
    :Size(300, 300/6)
{
    HealthBarBackground = Texture
        :AllPoints(PARENT.HealthBar)
        :Texture 'Interface/RAIDFRAME/Raid-Bar-Hp-Fill'
        :VertexColor(0.18, 0.18, 0.18, 1),

    PowerBarBackground = Texture
        :AllPoints(PARENT.PowerBar)
        :Texture 'Interface/RAIDFRAME/Raid-Bar-Hp-Fill'
        :VertexColor(0.18, 0.18, 0.18, 1),

    HealthLossBar = LQT.StatusBar { LQT.UnitEventBase }
        :AllPoints(PARENT.HealthBar)
        :EventUnit 'player'
        :MinMaxValues(0, 1)
        :FrameLevel(2)
    {
        Update = function(self)
            self:SetValue(
                UnitHealthPercent('player'),
                Enum.StatusBarInterpolation.ExponentialEaseOut
            )
        end,
        [UnitEvent.UNIT_HEALTH] = SELF.Update,
        [Event.PLAYER_ENTERING_WORLD] = SELF.Update,

        [CfgHealthBarTexture] = function(self, value)
            self:SetStatusBarTexture(value)
            self:SetStatusBarColor(1, 0, 0, 1)
        end
    },

    HealthPredictionBar = LQT.StatusBar { LQT.UnitEventBase }
        .BOTTOM:BOTTOM(0, 4.5)
        :Size(238, 16.5)
        :EventUnit 'player'
        :MinMaxValues(0, 1)
        :FrameLevel(2)
    {
        Update = function(self)
            self:SetMinMaxValues(0, UnitHealthMax('player'))
            self:SetValue(UnitGetIncomingHeals('player'))
        end,
        [UnitEvent.UNIT_HEAL_PREDICTION] = SELF.Update,
        [UnitEvent.UNIT_MAXHEALTH] = SELF.Update,
        [Event.PLAYER_ENTERING_WORLD] = SELF.Update,

        [CfgHealthBarTexture] = function(self, value)
            self:SetStatusBarTexture(value)
            self:SetStatusBarColor(0.3, 0.7, 0.1, 0.3)
        end
    },

    HealthBar = LQT.StatusBar { LQT.UnitEventBase }
        .BOTTOM:BOTTOM(0, 4.5)
        :Size(238, 16.5)
        :EventUnit 'player'
        :MinMaxValues(0, 1)
        :FrameLevel(3)
    {

        Update = function(self)
            self:SetValue(UnitHealthPercent('player'))
        end,
        [UnitEvent.UNIT_HEALTH] = SELF.Update,
        [Event.PLAYER_ENTERING_WORLD] = SELF.Update,

        [CfgHealthBarTexture] = function(self, value)
            self:SetStatusBarTexture(value)
            self:SetStatusBarColor(0.3, 0.7, 0.1, 1)
        end
    },

    Shield = IsRetail and Addon.Units.Shield
        :AllPoints(PARENT.HealthBar)
        :FrameLevel(4)
        :EventUnit 'player'
    {
        [Event.PLAYER_ENTERING_WORLD] = SELF.Update,
    },

    PowerBar = LQT.StatusBar { LQT.UnitEventBase }
        .BOTTOM:TOP(PARENT.HealthBar, 0, 4.5)
        :Size(238, 8)
        :MinMaxValues(0, 1)
    {
        [CfgPowerBarTexture] = function(self, value)
            self:SetStatusBarTexture(value)
        end,

        [Hook.SetEventUnit] = function(self, unit)
            self.unit = unit
        end,

        -- [Hook.SetStatusBarTexture] = function(self)
        --     local t = self:GetStatusBarTexture()
        --     t:AddMaskTexture(self.MaskLeft)
        --     self.MaskLeft:SetPoint('LEFT', t, 'LEFT')
        --     t:AddMaskTexture(self.MaskRight)
        --     self.MaskRight:SetPoint('RIGHT', t, 'RIGHT')
        --     self:UpdateAspect()
        -- end,

        -- MaskLeft = MaskTexture
        --     .TOP:TOP()
        --     .BOTTOM:BOTTOM()
        --     :Texture 'Interface/AddOns/SilverUI/art/playerframe-power-mask',

        -- MaskRight = MaskTexture
        --     .TOP:TOP()
        --     .BOTTOM:BOTTOM()
        --     :Texture 'Interface/AddOns/SilverUI/art/playerframe-power-mask',

        -- UpdateAspect = function(self)
        --     local h = self:GetHeight()
        --     local aspectWidth = math.max(0.01, h) * self.maskAspect
        --     self.MaskLeft:SetWidth(aspectWidth)
        --     self.MaskRight:SetWidth(aspectWidth)
        --     self.endcapWidth = h/2
        -- end,
        -- [Script.OnSizeChanged] = SELF.UpdateAspect,
        -- [Script.OnShow] = SELF.UpdateAspect,

        UpdateValues = function(self)
            self:SetValue(UnitPowerPercent(self.unit))
        end,
        [UnitEvent.UNIT_MAXPOWER] = SELF.UpdateValues,
        [UnitEvent.UNIT_POWER_FREQUENT] = SELF.UpdateValues,


        UpdateColor = function(self)
            local r, g, b, _
            self.powerType, _, r, g, b = UnitPowerType(self.unit)
            if not r then
                local info = PowerBarColor[self.powerType]
                if info then
                    r, g, b = info.r, info.g, info.b
                else
                    r, g, b = 1, 0, 0
                end
            end
            r, g, b = color(r, g, b, 0.95, 0.85, 2)
            self:SetStatusBarColor(r, g, b, 1)
        end,
        [UnitEvent.UNIT_DISPLAYPOWER] = SELF.UpdateColor,
        [Event.PLAYER_ENTERING_WORLD] = SELF.UpdateColor,
    }
        :EventUnit 'player',

    -- PowerBar = Addon.Units.PlayerPowerBar
    --     .BOTTOM:TOP(PARENT.HealthBar, 0, 4.5)
    --     :Size(238, 8)
    --     -- .TOPLEFT:TOPLEFT(31.5, -26)
    --     -- .BOTTOMRIGHT:BOTTOMRIGHT(-31.5, 39)
    --     :EventUnit 'player'
    -- {
    --     [CfgPowerBarTexture] = function(self, value)
    --         self:SetStatusBarTexture(value)
    --     end
    -- },

    -- SecondaryPower = Addon.Units.PlayerSecondaryPower
    --     :AllPoints(PARENT)
    --     :Unit 'player'
    -- {
    --     ['.bar > .bar'] = Style {
    --         [CfgSecondaryPowerBarTexture] = function(self, value)
    --             print("SECONDARY POWER BAR", value)
    --             self:SetTexture(value)
    --         end
    --     }
    -- },

    CastBar = Addon.Units.PlayerCastBar
        .CENTER:CENTER(0, -1.5)
        :Size(238, 1.5)
        :FrameLevel(6)
        :Unit 'player',

    GCD = Addon.Units.GCD
        .CENTER:CENTER()
        :Size(238, 20)
        :FrameLevel(11),

    ArtAbove = Frame
        :AllPoints()
        :FrameLevel(5)
    {
        BorderTop = Texture
            :Texture 'Interface/AddOns/SilverUI/art/playerframe-classic-border'
            :TexCoord(0, 0.7, 0, 1)
            .TOP:TOP(0, -9)
            :Size(238, 8),

        BorderCenter = Texture
            :Texture 'Interface/AddOns/SilverUI/art/playerframe-classic-border'
            :TexCoord(0.3, 1, 0, 1)
            .CENTER:CENTER()
            :Size(238, 8),

        BorderBottom = Texture
            :Texture 'Interface/AddOns/SilverUI/art/playerframe-classic-border'
            .BOTTOM:BOTTOM()
            :Size(300, 8),

        BirbLeft = Texture
            .BOTTOM:BOTTOMLEFT(0, -6)
            :Size(120, 120)
            :Texture 'Interface/AddOns/SilverUI/art/birb.tga'
            :DrawLayer('ARTWORK', 1),

        BirbRight = Texture
            .BOTTOM:BOTTOMRIGHT(-0, -6)
            :Size(120, 120)
            :TexCoord(1, 0, 0, 1)
            :Texture 'Interface/AddOns/SilverUI/art/birb.tga'
            :DrawLayer('ARTWORK', 1),

        BirbLeftEyeGlow = Texture
            .CENTER:CENTER(PARENT.BirbLeft, 40, 2)
            :Size(20, 10)
            :Texture 'Interface/AddOns/SilverUI/art/birb-eye-glow.tga'
            :BlendMode 'ADD'
            :DrawLayer('ARTWORK', 2)
            :Hide(),

        BirbRightEyeGlow = Texture
            .CENTER:CENTER(PARENT.BirbRight, -40, 2)
            :Size(20, 10)
            :Texture 'Interface/AddOns/SilverUI/art/birb-eye-glow.tga'
            :BlendMode 'ADD'
            :DrawLayer('ARTWORK', 2)
            :Hide(),

        UpdateThreatGlow = function(self)
            if UnitAffectingCombat('player') then
                local threat = UnitThreatSituation('player')
                local r, g, b
                if threat then
                    r, g, b = GetThreatStatusColor(threat)
                else
                    r, g, b = 1, 1, 0
                end
                self.BirbLeftEyeGlow:SetVertexColor(r, g, b)
                self.BirbRightEyeGlow:SetVertexColor(r, g, b)
                self.BirbLeftEyeGlow:Show()
                self.BirbRightEyeGlow:Show()
            else
                self.BirbLeftEyeGlow:Hide()
                self.BirbRightEyeGlow:Hide()
            end
        end,
        [Event.PLAYER_REGEN_DISABLED] = SELF.UpdateThreatGlow,
        [Event.PLAYER_REGEN_ENABLED] = SELF.UpdateThreatGlow,
        [Event.UNIT_THREAT_SITUATION_UPDATE] = SELF.UpdateThreatGlow,
    },

    VehicleExit = Button { LQT.UnitEventBase }
        .TOPRIGHT:TOPRIGHT()
        :Size(32, 32)
        :RegisterForClicks('LeftButtonUp')
        :Hide()
        :EventUnit 'player'
    {
        Bg = Texture
            :AllPoints()
            :ColorTexture(0.7, 0.3, 0.3),
        UpdateShow = function(self)
            self:SetShown(CanExitVehicle())
        end,
        [UnitEvent.UNIT_ENTERED_VEHICLE] = SELF.UpdateShow,
        [UnitEvent.UNIT_EXITED_VEHICLE] = SELF.UpdateShow,
        [Script.OnClick] = function(self)
            if UnitOnTaxi("player") then
                TaxiRequestEarlyLanding();
            else
                VehicleExit();
            end
        end,
    }
}

