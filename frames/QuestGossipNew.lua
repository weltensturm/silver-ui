---@class Addon
local Addon = select(2, ...)

local LQT = Addon.LQT
local query = LQT.query
local Script = LQT.Script
local Override = LQT.Override
local Hook = LQT.Hook
local Event = LQT.Event
local SELF = LQT.SELF
local PARENT = LQT.PARENT
local Frame = LQT.Frame
local FontString = LQT.FontString
local CheckBox = LQT.CheckBox
local Style = LQT.Style
local Texture = LQT.Texture

local CheckBox = Addon.SettingsWidgets.CheckBox


---@class SilverUI.Modules.QuestGossipNew: SilverUI.Module
local Module = Addon:Module 'Quest/Gossip/Item Text'


Module:Profiles {
    ['Default'] = {
        enabled = true,
    },
}


Module:SettingsUI {

    _1 = Frame:Size(4, 4),

    _2 = FontString
        :Font('Fonts/FRIZQT__.ttf', 16, '')
        :TextColor(1, 0.8196, 0)
        :Text 'Quest/Gossip/Item Text',

    _3 = CheckBox
        :Label 'Enable'
        :Get(function(self) return Module.profile.enabled end)
        :Set(function(self, value) Module.profile.enabled = value end),

}

function Module:OnLoad()
    -- if self.profile.enabled then
    --     self.frame = self.DialogFrame.new()
    -- end
end


Module.DialogFrame = Frame {
    [Event.QUEST_COMPLETE] = function(self)
        local title = GetTitleText()
        local text = GetRewardText()
    end,
    [Event.GOSSIP_SHOW] = function(self)

    end,
    [Event.QUEST_DETAIL] = function(self)
        GetQuestText()
    end,
    [Event.QUEST_PROGRESS] = function(self)
        GetProgressText()
    end,
    [Event.QUEST_GREETING] = function(self)
        GetGreetingText()
    end,
    [Event.QUEST_ITEM_UPDATE] = function(self, ...)
        self:UpdateRewards()
    end,
    [Event.GOSSIP_SHOW] = function(self, ...)
        self.keepGossipHistory = true
    end,
    [Event.GOSSIP_CLOSED] = function(self, ...)
        self.keepGossipHistory = false
        self.selectedGossipIndex = nil
    end,
    [Event.QUEST_ACCEPTED] = function(self, ...)
        local questID = ...
        self:HandleQuestAccepted(questID)
    end,
    [Event.QUEST_LOG_UPDATE] = function(self, ...)
        if self.hasActiveGossipQuests then
            self.keepGossipHistory = false
            self:UpdateGossipQuests()
        elseif self.handler == "HandleQuestGreeting" then
            self:HandleQuestGreeting()
        end
    end,
    [Event.QUEST_FINISHED] = function(self, ...)
        self.keepGossipHistory = false
    end,
    [Event.PLAYER_REGEN_DISABLED] = function(self, ...)
    end,
    [Event.GOSSIP_CONFIRM] = function(self, ...)
        local gossipID, text, cost = ...
        self:RegisterEvent("GOSSIP_CONFIRM_CANCEL")
        self:HandleGossipConfirm(gossipID, text, cost)
    end,
    [Event.GOSSIP_CONFIRM_CANCEL] = function(self, ...)
        self:UnregisterEvent(event)
        self:HideGossipConfirm()
    end,
    [Event.GOSSIP_ENTER_CODE] = function(self, ...)
        local gossipID = ...
        self:HandleGossipEnterCode(gossipID)
    end,
    [Event.LOADING_SCREEN_ENABLED] = function(self, ...)
        self:HideUI()
    end,
    [Event.ADVENTURE_MAP_OPEN] = function(self, ...)
        CallbackRegistry:Trigger("PlayerInteraction.ShowUI", true)
    end,
    [Event.LOADING_SCREEN_DISABLED] = function(self, ...)
        -- self:UnregisterEvent(event)
        -- C_Timer.After(4, function(self, ...)
        --     self.isGameLoading = nil
        --     self:HandleInitialLoadingComplete()
        -- end);
    end,
    [Event.PLAYER_CHOICE_UPDATE] = function(self, ...)
        --TWW: Show Weekly Quest Selection
        -- self:UnregisterEvent(event)
        -- self:CloseDialogInteraction()
        -- self:HideUI()
    end
}



