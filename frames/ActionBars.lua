---@class Addon
local Addon = select(2, ...)

local LQT = Addon.LQT
local query = LQT.query
local Script = LQT.Script
local Event = LQT.Event
local Hook = LQT.Hook
local SELF = LQT.SELF
local PARENT = LQT.PARENT
local Style = LQT.Style
local Frame = LQT.Frame
local Texture = LQT.Texture
local MaskTexture = LQT.MaskTexture
local FontString = LQT.FontString
local AnimationGroup = LQT.AnimationGroup
local Animation = LQT.Animation
local Dropdown = LQT.Dropdown
local Cooldown = LQT.Cooldown

local CheckBox = Addon.SettingsWidgets.CheckBox

local IsSpellOverlayed = IsSpellOverlayed or function() end
-- local IsRetail = WOW_PROJECT_ID == WOW_PROJECT_MAINLINE
local IsRetail = true

---@class SilverUI.Modules.ActionBars: SilverUI.Module
local Module = Addon:Module 'Action Bars'
Module.Skins = {}

local Signal = Addon.Signal
local CfgActionBarSkin = Signal('Modern')


Module:Profiles {
    Default = {
        enabled = true,
        fadeOffCD = false,
        skin = 'Classic',
    },
}

function Module:OnLoad()
    if self.profile.enabled then

        local BlizzardHider = Frame:Hide() {
            function(self)
                for _, frame in pairs {
                    MainMenuBar,
                    MainActionBar,
                    MultiBarBottomRight,
                    MultiBarBottomLeft,
                    not IsRetail and MultiBarRight,
                    MultiBar5,
                } do
                    if frame then
                        frame:SetParent(self)
                        frame:UnregisterAllEvents()
                        if frame.actionButtons then
                            for _, button in pairs(frame.actionButtons) do
                                button:UnregisterAllEvents()
                                button:Hide()
                            end
                        end
                    end
                end
            end,
        }
        BlizzardHider.new()

        Module.GlobalFadeSystem.new()

        if not self.Skins[self.profile.skin] then
            error('unknown action bar skin ' .. tostring(self.profile.skin))
            self.profile.skin = 'Modern'
        end
        self.Skins[self.profile.skin]()

        local BottomScreenShadow = Frame
            :AllPoints()
            :FrameStrata 'BACKGROUND'
        {
            Shadow = Texture
                :Texture 'Interface/Common/ShadowOverlay-Bottom'
                :Height(100)
                .BOTTOMLEFT:BOTTOMLEFT(0, -1)
                .BOTTOMRIGHT:BOTTOMRIGHT(0, -1)
        }
        BottomScreenShadow.new()

        CfgActionBarSkin:Set(Module.profile.skin)
        CfgActionBarSkin:Hook(function(value) Module.profile.skin = value end)
    end
end

Module:SettingsUI {

    Frame:Size(4, 4),

    FontString
        :Font('Fonts/FRIZQT__.ttf', 16, '')
        :TextColor(1, 0.8196, 0)
        :Text 'Action Bars',

    CheckBox
        :Label 'Enable'
        :Get(function(self) return Module.profile.enabled end)
        :Set(function(self, value) Module.profile.enabled = value end),

    CheckBox
        :Label 'Fade/Hide off cooldown'
        :Get(function(self) return Module.profile.fadeOffCD end)
        :Set(function(self, value) Module.profile.fadeOffCD = value end),

    Addon.SettingsWidgets.Dropdown
        :Label 'Style'
        :ButtonStyle(Style)
        :Options {
            { 'Classic', 'Classic' },
            { 'Modern', 'Modern' },
        }
        :Bind(CfgActionBarSkin),

}

-- values do nothing, this is just for getting a secure event on bar change
local BAR_1_ACTION_PAGE = [[
    [overridebar][possessbar]18;
    [shapeshift]17;
    [vehicleui]16;
    [bar:2]2;
    [bar:3]3;
    [bar:4]4;
    [bar:5]5;
    [bar:6]6;
    [bonusbar:1]7;
    [bonusbar:2]8;
    [bonusbar:3]9;
    [bonusbar:4]10;
    [bonusbar:5]11;
    1;
]]


local ActionBarButtonBase = Style
    .basewidget(function(parent, globalName, ...)
        local frame = CreateFrame('Button', globalName, parent, 'SecureActionButtonTemplate, SecureHandlerStateTemplate')
        return frame
    end)
    :RegisterForDrag('LeftButton', 'RightButton')
    :Attribute('type', not IsRetail and 'action')
    :Attribute("typerelease", IsRetail and "action")
	:Attribute("flyoutDirection", 'UP')
{

    function(self)
        if IsRetail then
            self:RegisterForClicks('AnyUp', 'AnyDown')
        else
            self:RegisterForClicks('AnyUp')
        end
        self:SetAttribute(
            '_onstate-bar-action-page',
            [[
                local actionpage = self:GetAttribute('actionpage')

                if actionpage == 1 then
                    local actionpage =
                        HasVehicleActionBar() and GetVehicleBarIndex()
                        or HasOverrideActionBar() and GetOverrideBarIndex()
                        or HasTempShapeshiftActionBar() and GetTempShapeshiftBarIndex()
                        or HasBonusActionBar() and GetActionBarPage() == 1 and GetBonusBarIndex()
                        or GetActionBarPage()

                    local index = self:GetAttribute('index')
                    local num_buttons = self:GetAttribute('NUM_ACTIONBAR_BUTTONS')
                    self:SetAttribute('action', (actionpage-1)*num_buttons+index)
                end
            ]]
        )
        RegisterStateDriver(self, 'bar-action-page', BAR_1_ACTION_PAGE)

        self:WrapScript(
            self,
            'OnDragStart',
            [[
                if not IsModifiedClick("PICKUPACTION") then return end
                return 'action', self:GetAttribute('action')
            ]]
        )

        self:WrapScript(
            self,
            'OnReceiveDrag',
            [[
                if self:GetAttribute('action') then
                    return 'action', self:GetAttribute('action')
                else
                    return 'clear'
                end
            ]]
        )

        if IsRetail then
            hooksecurefunc('TryUseActionButton', function(button, state)
                if self.action == button.action then
                    self:UpdatePushed(state)
                end
            end)
        else
            hooksecurefunc('ActionButtonDown', function(id)
                local button = GetActionButtonForID(id)
                if button.action == self.action then
                    self:UpdatePushed(true)
                end
            end)
            hooksecurefunc('ActionButtonUp', function(id)
                local button = GetActionButtonForID(id)
                if button.action == self.action then
                    self:UpdatePushed(false)
                end
            end)
            hooksecurefunc('MultiActionButtonDown', function(bar, id)
                local button = _G[bar .. 'Button' .. id]
                if button.action == self.action then
                    self:UpdatePushed(true)
                end
            end)
            hooksecurefunc('MultiActionButtonUp', function(bar, id)
                local button = _G[bar .. 'Button' .. id]
                if button.action == self.action then
                    self:UpdatePushed(false)
                end
            end)
        end
    end,

    UpdateFlyout = function(self) end,

    UpdatePushed = function(pushed) end,

    UpdateAction = function() end,

    [Script.OnAttributeChanged] = function(self, name, value)
        if name == 'action' and value ~= self.action then
            self.action = value
            self:UpdateAction()
        end
    end,

    Bind = function(self, actionpage, index)
        self.actionpage = actionpage
        self.index = index
        self.keybindBase = self.actionpage == 1 and 'ACTIONBUTTON'
                        or self.actionpage > 11 and ('MULTIACTIONBAR' .. self.actionpage-8 .. 'BUTTON') -- uhhh
                                                 or ('MULTIACTIONBAR' .. 7-self.actionpage .. 'BUTTON') -- ehhh
        self:SetAttribute('actionpage', self.actionpage)
        self:SetAttribute('index', self.index)
        self:SetAttribute('NUM_ACTIONBAR_BUTTONS', NUM_ACTIONBAR_BUTTONS)
        self:SetAttribute('action', self:ActionPageToAction(self.actionpage, self.index))
    end,

    ActionPageToAction = function(self, actionpage, index)
        if actionpage == 1 then
            actionpage =
                HasVehicleActionBar() and GetVehicleBarIndex()
                or HasOverrideActionBar() and GetOverrideBarIndex()
                or HasTempShapeshiftActionBar() and GetTempShapeshiftBarIndex()
                or HasBonusActionBar() and GetActionBarPage() == 1 and GetBonusBarIndex()
                or GetActionBarPage()
        end
        return (actionpage-1)*NUM_ACTIONBAR_BUTTONS + index
    end,

    [Script.OnEnter] = function(self)
        if GameTooltip:IsForbidden() then return end
        if self:GetLeft() > UIParent:GetWidth()/2 then
            GameTooltip:SetOwner(self, "ANCHOR_LEFT");
        else
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
        end
        GameTooltip:SetAction(self.action)
        GameTooltip:Show()
    end,

    [Script.OnLeave] = function(self)
        if GameTooltip:IsForbidden() then return end
        GameTooltip:Hide()
    end,

}


local ActionBarButton = ActionBarButtonBase
    --[[
        :FlattensRenderLayers(true)
        :IsFrameBuffer(true)
        -- crashes in Waterworks delve
    ]]
{
    [Event.PLAYER_ENTERING_WORLD] = SELF.UpdateAction,
    [Event.ACTIONBAR_SLOT_CHANGED] = function(self, slot)
        if slot == self.action then
            self:UpdateAction()
        end
    end,

    bg = Texture
        .CENTER:CENTER()
        :DrawLayer 'BACKGROUND'
        :Texture 'Interface/AddOns/SilverUI/art/actionbar-bg',

    icon = Texture
        .CENTER:CENTER()
        :DrawLayer('BACKGROUND', 1)
        :ColorTexture(0, 0, 0, 0.7)
        :TexCoord(0.05, 0.95, 0.05, 0.95)
        :AddMaskTexture(PARENT.iconMask),
    iconMask = MaskTexture
        .CENTER:CENTER()
        :Texture 'Interface/AddOns/SilverUI/art/actionbar-iconmask',
    UpdateTexture = function(self)
        local type, id, _ = GetActionInfo(self.action)
        self.actionType = type
        self.actionID = id
        self.icon:SetTexture(GetActionTexture(self.action))
        local known = 1
        if type == 'spell' and id and id ~= 0 then
            known = (type ~= 'spell' or id and IsSpellKnownOrOverridesKnown(id)) and 1 or 0
        end
        self.icon:SetVertexColor(1, known, known)
    end,
    [Event.SPELL_UPDATE_ICON] = SELF.UpdateTexture,
    [Event.SPELLS_CHANGED] = SELF.UpdateTexture,
    [Hook.UpdateAction] = SELF.UpdateTexture,
    [Script.OnSizeChanged] = function(self, w, h)
        local size = max(w, h)
        self.icon:SetSize(size, size)
        -- self.icon:SetPoint('CENTER', self, 'CENTER', 0, -abs(w - h)/4)
        self.bg:SetSize(size, size)
        self.iconMask:SetSize(size, size)
    end,

    -- border = Texture
    --     :AllPoints(PARENT)
    --     :Texture 'Interface/AddOns/SilverUI/art/actionbutton-shadow',

    unusable = Texture
        :AllPoints()
        :ColorTexture(1, 0, 0, 0.2)
        :DrawLayer 'OVERLAY'
        :Hide(),
    UpdateUsable = function(self)
        if not self.action then return end
        local _, id, _ = GetActionInfo(self.action)
        if not id or id == 0 then
            self.unusable:Hide()
            return
        end
        local isUsable, notEnoughMana = IsUsableAction(self.action);
        self.unusable:SetShown(not isUsable and not notEnoughMana)
    end,
    [Event.ACTIONBAR_UPDATE_USABLE] = SELF.UpdateUsable,
    [Hook.UpdateAction] = SELF.UpdateUsable,

    pushed = Texture
        :AllPoints(PARENT.icon)
        :Texture 'Interface/AddOns/SilverUI/art/ring'
        :Hide(),
    [Hook.UpdatePushed] = function(self, pushed)
        self.pushed:SetShown(pushed)
    end,
    [Script.OnClick] = function(self, button, down)
        self.pushed:SetShown(down)
    end,
    [Script.OnDragStart] = function(self)
        self.pushed:Hide()
    end,

    active = Texture
        :AllPoints(PARENT)
        :ColorTexture(1, 1, 0, 0.2)
        :DrawLayer 'OVERLAY'
        :Hide(),
    UpdateActive = function(self)
        local active = self.pushed or IsAutoRepeatAction(self.action)
        self.active:SetShown(active)
    end,
    -- [Event.START_AUTOREPEAT_SPELL] = SELF.UpdateActive,
    -- [Event.STOP_AUTOREPEAT_SPELL] = SELF.UpdateActive,

}


local Binding = Style {

    rangeTimer = 0,
    hotkey = FontString
        .BOTTOMLEFT:BOTTOMLEFT(1, 1)
        -- :Font('Fonts/FRIZQT__.ttf', 12, '')
        :Font('Interface/AddOns/SilverUI/Fonts/iosevka-regular.ttf', 11, 'OUTLINE')
        -- :Font('Fonts/ARIALN.TTF', 11, '')
        :JustifyV 'BOTTOM'
        :Alpha(0.9),
    UpdateBinding = function(self)
        local text = ''
        for _, v in pairs({ GetBindingKey(self.keybindBase .. self.index) }) do

            local gamepadIcon = InputIconTextureSetUtility
                .GetActiveInputIconButtonTextures(v)

            if gamepadIcon then
                local variant = gamepadIcon[1 --[[InputIconTextureState.Normal]]]
                text = text .. CreateAtlasMarkup(variant, 24, 24, 0, -10)
            else
                text = text .. v
                    :gsub('SHIFT%-', '|cff999999s-|cffffffff')
                    :gsub('CTRL%-', '|cff999999c-|cffffffff')
                    :gsub('ALT%-', '|cff999999a-|cffffffff')
                    :gsub('NUMPAD', 'NUM')
                    :gsub('DIVIDE', '/')
                    :gsub('MULTIPLY', '*')
                    :gsub('ENTER', '↵')
                    :gsub('BACKSPACE', 'BS')
                    :gsub('CLEAR', 'CL')
                    :gsub('DELETE', '␡')
                    :gsub('END', '>>')
                    :gsub('HOME', '<<')
                    :gsub('INSERT', 'Ins')
                    :gsub('MOUSEWHEELDOWN', 'WD')
                    :gsub('MOUSEWHEELUP', 'WU')
                    :gsub('NUMLOCK', 'NL')
                    :gsub('PAGEDOWN', 'PD')
                    :gsub('PAGEUP', 'PU')
                    :gsub('SCROLLLOCK', 'SL')
                    :gsub('SPACE', '␣')
                    :gsub('TAB', 'Tab')
            end
        end
        self.hotkey:SetText(text)
    end,
    [Event.UPDATE_BINDINGS] = SELF.UpdateBinding,
    UpdateRange = function(self)
        local inRange = IsActionInRange(self.action)
        if inRange or inRange == nil then
            self.hotkey:SetVertexColor(ACTIONBAR_HOTKEY_FONT_COLOR:GetRGB())
        else
            self.hotkey:SetVertexColor(RED_FONT_COLOR:GetRGB())
        end
    end,
    [Script.OnUpdate] = function(self, dt)
        if self.rangeTimer - dt < 0 then
            self.rangeTimer = self.rangeTimer + 0.2
            self:UpdateRange()
        else
            self.rangeTimer = self.rangeTimer - dt
        end
    end,
    [Hook.UpdateAction] = SELF.UpdateBinding,

}


local Charges = Style {

    charges = FontString
        .TOPRIGHT:TOPRIGHT(-1, -1)
        -- :Font('Fonts/FRIZQT__.ttf', 12, '')
        :Font('Interface/AddOns/SilverUI/Fonts/iosevka-regular.ttf', 11, 'OUTLINE')
        -- :Font('Fonts/ARIALN.TTF', 11, '')
        :Alpha(0.9),
    UpdateCharges = function(self)
        self.charges:SetText(C_ActionBar.GetActionDisplayCount(self.action))
    end,
    [Event.SPELL_UPDATE_CHARGES] = SELF.UpdateCharges,
    [Hook.UpdateAction] = SELF.UpdateCharges,
}


local Hover = Style {

    hover = Texture
        :AllPoints(PARENT.icon)
        :Texture 'Interface/AddOns/SilverUI/art/ring'
        :SetVertexColor(0.5, 0.5, 0.5, 0.3)
        :Hide(),
    [Script.OnEnter] = function(self)
        self.hover:Show()
    end,
    [Script.OnLeave] = function(self)
        self.hover:Hide()
    end,

}


local Proc = Style {
    proc = false,
    procMask = MaskTexture
        .TOPLEFT:TOPLEFT(-6, 6)
        .BOTTOMRIGHT:BOTTOMRIGHT(6, -6)
        :Texture 'Interface/AddOns/SilverUI/art/proc-1'
    {
        anim = AnimationGroup {
            rotate = Animation.Rotation
                :Duration(360)
                :Radians(-math.pi*60)
        }
    },
    procTexture = Texture
        .TOPLEFT:TOPLEFT(-6, 6)
        .BOTTOMRIGHT:BOTTOMRIGHT(6, -6)
        :Texture 'Interface/AddOns/SilverUI/art/proc-1'
        :AddMaskTexture(PARENT.procMask)
        :VertexColor(1, 1, 1, 1)
        :Hide()
    {
        anim = AnimationGroup {
            rotate = Animation.Rotation
                :Duration(120)
                :Radians(math.pi*60)
        }
    },
    procTexture2 = Texture
        .TOPLEFT:TOPLEFT(-6, 6)
        .BOTTOMRIGHT:BOTTOMRIGHT(6, -6)
        :Texture 'Interface/AddOns/SilverUI/art/proc-2'
        :AddMaskTexture(PARENT.procMask)
        :VertexColor(1, 1, 1, 0.2)
        :BlendMode 'ADD'
        :Hide()
    {
        anim = AnimationGroup {
            rotate = Animation.Rotation
                :Duration(160)
                :Radians(math.pi*60)
        }
    },
    StartProc = function(self)
        self.procTexture.anim:Restart()
        self.procTexture2.anim:Restart()
        self.procMask.anim:Restart()
        self.proc = true
        self.procTexture:Show()
        self.procTexture2:Show()
    end,
    EndProc = function(self)
        self.proc = false
        self.procTexture:Hide()
        self.procTexture2:Hide()
    end,
    [Event.SPELL_ACTIVATION_OVERLAY_GLOW_SHOW] = function(self, spell)
        local _, id, _ = GetActionInfo(self.action)
        if spell == id then
            self:StartProc()
        end
    end,
    [Event.SPELL_ACTIVATION_OVERLAY_GLOW_HIDE] = function(self, spell)
        local _, id, _ = GetActionInfo(self.action)
        if spell == id then
            self:EndProc()
        end
    end,
    [Hook.UpdateAction] = function(self)
        local type, spell, _ = GetActionInfo(self.action)
        if type == 'spell' and spell and IsSpellOverlayed(spell) then
            self:StartProc()
        else
            self:EndProc()
        end
    end,
}


local GlobalFade = 0
local GlobalFadeProgress = 0
local GlobalFadeTarget = 0
local GlobalFadeButton = false
local GlobalFadeGrid = false

Module.GlobalFadeSystem = Frame {
    [Script.OnUpdate] = function(self, dt)
        if GlobalFadeProgress ~= GlobalFadeTarget then
            local sign = GlobalFadeProgress >= GlobalFadeTarget and -1 or 1
            GlobalFadeProgress = math.min(1, math.max(0, GlobalFadeProgress + sign * dt*5))
            GlobalFade = math.sqrt(GlobalFadeProgress)
        end
    end,
    [Event.ACTIONBAR_SHOWGRID] = function()
        GlobalFadeGrid = true
        GlobalFadeTarget = (GlobalFadeButton or GlobalFadeGrid) and 1 or 0
    end,
    [Event.ACTIONBAR_HIDEGRID] = function()
        GlobalFadeGrid = false
        GlobalFadeTarget = (GlobalFadeButton or GlobalFadeGrid) and 1 or 0
    end,
}


local Fade = Style {
    anim = 0,
    animTarget = 1,
    animProgress = 0,
    fadeHalf = 0,
    animCooldownEnd = 0,
    nextPeriodicCheck = 0,
    
    UpdateFade = function(self)
        if not self.action then return end

        local cooldown = C_ActionBar.GetActionCooldown(self.action)
        local charges = C_ActionBar.GetActionCharges(self.action)
        local _, notEnoughPower = C_ActionBar.IsUsableAction(self.action)

        local onCooldown =
            cooldown.isActive
            and not cooldown.isOnGCD

        local partiallyRecharging =
            charges.isActive
            and not onCooldown

        if Module.profile.fadeOffCD then
            self.animTarget =
                (self.proc or onCooldown) and 1
                or partiallyRecharging and 0.75
                or notEnoughPower and 0.5
                or 0
        else
            self.animTarget =
                not self.proc and (onCooldown or notEnoughPower) and 0.5
                or 1
        end

        self.fadeHalf = not onCooldown and partiallyRecharging and 0.5 or 1
    end,
    [Event.SPELL_UPDATE_COOLDOWN] = SELF.UpdateFade,
    [Event.SPELL_UPDATE_CHARGES] = SELF.UpdateFade,
    [Event.ACTIONBAR_UPDATE_USABLE] = SELF.UpdateFade,
    [Event.ACTIONBAR_SLOT_CHANGED] = function(self, slot)
        if slot == self.action then
            self:UpdateFade()
        end
    end,
    [Script.OnUpdate] = function(self, dt)
       
        if self.animProgress ~= self.animTarget then
            local sign = self.animProgress >= self.animTarget and -1 or 1
            local new = math.max(sign > 0 and 0 or self.animTarget,
                                 math.min(sign > 0 and self.animTarget or 1,
                                          self.animProgress + sign * dt*5))
            self.animProgress = new
            self.anim = math.sqrt(self.animProgress)
        end
        self:SetAlpha(math.max(self.anim, self.fadeHalf, GlobalFade))
        -- local active = math.max(self.anim, self.fadeHalf, GlobalFade)
        -- self.icon:SetDesaturation(1 - active)
        -- self.icon:SetVertexColor(active*0.5 + 0.5, active*0.5 + 0.5, active*0.5 + 0.5, 1)
        -- self:SetAlpha(0.75 + active*0.25)
        if self.nextPeriodicCheck <= GetTime() and self.animTarget > 0 then
            self:UpdateFade()
            self.nextPeriodicCheck = GetTime() + 0.1
        end
        -- self.icon:SetAlpha(math.max(self.anim, self.fadeHalf, GlobalFade))
    end,
    [Script.OnEnter] = function(self)
        GlobalFadeButton = true
        GlobalFadeTarget = (GlobalFadeButton or GlobalFadeGrid) and 1 or 0
    end,
    [Script.OnLeave] = function(self)
        GlobalFadeButton = false
        GlobalFadeTarget = (GlobalFadeButton or GlobalFadeGrid) and 1 or 0
    end,
    [Hook.UpdateAction] = SELF.UpdateFade,
}


function ActionMatchesSpell(action, spellID, baseSpellID)
    if not action then return end

    local actionType, id, subType = GetActionInfo(action)

    local actionSpellID

    if actionType == "item" then
        actionSpellID = C_ActionBar.GetSpell(action)
    elseif actionType == "spell" then
        actionSpellID = id
    elseif actionType == "macro" and subType == "spell" then
        actionSpellID = id
    end

    return actionSpellID == spellID or actionSpellID == baseSpellID
end


local SlideDown = Style {

    SlideArtAnchor = Frame
        .CENTER:CENTER(),

    slideDownAnim = 0,
    slideDownAnimTarget = 1,
    slideDownAnimProgress = 0,
    slideDownFadeHalf = 0,
    slideDownProc = false,

    nextPeriodicCheck = 0,

    UpdateSlideDown = function(self)
        if not self.action then return end

        local cooldown = C_ActionBar.GetActionCooldown(self.action)
        local charges = C_ActionBar.GetActionCharges(self.action)
        local _, notEnoughPower = C_ActionBar.IsUsableAction(self.action)

        local onCooldown =
            cooldown.isActive
            and not cooldown.isOnGCD

        local partiallyRecharging =
            charges.isActive
            and not onCooldown

        if Module.profile.fadeOffCD then
            self.slideDownAnimTarget =
                (self.slideDownProc or onCooldown) and 1
                or partiallyRecharging and 0.75
                or notEnoughPower and 0.5
                or 0
        else
            self.slideDownAnimTarget = 1
        end
    end,
    [Event.SPELL_UPDATE_COOLDOWN] = function(self, spellID, baseSpellID, spellCategory,
                                             startRecoveryCategory, itemID)
        if ActionMatchesSpell(self.action, spellID, baseSpellID) then
            self:UpdateSlideDown()
        end
    end,
    [Event.SPELL_UPDATE_CHARGES] = SELF.UpdateSlideDown,
    [Event.ACTIONBAR_UPDATE_USABLE] = SELF.UpdateSlideDown,
    [Event.ACTIONBAR_SLOT_CHANGED] = function(self, slot)
        if slot == self.action then
            self:UpdateSlideDown()
        end
    end,
    [Event.SPELL_ACTIVATION_OVERLAY_GLOW_SHOW] = function(self, spell)
        local _, id, _ = GetActionInfo(self.action)
        if spell == id then
            self.slideDownProc = true
            self:UpdateSlideDown()
        end
    end,
    [Event.SPELL_ACTIVATION_OVERLAY_GLOW_HIDE] = function(self, spell)
        local _, id, _ = GetActionInfo(self.action)
        if spell == id then
            self.slideDownProc = false
            self:UpdateSlideDown()
        end
    end,

    [Script.OnUpdate] = function(self, dt)
        if self.nextPeriodicCheck <= GetTime() and self.slideDownAnimTarget > 0 then
            self.nextPeriodicCheck = GetTime() + 0.1
            self:UpdateSlideDown()
        end

        if self.slideDownAnimProgress ~= self.slideDownAnimTarget then
            local sign = self.slideDownAnimProgress >= self.slideDownAnimTarget and -1 or 1
            local new = math.max(sign > 0 and 0 or self.slideDownAnimTarget,
                                 math.min(sign > 0 and self.slideDownAnimTarget or 1,
                                          self.slideDownAnimProgress + sign * dt*5))
            self.slideDownAnimProgress = new
            self.slideDownAnim = math.sqrt(self.slideDownAnimProgress)
        end
        local moveBy = self:GetHeight() * 1.2
        self.SlideArtAnchor:SetPoint(
            'CENTER',
            self,
            'CENTER',
            0.25,
            -moveBy
            + math.max(self.slideDownAnim, self.slideDownFadeHalf, GlobalFade) * moveBy + 0.5
        )
        -- self:SetAlpha(math.max(self.anim, self.fadeHalf, GlobalFade))
        -- local active = math.max(self.anim, self.fadeHalf, GlobalFade)
        -- self.icon:SetDesaturation(1 - active)
        -- self.icon:SetVertexColor(active*0.5 + 0.5, active*0.5 + 0.5, active*0.5 + 0.5, 1)
        -- self:SetAlpha(0.75 + active*0.25)
        -- self.icon:SetAlpha(math.max(self.anim, self.fadeHalf, GlobalFade))
    end,
    [Script.OnEnter] = function(self)
        GlobalFadeButton = true
        GlobalFadeTarget = (GlobalFadeButton or GlobalFadeGrid) and 1 or 0
    end,
    [Script.OnLeave] = function(self)
        GlobalFadeButton = false
        GlobalFadeTarget = (GlobalFadeButton or GlobalFadeGrid) and 1 or 0
    end,
    [Hook.UpdateAction] = SELF.UpdateSlideDown,
    [Script.OnSizeChanged] = function(self, w, h)
        self.SlideArtAnchor:SetSize(w-5, h-5)
    end,
}


local GreyoutNoPower = Style {
    UpdateGreyout = function(self)
        local isUsable, notEnoughPower = IsUsableAction(self.action);
        self.icon:SetDesaturated(notEnoughPower)
    end,
    [Event.ACTIONBAR_UPDATE_USABLE] = SELF.UpdateGreyout,
    [Event.PLAYER_ENTERING_WORLD] = SELF.UpdateGreyout,
    [Hook.UpdateAction] = SELF.UpdateGreyout
}



local ButtonCooldown = Cooldown
    -- :SnapToPixelGrid(false)
    -- :TexelSnappingBias(0)
    :DrawEdge(true)
    :EdgeTexture 'Interface/AddOns/SilverUI/art/edge-light'
    -- :HideCountdownNumbers(true)
    :SwipeColor(1, 1, 1, 0)
    -- :DrawLayer 'OVERLAY'
    :Hide()
{
    function(self)
        local text = self:GetCountdownFontString()
        text:SetFontHeight(14)
    end,
    SetClock = function(self, remaining, scale)
        self.Animation.Rotation:SetRadians(math.pi*2 * remaining/scale)
        self.Animation.Rotation:SetDuration(remaining)
        self.Animation:Restart(true)
        self:Show()
    end,
    Animation = AnimationGroup {
        Rotation = Animation.Rotation
    },
}


local ClockCooldown = Style {
    clockCooldownEnd = 0,
    UpdateCooldown = function(self, spellId)
        local cd = C_ActionBar.GetActionCooldown(self.action)
        -- self.clockCooldownEnd = start + duration
        if not cd.isOnGCD then
            local duration = C_ActionBar.GetActionCooldownDuration(self.action)
            self.CooldownSeconds:SetCooldownFromDurationObject(duration)
            -- self.CooldownMinutes:SetCooldownFromDurationObject(duration)
        end
        for _, v in pairs(self.CooldownCharges) do
            v:Hide()
        end

        -- TODO:
        -- local currentCharges, maxCharges, cooldownStart, cooldownDuration, _ = GetActionCharges(self.action)
        -- local count = maxCharges-currentCharges
        -- for i=1, count do
        --     if currentCharges == 0 then i = i + 1 end
        --     if i > maxCharges then break end
        --     local remaining = cooldownStart - GetTime() + cooldownDuration*i
        --     if not self.CooldownCharges[i] then
        --         self.CooldownCharges[i] = ButtonCooldown
        --             .TOPLEFT:TOPLEFT(-1.2, 1.2)
        --             .BOTTOMRIGHT:BOTTOMRIGHT(1.2, -1.2)
        --             .new(self)
        --     end
        --     self.CooldownCharges[i]:SetClock(remaining, 60)
        -- end
    end,
    [Event.SPELL_UPDATE_COOLDOWN] = function(self, spellID, baseSpellID, _, _, _)
        if ActionMatchesSpell(self.action, spellID, baseSpellID) then
            self:UpdateCooldown()
        end
    end,
    [Hook.UpdateAction] = SELF.UpdateCooldown,
    -- [Script.OnUpdate] = function(self)
    --     if self.clockCooldownEnd <= GetTime() and self.CooldownSeconds:IsShown() then
    --         self:UpdateCooldown()
    --     end
    -- end,

    CooldownSeconds = ButtonCooldown
        :EdgeTexture 'Interface/AddOns/SilverUI/art/edge'
        .TOPLEFT:TOPLEFT(-1.2, 1.2)
        .BOTTOMRIGHT:BOTTOMRIGHT(1.2, -1.2),

    CooldownMinutes = ButtonCooldown
        :EdgeTexture 'Interface/AddOns/SilverUI/art/edge-minute'
        .TOPLEFT:TOPLEFT(-1.2, 1.2)
        .BOTTOMRIGHT:BOTTOMRIGHT(1.2, -1.2),

    CooldownCharges = {},

}


local ActionBarFrame = Frame {

    padding = 0,

    SetButtonTemplate = function(self, template)
        self.ButtonTemplate = template
    end,
    SetPadding = function(self, padding)
        self.padding = padding
    end,
    SetBar = function(self, bar)
        assert(not self.bar)
        self.bar = bar
        for i=1, 12 do
            self['Button'.. i] =
                self.ButtonTemplate
                    :Bind(bar, i)
                    :Point('BOTTOMLEFT',
                           i > 1 and self['Button'..(i-1)] or self,
                           i > 1 and 'BOTTOMRIGHT' or 'BOTTOMLEFT',
                           self.padding*(i > 1 and 1 or 0), 0)
                    .new(self)
            self['Button' .. i].bar = self
        end
    end,
    -- UpdateSpellFlyoutDirection = ActionBarMixin.UpdateSpellFlyoutDirection,
    -- GetSpellFlyoutDirection = ActionBarMixin.GetSpellFlyoutDirection,
    actionButtons = {},

    [Script.OnSizeChanged] = function(self, width, height)
        print('OnSizeChanged')
        query(self, '.Button*'):SetSize(width/12 - self.padding/12*11, height)
    end,

    [Script.OnEnter] = function(self)
        GlobalFadeButton = true
        GlobalFadeTarget = (GlobalFadeButton or GlobalFadeGrid) and 1 or 0
    end,
    [Script.OnLeave] = function(self)
        GlobalFadeButton = false
        GlobalFadeTarget = (GlobalFadeButton or GlobalFadeGrid) and 1 or 0
    end,

    -- bg = Texture
    --     :AllPoints(PARENT)
    --     :ColorTexture(0, 0, 0, 0.65),
    -- Shadow = Addon.BoxShadow

}


local CharacterButton = Style
    .basewidget(function(parent, globalName, ...)
        return CreateFrame('Button', globalName, parent, 'SecureActionButtonTemplate')
    end)
    :Attribute('type', 'macro')
    :Attribute('macrotext', '/click CharacterMicroButton')
    :RegisterForClicks('AnyDown')
    :FlattensRenderLayers(true)
    :IsFrameBuffer(true)
{
    fade = 0.001,
    bg = Texture
        :AllPoints()
        :DrawLayer 'BACKGROUND'
        :Texture 'Interface/AddOns/SilverUI/art/actionbar-bg',
    iconMask = MaskTexture
        :Texture 'Interface/AddOns/SilverUI/art/circle'
        .TOPLEFT:TOPLEFT(2, -2)
        .BOTTOMRIGHT:BOTTOMRIGHT(-2, 2),
    icon = Texture
        :AllPoints()
        :ColorTexture(0, 0, 0, 0.7)
        :TexCoord(0.05, 0.95, 0.05, 0.95)
        :AddMaskTexture(PARENT.iconMask),

    UpdatePortrait = function(self)
        SetPortraitTexture(self.icon, 'player')
    end,
    [Event.UNIT_PORTRAIT_UPDATE] = SELF.UpdatePortrait,
    [Event.PORTRAITS_UPDATED] = SELF.UpdatePortrait,
    [Event.PLAYER_ENTERING_WORLD] = SELF.UpdatePortrait,
    [Script.OnUpdate] = function(self, dt)
        if self.fade ~= GlobalFade then
            self.fade = GlobalFade
            self:SetAlpha(GlobalFade)
        end
    end,
    [Script.OnEnter] = function(self)
        GlobalFadeButton = true
        GlobalFadeTarget = (GlobalFadeButton or GlobalFadeGrid) and 1 or 0
    end,
    [Script.OnLeave] = function(self)
        GlobalFadeButton = false
        GlobalFadeTarget = (GlobalFadeButton or GlobalFadeGrid) and 1 or 0
    end,

    Hover
}

function Module.Skins.Modern()

    local size = 600

    local StyledActionBarButton = ActionBarButton {
        Proc,
        ClockCooldown,
        Hover,
        Fade,
        GreyoutNoPower,
        Binding,
        Charges,
    }

    local BottomOverlappedButton = StyledActionBarButton {
        ['.bg'] = Style:Texture 'Interface/AddOns/SilverUI/art/actionbar-bg-top',
        ['.iconMask'] = Style
            :Texture('Interface/AddOns/SilverUI/art/actionbar-top', 'CLAMPTOBLACKADDITIVE', 'CLAMPTOBLACKADDITIVE'),
        ['.hover'] = Style:Texture 'Interface/AddOns/SilverUI/art/actionbar-top-hover',
        ['.pushed'] = Style:Texture 'Interface/AddOns/SilverUI/art/actionbar-top-hover',
        ['.hotkey'] = Style:ClearAllPoints().BOTTOMLEFT:BOTTOMLEFT(1, -1),
    }

    local ActionBar1 = ActionBarFrame
        :ButtonTemplate(StyledActionBarButton)
        :Bar(1) -- MainMenuBar
        .new()
    PixelUtil.SetPoint(ActionBar1, 'BOTTOMLEFT', UIParent, 'BOTTOM', size/12/2, size/12/2*1/2)
    PixelUtil.SetSize(ActionBar1, size, size/12)

    local ActionBar2 = ActionBarFrame
        :ButtonTemplate(StyledActionBarButton)
        :Bar(6) -- MultiBarBottomLeft
        .RIGHT:LEFT(ActionBar1)
        .new()
    PixelUtil.SetSize(ActionBar2, size, size/12)


    local ActionBar3 = ActionBarFrame
        :ButtonTemplate(BottomOverlappedButton)
        :Bar(5) -- MultiBarBottomRight
        .TOPLEFT:BOTTOMLEFT(ActionBar1, -size/12/2, size/12/2/2)
        :FrameLevel(0)
        .new()
    PixelUtil.SetSize(ActionBar3, size, size/12/2)

    local ActionBar6 = ActionBarFrame
        :ButtonTemplate(BottomOverlappedButton)
        :Bar(IsRetail and 13 or 3) -- MultiBar5 / Action Bar 6 ?????
        .TOPRIGHT:BOTTOMRIGHT(ActionBar2, -size/12/2, size/12/2/2)
        :FrameLevel(0)
        .new()
    PixelUtil.SetSize(ActionBar6, size, size/12/2)


    local CharacterButton = CharacterButton
        .RIGHT:LEFT(ActionBar2)
        :FrameStrata(ActionBar1:GetFrameStrata())
        :FrameLevel(ActionBar1:GetFrameLevel())
        .new()
    PixelUtil.SetSize(CharacterButton, size/12, size/12)

end

function Module.Skins.Classic()

    local ClassicButton = ActionBarButton { Proc, ClockCooldown, Hover, SlideDown, GreyoutNoPower, Binding, Charges } {

        ['.bg'] = Style:Hide(),
            -- :Texture 'Interface/ContainerFrame/UI-Bag-4x4'
            -- :VertexColor(0.9,0.9,0.9)
            -- :TexCoord(122/256, (122+40)/256, 90/256, (90+39)/256),

        -- Border = Texture
        --     :DrawLayer 'OVERLAY'
        --     :Texture 'Interface/AddOns/SilverUI/art/itemslot'
        --     :AllPoints(),

        ['.icon'] = Style
            :AllPoints(PARENT.SlideArtAnchor),

        ['.iconMask'] = Style
            :AllPoints(PARENT.SlideArtAnchor)
            :Texture('Interface/AddOns/SilverUI/art/actionbutton-mask', 'CLAMPTOBLACKADDITIVE', 'CLAMPTOBLACKADDITIVE'),

        ['.hover'] = Style
            :AllPoints(PARENT.SlideArtAnchor)
            :Texture 'Interface/AddOns/SilverUI/art/itemslot',

        ['.pushed'] = Style
            :AllPoints(PARENT.SlideArtAnchor)
            :Texture 'Interface/AddOns/SilverUI/art/itemslot',

        ['.unusable'] = Style
            :AllPoints(PARENT.SlideArtAnchor)
            :Texture 'Interface/AddOns/SilverUI/art/actionbutton-mask'
            :VertexColor(1, 0, 0, 0.2),

        ['.hotkey'] = Style
            :ClearAllPoints()
            .BOTTOMLEFT:BOTTOMLEFT(PARENT.SlideArtAnchor, 3, 3),

        ['.charges'] = Style
            :ClearAllPoints()
            .TOPRIGHT:TOPRIGHT(PARENT.SlideArtAnchor, -2, -2),
    }

    local ClassicActionBar = ActionBarFrame {
        bg = Texture
            :Texture 'Interface/AddOns/SilverUI/art/actionbar-classic/bar-bg-hq'
            .BOTTOM:BOTTOM(),
        [Script.OnSizeChanged] = function(self, w, h)
            self.bg:SetSize(w, w / 1024.0*128)
        end,
        [Script.OnUpdate] = function(self, dt)
            if not Module.profile.fadeOffCD then return end
            local moveBy = self:GetHeight() * 1.2
            self.bg:SetPoint('BOTTOM', self, 'BOTTOM', 0, -moveBy + GlobalFade*moveBy)
        end,
    }

    local ActionBar1 = ClassicActionBar
        :ButtonTemplate(ClassicButton)
        :Bar(1) -- MainMenuBar
        .new(nil, 'SilverUIActionBar1')
    ActionBar1:SetPoint('BOTTOM', UIParent, 'BOTTOM')
    ActionBar1:SetSize(450, 450/12)

    local ActionBar2 = ClassicActionBar
        :ButtonTemplate(ClassicButton)
        :Bar(6) -- MultiBarBottomLeft
        .TOPRIGHT:TOPLEFT(ActionBar1)
        :Size(ActionBar1:GetSize())
        .new(nil, 'SilverUIActionBar2')

    local ActionBar3 = ClassicActionBar
        :ButtonTemplate(ClassicButton)
        :Bar(5) -- MultiBarBottomRight
        .TOPLEFT:TOPRIGHT(ActionBar1)
        :Size(ActionBar1:GetSize())
        :FrameLevel(0)
        .new(nil, 'SilverUIActionBar3')

    Style {
        [Event.UI_SCALE_CHANGED] = function(self)
            local scale = (UIParent:GetWidth() / 3) / ActionBar1:GetWidth()
            ActionBar1:SetScale(scale)
            ActionBar2:SetScale(scale)
            ActionBar3:SetScale(scale)
        end
    }.apply(UIParent)

    -- local ActionBar6 = ActionBarFrame
    --     :ButtonTemplate(BottomOverlappedButton)
    --     :Bar(13) -- MultiBar5 / Action Bar 6 ?????
    --     .TOPRIGHT:BOTTOMRIGHT(ActionBar2, -size/12/2, size/12/2/2)
    --     :FrameLevel(0)
    --     .new()
    -- PixelUtil.SetSize(ActionBar6, size, size/12/2)

    -- local CharacterButton = CharacterButton
    --     .RIGHT:LEFT(ActionBar2)
    --     :FrameStrata(ActionBar1:GetFrameStrata())
    --     :FrameLevel(ActionBar1:GetFrameLevel())
    --     .new()
    -- PixelUtil.SetSize(CharacterButton, size/12, size/12)

end

