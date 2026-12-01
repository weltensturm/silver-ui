---@class Addon
local Addon = select(2, ...)

local LQT = Addon.LQT
local query = LQT.query
local Script = LQT.Script
local Event = LQT.Event
local PARENT = LQT.PARENT
local Style = LQT.Style
local Frame = LQT.Frame
local Texture = LQT.Texture
local MaskTexture = LQT.MaskTexture
local FontString = LQT.FontString


---@class SilverUI.Modules.MenuBar: SilverUI.Module
local Module = Addon:Module 'Menu Bar'

Module:Profiles {
    Default = {
        enabled = true,
    }
}

Module:SettingsUI {

    Frame:Size(4, 4),

    FontString
        :Font('Fonts/FRIZQT__.ttf', 16, '')
        :TextColor(1, 0.8196, 0)
        :Text 'Menu Bar',

    Addon.CheckBox
        :Label 'Enable'
        :Get(function(self) return Module.profile.enabled end)
        :Set(function(self, value) Module.profile.enabled = value end),

}

local alpha = 0.1
local alphaTarget = 0

function Module:OnLoad()
    if self.profile.enabled then
        local doUpdate = false

        if BagsBar then
            hooksecurefunc(BagsBar, 'Layout', function() doUpdate = true end)
        end

        self.topMenu = self.TopMenu.new()

        Frame {
            [Event.PLAYER_ENTERING_WORLD] = function()
                doUpdate = true
            end,
            [Script.OnUpdate] = function(self, dt)
                if doUpdate then
                    doUpdate = false
                    Module:UpdateMenuBar()
                end

                if alpha ~= alphaTarget then
                    local sign = alpha >= alphaTarget and -1 or 1
                    alpha = math.min(1, math.max(0, alpha + sign * dt*5))
                    local anim = math.sqrt(alpha)
                    Module.topMenu:SetAlpha(anim)
                end
            end
        }
            .new()
    end
end


local AlphaHooks = Style {
    [Script.OnEnter] = function() alphaTarget = 1 end,
    [Script.OnLeave] = function() alphaTarget = 0 end,
}

local scale = UIParent:GetEffectiveScale()


Module.TopMenu = Frame { AlphaHooks }
    .TOPLEFT:TOPLEFT(UIParent)
    .TOPRIGHT:TOPRIGHT(UIParent)
    :Height(24)
    :FrameStrata 'MEDIUM'
{
    Bg = Texture
        .TOPLEFT:TOPLEFT()
        .TOPRIGHT:TOPRIGHT()
        :DrawLayer 'ARTWORK'
        :Texture 'Interface/Common/ShadowOverlay-Top'
        :Height(80)
}

local ICON_SIZE = 32


local MenuButton = Style { AlphaHooks }
    :ClearAllPoints()
    :Size(ICON_SIZE, ICON_SIZE)
    :HitRectInsets(0, 0, 0, 0)
{
    function(self)
        self:SetParent(Module.topMenu)
    end,
    [Script.OnEnter] = function(self)
        self.Hover.Bg:Show()
    end,
    [Script.OnLeave] = function(self)
        self.Hover.Bg:Hide()
    end,

    ['@Texture'] = Style
        .CENTER:CENTER()
        :Size(ICON_SIZE, ICON_SIZE),
        -- :TexCoord(0.1, 0.9, 0.1, 0.9),

    Hover = Frame {
        function(self) self:SetAllPoints(self:GetParent()) end,
        Bg = Texture
            :ColorTexture(1, 1, 1, 0.1)
            :Hide()
            { function(self) self:SetAllPoints(self:GetParent()) end },
    },

    Mask = MaskTexture
        :Texture 'Interface/GUILDFRAME/GuildLogoMask_L'
        :AllPoints(PARENT)
    {
        function(self, parent)
            if parent then
                query(parent, '@Texture'):AddMaskTexture(self)
            end
        end
    },

}


local SEPARATOR = {}

local LAYOUT_LEFT = {
    CharacterMicroButton,
    TalentMicroButton,
    SpellbookMicroButton,
    PlayerSpellsMicroButton,
    ProfessionMicroButton,
    SEPARATOR,
    LegacyMicroButton,
    AchievementMicroButton,
    CollectionsMicroButton,
    SEPARATOR,
    EJMicroButton,
    LFDMicroButton,
    LFGMicroButton,
    GuildMicroButton,
    QuickJoinToastButton or SocialsMicroButton,
    FriendsMicroButton,
    PVPMicroButton,
}

local LAYOUT_RIGHT = {
    MainMenuMicroButton,
    GameTimeFrame,
    SEPARATOR,
    KeyRingButton,
    MainMenuBarBackpackButton,
    CharacterBag0Slot,
    CharacterBag1Slot,
    CharacterBag2Slot,
    CharacterBag3Slot,
    CharacterReagentBag0Slot
}

local function layout()
    local x = QuestLogMicroButton:GetRight()
    for i=1, #LAYOUT_LEFT do
        if LAYOUT_LEFT[i] == SEPARATOR then
            x = x + 4
        elseif LAYOUT_LEFT[i] then
            local frame = LAYOUT_LEFT[i]
            frame:ClearAllPoints()
            frame:SetPoint('TOPLEFT', Module.topMenu, 'TOPLEFT', x, -2)
            x = x + frame:GetWidth()
        end
    end

    x = 0
    for i=1, #LAYOUT_RIGHT do
        if LAYOUT_RIGHT[i] == SEPARATOR then
            x = x + 4
        elseif LAYOUT_RIGHT[i] then
            local frame = LAYOUT_RIGHT[i]
            frame:ClearAllPoints()
            frame:SetPoint('TOPRIGHT', Module.topMenu, 'TOPRIGHT', -x, -2)
            x = x + frame:GetWidth()
        end
    end
end


function Module:UpdateMenuBar()

    Style {
        ['.MicroButtonAndBagsBar'] = Style:Hide()
    }.apply(MicroMenu or MainMenuBar)

    AlphaHooks
        .TOPLEFT:TOPLEFT(self.topMenu, 4, -2)
        :Height(26)
        -- :Width(QuestLogMicroButton.ButtonText:GetWidth() + ICON_SIZE)
        :HitRectInsets(0, 0, 0, 0)
        :NormalTexture 'Interface/AddOns/SilverUI/art/icons/blizzard-quest-shield'
        :HighlightTexture 'Interface/AddOns/SilverUI/art/icons/blizzard-quest-shield'
        :PushedTexture 'Interface/AddOns/SilverUI/art/icons/blizzard-quest-shield'
        :Parent(self.topMenu)
    {
        ['@Texture'] = Style
            .TOPLEFT:TOPLEFT(-1, -1)
            :Size(28, 28),
        ButtonText = FontString
            .LEFT:LEFT(24, 0)
            :Font('FONTS/FRIZQT__.ttf', 12)
            :Text(PARENT.tooltipText),
        function(self)
            self:SetWidth(self.ButtonText:GetRight() - self:GetLeft() + 10)
        end
    }
    .apply(QuestLogMicroButton)

    MenuButton {
        BgLeft = Texture
            :ColorTexture(0.2, 0.2, 0.2)
            .TOPLEFT:TOPLEFT(-5, 0)
            .BOTTOMLEFT:BOTTOMLEFT(-5, 0)
            :Width(0.75/scale),
    }.apply(CharacterMicroButton)

    local _, class, _ = UnitClass('player')

    MenuButton
        --:NormalTexture 'Interface/SPELLBOOK/Spellbook-Icon'
        --:HighlightTexture 'Interface/SPELLBOOK/Spellbook-Icon'
        --:PushedTexture 'Interface/SPELLBOOK/Spellbook-Icon'
        :NormalTexture('Interface/ICONS/ClassIcon_' .. class)
        :HighlightTexture('Interface/ICONS/ClassIcon_' .. class)
        :PushedTexture('Interface/ICONS/ClassIcon_' .. class)
    {
        --['@Texture'] = IsRetail and Style:TexCoord(0.1, 0.9, 0.1, 0.9)
        --                         or Style:TexCoord(0.1, 0.9, 0.1, 0.4)
    }.apply(PlayerSpellsMicroButton or TalentMicroButton)

    if SpellbookMicroButton then
        MenuButton
            :NormalTexture 'Interface/SPELLBOOK/Spellbook-Icon'
            :HighlightTexture 'Interface/SPELLBOOK/Spellbook-Icon'
            :PushedTexture 'Interface/SPELLBOOK/Spellbook-Icon'
        .apply(SpellbookMicroButton)
    end

    if ProfessionMicroButton then
        MenuButton {
            ['@Texture'] = Style:SetTexCoord(0.1, 0.9, 0.2, 0.8)
        }.apply(ProfessionMicroButton)
    end

    if AchievementMicroButton then
        MenuButton {
            ['.BgLeft'] = Texture
                :ColorTexture(0.2, 0.2, 0.2)
                .TOPLEFT:TOPLEFT(-5, 0)
                .BOTTOMLEFT:BOTTOMLEFT(-5, 0)
                :Width(0.75/scale),
        }(AchievementMicroButton)
    end

    if CollectionsMicroButton then
        MenuButton {
            -- ['@Texture'] = Style:Texture(CollectionsJournalPortrait.portrait:GetTexture())
        }.apply(CollectionsMicroButton)
    end

    if EJMicroButton then
        MenuButton {
            ['@Texture'] = Style:TexCoord(0.1, 0.9, 0.2, 0.8)
        }(EJMicroButton)
    end

    if LFDMicroButton then
        MenuButton {
            ['@Texture'] = Style:TexCoord(0.1, 0.9, 0.2, 0.8)
        }(LFDMicroButton)
    end

    if LFGMicroButton then
        MenuButton {
            ['@Texture'] = Style:SetTexCoord(0.1, 0.9, 0.45, 0.9)
        }(LFGMicroButton)
    end

    if GuildMicroButton then
        MenuButton {
            ['@Texture'] = Style:TexCoord(0.1, 0.9, 0.2, 0.8)
        }(GuildMicroButton)
    end

    MenuButton {
        ['@Texture'] = Style:TexCoord(0.1, 0.9, 0.1, 0.9):Texture(FriendsFrameIcon:GetTexture())
    }(QuickJoinToastButton or SocialsMicroButton)

    if FriendsMicroButton then -- classic
        MenuButton {
            ['@Texture'] = Style:TexCoord(0.1, 0.9, 0.1, 0.9):Texture(FriendsFrameIcon:GetTexture())
        }(FriendsMicroButton)
    end

    if PVPMicroButton then
        MenuButton {
            ['@texture'] = Style:TexCoord(0.03,0.64,0,0.6)
        }(PVPMicroButton)
    end

    MenuButton(MainMenuMicroButton)

    MenuButton(GameTimeFrame)

    if KeyRingButton then
        MenuButton(KeyRingButton)
    end

    if StoreMicroButton then
        StoreMicroButton:UnregisterAllEvents()
        StoreMicroButton:SetParent(UIParent)
        Style.BOTTOMLEFT:TOPLEFT(UIParent)(StoreMicroButton)
    end

    MenuButton {
        [':*NormalTexture'] = Style:Texture ''
    }(MainMenuBarBackpackButton)

    Style {
        [':CharacterBag#Slot, :CharacterReagentBag0Slot'] = MenuButton {
            [':NormalTexture, :*NormalTexture'] = Style
                :Texture ''
                :Hide()
                :Alpha(0),
        },
        [':BagBarExpandToggle'] = Style:Hide()
    }(MainMenuBarArtFrame or BagsBar)

    layout()

end


