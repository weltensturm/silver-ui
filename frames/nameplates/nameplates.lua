---@class Addon
local Addon = select(2, ...)

Addon.Nameplates = Addon.Nameplates or {}

local LQT = Addon.LQT
local query = LQT.query
local Script = LQT.Script
local Override = LQT.Override
local Hook = LQT.Hook
local Event = LQT.Event
local UnitEvent = LQT.UnitEvent
local SELF = LQT.SELF
local PARENT = LQT.PARENT
local Frame = LQT.Frame
local FontString = LQT.FontString
local Style = LQT.Style
local Texture = LQT.Texture
local MaskTexture = LQT.MaskTexture
local StatusBar = LQT.StatusBar

local PixelAnchor = Addon.Templates.PixelAnchor
local PixelSizex2 = Addon.Templates.PixelSizex2
local PixelSize = Addon.Templates.PixelSize

local Signal = Addon.Signal
local CheckBox = Addon.CheckBox

local color = Addon.util.color

local IsRetail = WOW_PROJECT_ID == WOW_PROJECT_MAINLINE


local CfgHealthBarTexture = Signal('Interface/AddOns/SilverUI/art/bar-shaded')
local CfgHealthBarHeight = Signal(10)
local CfgHealthBarScaleWidth = Signal(1)
local CfgHealthBarScaleHealth = Signal(1)

local CfgPowerBarTexture = Signal('Interface/AddOns/SilverUI/art/bar-shaded')

---@class SilverUI.Modules.Nameplates: SilverUI.Module
local Module = Addon:Module 'Nameplates'


local BarTextureOptions = Addon.Assets.StatusBars


Module:Profiles {
    Default = {
        enabled = true,
        allCombat = true,
        EnemySolid = 'Interface/AddOns/SilverUI/art/hp-sharp-solid',
        Enemy = 'Interface/AddOns/SilverUI/art/hp-sharp',
        FriendSolid = 'Interface/AddOns/SilverUI/art/hp-round-solid',
        Friend = 'Interface/AddOns/SilverUI/art/hp-round',
        BarTexture = CfgHealthBarTexture:Get(),
        PowerBarTexture = CfgPowerBarTexture:Get(),
        scaleHealth = CfgHealthBarScaleHealth:Get(),
        scaleWidth = CfgHealthBarScaleWidth:Get(),
        height = CfgHealthBarHeight:Get(),
    }
}

function Module:OnLoad()
    if self.profile.enabled then
        CfgHealthBarTexture:Set(self.profile.BarTexture)
        CfgHealthBarTexture:Hook(function(value) self.profile.BarTexture = value end) -- TODO: calls fn instantly, danger
        CfgHealthBarScaleHealth:Set(self.profile.scaleHealth)
        CfgHealthBarScaleHealth:Hook(function(value) self.profile.scaleHealth = value end)
        CfgHealthBarScaleWidth:Set(self.profile.scaleWidth)
        CfgHealthBarScaleWidth:Hook(function(value) self.profile.scaleWidth = value end)
        CfgHealthBarHeight:Set(self.profile.height)
        CfgHealthBarHeight:Hook(function(value) self.profile.height = value end)

        CfgPowerBarTexture:Set(self.profile.PowerBarTexture)
        CfgPowerBarTexture:Hook(function(value) self.profile.PowerBarTexture = value end) -- TODO: calls fn instantly, danger

        SetCVar('nameplateOverlapV', 0.5)
        SetCVar('SoftTargetForce', 0) -- stop softenemy -> target

        hooksecurefunc(
            NamePlateDriverFrame, 'UpdateNamePlateOptions',
            function()
                -- C_CVar.SetCVar('nameplateGlobalScale', UIParent:GetScale())
                -- C_NamePlate.SetNamePlateFriendlySize(70, 20)
                -- C_NamePlate.SetNamePlateEnemySize(70, 20)
            end
        )

        if true then
            local distanceScalingNameplates = {
                namePlateMaxDistance = 41,
                namePlateMaxScaleDistance = 0,
                namePlateMinScale = 0.3,
                namePlateMinScaleDistance = -15,
                namePlateNotSelectedAlpha = 1,
            }
            for k, v in pairs(distanceScalingNameplates) do
                SetCVar(k, v)
            end
        else

        end

        Frame {
            [Event.NAME_PLATE_UNIT_ADDED] = function(self, unit)
                ---@type any
                local plate = C_NamePlate.GetNamePlateForUnit(unit)
                if (UnitNameplateShowsWidgetsOnly and UnitNameplateShowsWidgetsOnly(unit))
                    or UnitIsGameObject(unit)
                then
                    if plate.SilverUINamePlate then
                        plate.SilverUINamePlate:Hide()
                    end
                    plate.UnitFrame:Show()
                    plate.UnitFrame:SetAlpha(1)
                    plate.UnitFrame.WidgetContainer:SetScale(0.75)
                    return
                else
                    plate.UnitFrame:Hide()
                    plate.UnitFrame:SetAlpha(0)
                end
                if not plate.SilverUINamePlate then
                    Module.StyleNameplate(plate)
                end
                plate.SilverUINamePlate:Show()
                plate.SilverUINamePlate:SetEventUnit(unit)
            end,
            [Event.PLAYER_REGEN_DISABLED] = function()
                if Module.profile.allCombat then
                    SetCVar("nameplateShowAll", 1)
                end
            end,
            [Event.PLAYER_REGEN_ENABLED] = function()
                if Module.profile.allCombat then
                    SetCVar("nameplateShowAll", 0)
                end
            end,
        }
        .new()

    end
end


Module:SettingsUI {

    Frame:Size(4, 4),

    FontString
        :Font('Fonts/FRIZQT__.ttf', 16, '')
        :TextColor(1, 0.8196, 0)
        :Text 'Nameplates',

    CheckBox
        :Label 'Enable'
        :Get(function(self) return Module.profile.enabled end)
        :Set(function(self, value) Module.profile.enabled = value end),

    CheckBox
        :Label 'Toggle all plates in combat'
        :Get(function(self) return Module.profile.allCombat end)
        :Set(function(self, value) Module.profile.allCombat = value end),

    BarTextureOptions and Addon.SettingsWidgets.Dropdown
        :ButtonStyle(Style)
        :Label 'Health Bar'
        :Options(BarTextureOptions)
        :Bind(CfgHealthBarTexture),


    Addon.SettingsWidgets.Slider
        :Label 'Health Bar Height'
        :MinMaxValues(0, 50)
        :Bind(CfgHealthBarHeight),

    Addon.SettingsWidgets.Slider
        :Label 'Health Bar Width Factor'
        :MinMaxValues(0, 1)
        :Bind(CfgHealthBarScaleWidth),

    Addon.SettingsWidgets.Slider
        :Label 'Health Bar Width Modifier'
        :MinMaxValues(0, 1)
        :Bind(CfgHealthBarScaleWidth),

    Addon.SettingsWidgets.Dropdown
        :ButtonStyle(Style)
        :Label 'Power Bar'
        :Options(BarTextureOptions)
        :Bind(CfgPowerBarTexture),

    Frame -- padding
        :Size(1, 500),
}


Module.HealthBackground = StatusBar
    :MinMaxValues(0, 1)
    :Value(1)
{
    maskAspect = 4096 / 64,

    MaskLeft = MaskTexture
        .TOP:TOP()
        .BOTTOM:BOTTOM()
        -- .LEFT:LEFT()
        :Texture(
            'Interface/AddOns/SilverUI/art/nameplate-hp-rounded-mask',
            'CLAMPTOBLACKADDITIVE',
            'CLAMPTOBLACKADDITIVE'
        ),

    MaskRight = MaskTexture
        .TOP:TOP()
        .BOTTOM:BOTTOM()
        -- .RIGHT:RIGHT()
        :Texture(
            'Interface/AddOns/SilverUI/art/nameplate-hp-rounded-mask',
            'CLAMPTOBLACKADDITIVE',
            'CLAMPTOBLACKADDITIVE'
        ),

    [Override.SetStatusBarTexture] = function(self, f, tex)
        f(self, tex)
        local t = self:GetStatusBarTexture()
        t:AddMaskTexture(self.MaskLeft)
        self.MaskLeft:SetPoint('LEFT', t, 'LEFT')
        t:AddMaskTexture(self.MaskRight)
        self.MaskRight:SetPoint('RIGHT', t, 'RIGHT')
    end,

    UpdateAspect = function(self)
        local h = self:GetParent():GetHeight()
        local aspectWidth = math.max(0.01, h) * self.maskAspect
        self.MaskLeft:SetWidth(aspectWidth)
        self.MaskRight:SetWidth(aspectWidth)
        self.endcapWidth = h/2
    end,
    [Script.OnSizeChanged] = SELF.UpdateAspect,
    [Script.OnShow] = SELF.UpdateAspect,

}
    :SetStatusBarTexture('Interface/RAIDFRAME/Raid-Bar-Hp-Fill')
    :SetStatusBarColor(0.1, 0.1, 0.1, 0.7)


Module.FrameHealthWidthScaler = Frame { LQT.UnitEventBase } {

    Center = StatusBar { LQT.UnitEventBase }
        .TOP:TOP()
        .BOTTOM:BOTTOM()
        :Width(100)
        :StatusBarTexture('Interface/AddOns/SilverUI/art/full')
        :StatusBarColor(0, 0, 0, 0)
        :FillStyle(Enum.StatusBarFillStyle.Center)
        :MinMaxValues(0, 1)
        :Value(0)
    {},

    R1 = StatusBar
        .LEFT:RIGHT(PARENT.Center:GetStatusBarTexture())
        :StatusBarTexture('Interface/AddOns/SilverUI/art/full')
        :StatusBarColor(0, 0, 0, 0)
        :Size(100, 8)
        :MinMaxValues(0, 1)
        :Value(0)
    {},
    R2 = StatusBar
        .LEFT:RIGHT(PARENT.R1:GetStatusBarTexture())
        :StatusBarTexture('Interface/AddOns/SilverUI/art/full')
        :StatusBarColor(0, 0, 0, 0)
        :Size(100, 8)
        :MinMaxValues(0, 1)
        :Value(0)
    {},

    L1 = StatusBar
        .RIGHT:LEFT(PARENT.Center:GetStatusBarTexture())
        :StatusBarTexture('Interface/AddOns/SilverUI/art/full')
        :StatusBarColor(0, 0, 0, 0)
        :Size(100, 8)
        :FillStyle(Enum.StatusBarFillStyle.Reverse)
        :MinMaxValues(0, 1)
        :Value(0)
    {},
    L2 = StatusBar
        .RIGHT:LEFT(PARENT.L1:GetStatusBarTexture())
        :StatusBarTexture('Interface/AddOns/SilverUI/art/full')
        :StatusBarColor(0, 0, 0, 0)
        :Size(100, 8)
        :FillStyle(Enum.StatusBarFillStyle.Reverse)
        :MinMaxValues(0, 1)
        :Value(0)
    {},

    Sized = Frame
        .TOP:TOP()
        .BOTTOM:BOTTOM()
        .LEFT:LEFT(PARENT.L2:GetStatusBarTexture())
        .RIGHT:RIGHT(PARENT.R2:GetStatusBarTexture()),

    [Hook.SetEventUnit] = function(self, unit)
        self.unit = unit
        self:UpdatePlayerMaxHealth()
        self:UpdateUnitMaxHealth()
    end,

    UpdateUnitMaxHealth = function(self)
        local umax = UnitHealthMax(self.unit)
        self.Center:SetValue(umax)
        self.L1:SetValue(umax)
        self.L2:SetValue(umax)
        self.R1:SetValue(umax)
        self.R2:SetValue(umax)
    end,

    UpdatePlayerMaxHealth = function(self)
        local group_members = GetNumGroupMembers()
        local downscale = 2
        if group_members > 1 then
            downscale = 1.5 + group_members/2
        end

        local levelPlayer = UnitLevel('player')
        local levelUnit = UnitLevel(self.unit)
        local levelScale = math.min(math.max(levelPlayer - levelUnit, -5), 5)
        self.dbgLevelScale = levelScale
        downscale = downscale * math.pow(1.05, levelScale)
        self.dbgDowncale = downscale

        local pmax = UnitHealthMax('player') * downscale
        self.Center:SetMinMaxValues(-50, pmax)
        self.R1:SetMinMaxValues(0, pmax*10)
        self.L1:SetMinMaxValues(0, pmax*10)
        self.R2:SetMinMaxValues(0, pmax*1000)
        self.L2:SetMinMaxValues(0, pmax*1000)
    end,

    [Event.GROUP_ROSTER_UPDATE] = SELF.UpdatePlayerMaxHealth,

    [Event.UNIT_MAXHEALTH] = function(self, unit)
        if unit == 'player' then
            self:UpdatePlayerMaxHealth()
        elseif unit == self.unit then
            self:UpdateUnitMaxHealth()
        end
    end,
}


local HealthBar = Frame { LQT.UnitEventBase }
    :RoundLayoutToNearestPixel(true)
{
    SetShape = function(self, texture, valueShape, curveType)
        self.Bar:SetStatusBarTexture(texture)
        self.Loss:SetStatusBarTexture('Interface/AddOns/SilverUI/art/full')

        self.curve = C_CurveUtil.CreateCurve()
        for k, v in pairs(valueShape) do
            self.curve:AddPoint(k, v)
        end
        if curveType then
            self.curve:SetType(curveType)
        end
    end,

    [Hook.SetEventUnit] = function(self, unit)
        self.unit = unit
        self.HealthScaler:SetEventUnit(unit)
        self:Update()
        self.Bar:SetToTargetValue()
        self.Loss:SetToTargetValue()
        self:UpdateColor()
        self.BarBorder:UpdateAspect()
    end,

    Update = function(self)
        self.Bar:SetValue(
            UnitHealthPercent(self.unit, true, self.curve),
            Enum.StatusBarInterpolation.Immediate
        )
        self.Loss:SetValue(
            UnitHealthPercent(self.unit, true, self.curve),
            Enum.StatusBarInterpolation.ExponentialEaseOut
        )
    end,
    [UnitEvent.UNIT_HEALTH] = SELF.Update,

    UpdateColor = function(self)
        local r, g, b = UnitSelectionColor(self.unit)
        if not UnitIsFriend('player', self.unit) then
            local threat = UnitThreatSituation('player', self.unit) or 0
            if threat > 1 then
                r, g, b = 1, 0.15, 0.15
            end
            if UnitAffectingCombat('player') and threat <= 1 then
                g = math.max(g, 0.35)
            end
            local tapped = UnitIsTapDenied(self.unit) and 1 or 0
            r, g, b = color(
                r, g, b,
                1,
                0.75 - tapped/2 + threat/3/4,
                0.75 - tapped/4 + threat/3/4
            )
        else
            r, g, b = color(r+1/3, g+1/3, b+1/3, 1, 1, 1)
        end
        self.Bar:SetStatusBarColor(r, g, b)
    end,
    [Event.PLAYER_REGEN_DISABLED] = SELF.UpdateColor,
    [Event.PLAYER_REGEN_ENABLED] = SELF.UpdateColor,
    [UnitEvent.UNIT_FACTION] = SELF.UpdateColor,
    [UnitEvent.UNIT_THREAT_LIST_UPDATE] = SELF.UpdateColor,

    HealthScaler = Module.FrameHealthWidthScaler
        .TOP:TOP()
        .BOTTOM:BOTTOM()
        :Width(50)
    {},

    Background = Module.HealthBackground
        :AllPoints(PARENT.HealthScaler.Sized)
        :FrameLevel(1),

    Loss = StatusBar
        :MinMaxValues(0, 1)
        :AllPoints(PARENT.HealthScaler.Sized)
        :FrameLevel(2)
    {

        maskAspect = 4096 / 64,

        MaskLeft = MaskTexture
            .TOP:TOP()
            .BOTTOM:BOTTOM()
            :Texture(
                'Interface/AddOns/SilverUI/art/nameplate-hp-rounded-mask',
                'CLAMPTOBLACKADDITIVE',
                'CLAMPTOBLACKADDITIVE'
            ),

        MaskRight = MaskTexture
            .TOP:TOP()
            .BOTTOM:BOTTOM()
            :Texture(
                'Interface/AddOns/SilverUI/art/nameplate-hp-rounded-mask',
                'CLAMPTOBLACKADDITIVE',
                'CLAMPTOBLACKADDITIVE'
            ),

        [Override.SetStatusBarTexture] = function(self, f, tex)
            f(self, tex)
            local t = self:GetStatusBarTexture()
            t:AddMaskTexture(self.MaskLeft)
            self.MaskLeft:SetPoint('LEFT', t, 'LEFT')
            t:AddMaskTexture(self.MaskRight)
            self.MaskRight:SetPoint('RIGHT', t, 'RIGHT')
        end,

        UpdateAspect = function(self)
            -- local _w, h = self:GetSize()
            local h = 12
            local aspectWidth = math.max(0.01, h) * self.maskAspect
            self.MaskLeft:SetWidth(aspectWidth)
            self.MaskRight:SetWidth(aspectWidth)
            self.endcapWidth = h/2
        end,
        [Script.OnSizeChanged] = SELF.UpdateAspect,
        [Script.OnShow] = SELF.UpdateAspect,

    },

    Bar = StatusBar
        :MinMaxValues(0, 1)
        :AllPoints(PARENT.HealthScaler.Sized)
        :FrameLevel(3)
    {
        -- function(self)
        --     local sized = self:GetParent().HealthScaler.Sized
        --     self:SetPoint('LEFT', sized, 'LEFT')
        --     self:SetPoint('RIGHT', sized, 'RIGHT')
        -- end,

        maskAspect = 4096 / 64,

        MaskLeft = MaskTexture
            .TOP:TOP()
            .BOTTOM:BOTTOM()
            :Texture(
                'Interface/AddOns/SilverUI/art/nameplate-hp-rounded-mask',
                'CLAMPTOBLACKADDITIVE',
                'CLAMPTOBLACKADDITIVE'
            ),

        MaskRight = MaskTexture
            .TOP:TOP()
            .BOTTOM:BOTTOM()
            :Texture(
                'Interface/AddOns/SilverUI/art/nameplate-hp-rounded-mask',
                'CLAMPTOBLACKADDITIVE',
                'CLAMPTOBLACKADDITIVE'
            ),

        [Override.SetStatusBarTexture] = function(self, f, tex)
            f(self, tex)
            local t = self:GetStatusBarTexture()
            t:AddMaskTexture(self.MaskLeft)
            self.MaskLeft:SetPoint('LEFT', t, 'LEFT')
            t:AddMaskTexture(self.MaskRight)
            self.MaskRight:SetPoint('RIGHT', t, 'RIGHT')
        end,

        UpdateAspect = function(self)
            -- local _w, h = self:GetSize()
            local h = self:GetParent():GetHeight()
            local aspectWidth = math.max(0.01, h) * self.maskAspect
            self.MaskLeft:SetWidth(aspectWidth)
            self.MaskRight:SetWidth(aspectWidth)
            self.endcapWidth = h/2
        end,
        [Script.OnSizeChanged] = SELF.UpdateAspect,
        [Script.OnShow] = SELF.UpdateAspect,

    },

    BarBorder = StatusBar
        :AllPoints(PARENT.Bar)
        :FrameLevel(10)
    {

        maskAspect = 4096 / 64,

        BorderLeftClip = MaskTexture { PixelSize }
            .TOPLEFT:TOPLEFT(-16, 16)
            .BOTTOMLEFT:BOTTOMLEFT(-16, -16)
            .RIGHT:CENTER(0.5, 0)
            :Texture(
                'Interface/AddOns/SilverUI/art/full',
                'CLAMPTOBLACKADDITIVE',
                'CLAMPTOBLACKADDITIVE',
                'NEAREST'
            ),
        BorderLeft = Texture
            :Texture(
                'Interface/AddOns/SilverUI/art/nameplate-hp-rounded-border',
                'CLAMPTOBLACKADDITIVE',
                'CLAMPTOBLACKADDITIVE'
            )
            :AddMaskTexture(PARENT.BorderLeftClip),

        BorderRightClip = MaskTexture { PixelSize }
            .TOPRIGHT:TOPRIGHT(16, 16)
            .BOTTOMRIGHT:BOTTOMRIGHT(16, -16)
            .LEFT:CENTER(-0.5, 0)
            :Texture(
                'Interface/AddOns/SilverUI/art/full',
                'CLAMPTOBLACKADDITIVE',
                'CLAMPTOBLACKADDITIVE',
                'NEAREST'
            ),
        BorderRight = Texture
            :Texture(
                'Interface/AddOns/SilverUI/art/nameplate-hp-rounded-border',
                'CLAMPTOBLACKADDITIVE',
                'CLAMPTOBLACKADDITIVE'
            )
            :AddMaskTexture(PARENT.BorderRightClip),

        UpdateAspect = function(self)
            -- local _w, h = self:GetSize()
            local h = self:GetParent():GetHeight();
            local aspectWidth = math.max(0.01, h) * self.maskAspect
            self.BorderLeft:SetPoint('LEFT', self, 'LEFT', -h*0.25, 0)
            self.BorderLeft:SetSize(aspectWidth, h*2)
            self.BorderRight:SetSize(aspectWidth, h*2)
            self.BorderRight:SetPoint('RIGHT', self, 'RIGHT', h*0.25, 0)
            self.endcapWidth = h/2
        end,
        [Script.OnSizeChanged] = SELF.UpdateAspect,
        [Script.OnShow] = SELF.UpdateAspect,

    },

    Absorb = IsRetail and Addon.Units.Shield
        :AllPoints(PARENT.Bar)
        :FrameLevel(4),
}
    :Shape(
        'Interface/RAIDFRAME/Raid-Bar-Hp-Fill',
        {[0]=0.05, [1]=1},
        Enum.LuaCurveType.Linear
    )


Module.UnitName = Frame { LQT.UnitEventBase, PixelAnchor, PixelSizex2 } {

    [Hook.SetEventUnit] = function(self, unit)
        self.unit = unit
        self:UpdateName()
        self:UpdateColor()
    end,

    UpdateColor = function(self)
        local r, g, b = UnitSelectionColor(self.unit)
        if not UnitIsFriend('player', self.unit) then
            local threat = UnitThreatSituation('player', self.unit) or 0
            if threat > 1 then
                r, g, b = 1, 0.15, 0.15
            end
            if UnitAffectingCombat('player') and threat <= 1 then
                g = math.max(g, 0.35)
            end
            local tapped = UnitIsTapDenied(self.unit) and 1 or 0
            r, g, b = color(
                r, g, b,
                1,
                0.75 - tapped/2 + threat/3/4,
                0.75 - tapped/4 + threat/3/4
            )
        else
            r, g, b = color(r+1/3, g+1/3, b+1/3, 1, 1, 1)
        end
        self.Text:SetTextColor(r, g, b)
    end,
    [UnitEvent.UNIT_FACTION] = SELF.UpdateColor,
    [UnitEvent.UNIT_THREAT_LIST_UPDATE] = SELF.UpdateColor,

    UpdateName = function(self)
        local name = UnitName(self.unit)
        local level = UnitLevel(self.unit);
        if UnitCanAttack('player', self.unit) then
            local color = GetCreatureDifficultyColor(level);
            name = name .. string.format('|cff%02x%02x%02x %s', color.r*255, color.g*255, color.b*255, level ~= -1 and level or '?')
        else
            name = name .. string.format('|cff%02x%02x%02x %s', 1.0*255, 0.82*255, 0.0, level)
        end
        self.Text:SetText(name)
    end,
    [UnitEvent.UNIT_NAME_UPDATE] = SELF.UpdateName,

    Text = FontString
        :AllPoints()
        :Font('Fonts/FRIZQT__.ttf', 10, '')
        :TextColor(0.9, 0.9, 0.9, 1)
        :ShadowColor(0, 0, 0, 0.7)
        :ShadowOffset(1, -1)
}


Module.PowerBar = StatusBar { LQT.UnitEventBase }
    :MinMaxValues(0, 1)
{
    maskAspect = 4096 / 64,
    maskHeight = 0,

    SetMaskHeight = function(self, height)
        self.maskHeight = height
        self:UpdateAspect()
    end,

    [Override.SetHeight] = function(self, fn, height)
        fn(self, height)
        self.nonsecretHeight = height
    end,

    [Hook.SetEventUnit] = function(self, unit)
        self.unit = unit
        self:UpdateValues()
        self:UpdateColor()
    end,

    [Hook.SetStatusBarTexture] = function(self)
        local t = self:GetStatusBarTexture()
        t:AddMaskTexture(self.MaskLeft)
        self.MaskLeft:SetPoint('LEFT', t, 'LEFT')
        t:AddMaskTexture(self.MaskRight)
        self.MaskRight:SetPoint('RIGHT', t, 'RIGHT')
        self:UpdateAspect()
    end,

    MaskLeft = MaskTexture
        .BOTTOM:BOTTOM()
        :Texture 'Interface/AddOns/SilverUI/art/nameplate-hp-rounded-mask',

    MaskRight = MaskTexture
        .BOTTOM:BOTTOM()
        :Texture 'Interface/AddOns/SilverUI/art/nameplate-hp-rounded-mask',

    UpdateAspect = function(self)
        assert(self.nonsecretHeight)
        local h = self.nonsecretHeight
        local aspectWidth = math.max(0.01, h) * self.maskAspect
        self.MaskLeft:SetSize(aspectWidth, self.maskHeight)
        self.MaskRight:SetSize(aspectWidth, self.maskHeight)
        self.endcapWidth = h/2
    end,
    [Script.OnSizeChanged] = SELF.UpdateAspect,
    [Script.OnShow] = SELF.UpdateAspect,

    UpdateValues = function(self)
        self:SetValue(UnitPowerPercent(self.unit))
    end,
    [UnitEvent.UNIT_MAXPOWER] = SELF.UpdateValues,
    [UnitEvent.UNIT_POWER_FREQUENT] = SELF.UpdateValues,

    UpdateColor = function(self)
        local r, g, b, _
        self.powerType, _, r, g, b = UnitPowerType(self.unit)

        if not self.powerType then
            self:SetStatusBarColor(0, 0, 0, 1)
            return
        end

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

Module.TargetHighlight = Frame { LQT.UnitEventBase, PixelAnchor, PixelSizex2 }
    :FrameLevel(0)
    :Alpha(0.8)
{
    [Hook.SetEventUnit] = function(self, unit)
        self.unit = unit
        self:Update()
    end,

    Update = function(self)
        if UnitIsUnit(self.unit, 'target') then
            self:SetAlpha(1)
        -- elseif UnitIsUnit(self.unit, 'softenemy') then
        --    self:SetAlpha(0.85)
        -- elseif UnitIsUnit(self.unit, 'mouseover') then
        --    TODO: 'mouseover' is not cleared
        --    self:SetAlpha(0.75)
        else
            self:SetAlpha(0)
        end
    end,

    [Event.PLAYER_TARGET_CHANGED] = SELF.Update,
    [Event.PLAYER_SOFT_ENEMY_CHANGED] = SELF.Update,
    [Event.UPDATE_MOUSEOVER_UNIT] = SELF.Update,

    TargetArrow = Texture
        :AllPoints()
        :Texture 'Interface/AddOns/SilverUI/art/target-blob',

}

Module.StyleNameplate = Style {

    ['.UnitFrame'] = Style
        :Alpha(0)
        :Hide()
    {
        [Script.OnShow] = function(self) -- randomly shows up again in forever, try hiding it I guess?
            self:Hide()
            self:SetAlpha(0)
        end
    },

    --# TODO: Personal Resource Display (ClassNameplateManaBarFrame etc)

    SilverUINamePlate = Frame { Addon.Templates.PixelSizex2 }
        -- .CENTER:CENTER()
        :AllPoints()
        :IgnoreParentAlpha(true)
        -- :FlattensRenderLayers(true) -- no, unless framebuffer blending with black is fixed (text is ugly)
        -- :IsFrameBuffer(true)
    {
        -- function(self, parent)
        --     self:SetScale(UIParent:GetScale())
        --     self:SetSize(parent:GetSize())
        -- end,
        [Event.UI_SCALE_CHANGED] = function(self)
            self:SetScale(UIParent:GetScale())
        end,

        SetEventUnit = function(self, unit)
            self.unit = unit
            self:UpdateAlpha()
            for frame in query(self, '@Frame, .FbContainer > .*') do
                if frame.SetEventUnit then
                    frame:SetEventUnit(unit)
                end
            end
        end,

        UpdateAlpha = function(self)
            if UnitIsUnit(self.unit, 'target') then
                self:SetAlpha(1)
            else
                self:SetAlpha(0.9)
            end
        end,
        [Event.PLAYER_TARGET_CHANGED] = SELF.UpdateAlpha,

        -- Background = Texture
        --     :AllPoints(PARENT)
        --     :ColorTexture(1, 0, 0, 0),

        -- HealthDiamond = Addon.Templates.FrameHealthDiamond {},

        FbContainer = Frame
            :AllPoints()
            :FlattensRenderLayers(true)
            :IsFrameBuffer(true)
            :FrameLevel(0)
            :Alpha(0)
        {
            [Script.OnUpdate] = function(self)
                self:SetAlpha(self:GetParent():GetEffectiveAlpha())
            end,
            [Script.OnShow] = function(self)
                --- HealthScaler bars need 1 frame to update their width, so we hide until then
                self:SetAlpha(0)
            end,

            -- HealthBackground = Addon.Templates.BarShaped
            --     :AllPoints(PARENT.Health)
            --     :Texture 'Interface/RAIDFRAME/Raid-Bar-Hp-Fill'
            --     :Value(1, 1)
            --     :FrameLevel(0)
            --     :Hide()
            -- {
            --     ['.Bar'] = Style
            --         :VertexColor(0.1, 0.1, 0.1, 0.7)
            -- },

            -- Background = HealthBackground:AllPoints(PARENT.Health),

            -- HealthLoss = Addon.Templates.HealthLoss
            --     :AllPoints(PARENT.Health)
            --     :FrameLevel(1),

            Health = HealthBar
                .TOP:CENTER()
                :Size(150, 8)
                :FrameLevel(2)
            {
                [CfgHealthBarTexture] = function(self, value)
                    self:SetShape(
                        value,
                        {[0]=0.01, [1]=1},
                        Enum.LuaCurveType.Linear
                    )
                end,
                [CfgHealthBarScaleWidth] = function(self, value)
                    self.scaleWidth = value
                end,
                [CfgHealthBarScaleHealth] = function(self, value)
                    self.scaleHealth = value
                end,
                [CfgHealthBarHeight] = function(self, value)
                    self:SetHeight(value)
                end,
            },
            Target = Module.TargetHighlight
                .BOTTOMLEFT:TOPLEFT(PARENT.Health.Bar, 2, 0)
                .BOTTOMRIGHT:TOPRIGHT(PARENT.Health.Bar, -2, 0)
            {
                [CfgHealthBarHeight] = function(self, value)
                    self:SetHeight(28)
                end,
            },

            Power = Module.PowerBar
                :RoundLayoutToNearestPixel(true)
                :AllPoints(PARENT.Health.Bar)
                :Height(8) -- for nonsecretHeight, same as health bar height
                :MaskHeight(3)
                :FrameLevel(5)
            {
                [CfgPowerBarTexture] = function(self, value)
                    self:SetStatusBarTexture(value)
                end,
            }
        },


        -- Health = Addon.Nameplates.FrameHealthDiamond,

        Name = Module.UnitName
            .BOTTOM:TOP(PARENT.FbContainer.Health, 0, 4)
            :Size(300, 10)
            -- :Hide()
        {
            [Hook.UpdateColor] = function(self)
                if UnitIsUnit(self.unit, 'target') then
                    self.Text:SetTextColor(1, 1, 1)
                    self.Text:SetAlpha(1)
                elseif UnitIsUnit(self.unit, 'softenemy') then
                    self.Text:SetTextColor(1, 1, 1)
                    self.Text:SetAlpha(1)
                else
                    self.Text:SetAlpha(0.4)
                end
            end,
            [Event.PLAYER_TARGET_CHANGED] = SELF.UpdateColor,
            [Event.PLAYER_SOFT_ENEMY_CHANGED] = SELF.UpdateColor,
        },

        -- HealthText = Addon.Templates.HealthTextScaled
        --     .TOP:BOTTOM(PARENT.Name)
        --     :Size(2, 2),

        Auras = Addon.Nameplates.Auras
            .TOP:BOTTOM(PARENT.FbContainer.Health, 0, -2)
            :Size(200, 60)
            :FrameLevel(3),

        CastBar = Addon.Templates.CastSparkOnly
            :AllPoints(PARENT.FbContainer.Health.Bar)
            :FrameLevel(5),

        -- Bg = Texture
        --     :ColorTexture(0, 0, 0, 0.5)
        --     :AllPoints()

    }

}
