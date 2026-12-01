---@class Addon
local Addon = select(2, ...)

local LQT = Addon.LQT
local Frame = LQT.Frame
local Event = LQT.Event
local Script = LQT.Script

--## LOCALS ##--
local settingsLoaded = false

local LoadAccountDB
local LoadCharacterDB
local LoadProfiles

Frame {
    [Event.ADDON_LOADED] = function(self, addon)
        if addon ~= 'SilverUI' then return end

        settingsLoaded = true
        if not _G.SilverUISavedVariablesCharacter then
            _G.SilverUISavedVariablesCharacter = {}
        end
        if not _G.SilverUISavedVariablesAccount then
            _G.SilverUISavedVariablesAccount = {}
        end

        local account = _G.SilverUISavedVariablesAccount
        account.Profiles = account.Profiles or {}
        account.Profiles.Default = account.Profiles.Default or {}
        account.Modules = account.Modules or {}

        local character = _G.SilverUISavedVariablesCharacter
        character.SelectedProfile = character.SelectedProfile or 'Default'
        character.Modules = character.Modules or {}

        for _, module in ipairs(Addon.Modules) do
            securecall(function()
                LoadAccountDB(module)
                LoadCharacterDB(module)
                LoadProfiles(module)
                module:OnLoad()
                SilverUI.SettingsPanel:BuildPanel(module)
            end)
        end

    end
}.new()


local function fillUnsetDefaults(settings, defaults)
    for k, v in pairs(defaults) do
        if settings[k] == nil then
            settings[k] = v
        end
        if type(settings[k]) == 'table' then
            fillUnsetDefaults(settings[k], defaults[k])
        end
    end
end


--## MODULE ##--

---@class SilverUI.Module
local ModuleBase = {}
local ModuleMT = { __index = ModuleBase }


function Addon:Module(moduleName)
    self.Modules = self.Modules or {}
    ---@class SilverUI.Module
    local module = setmetatable(
        { meta = { name = moduleName,
                   profiles = {},
                   accountDb = {},
                   characterDb = {},
                   settingsUi = {} },
          profile = {},
          character = {},
          account = {}, },
        ModuleMT
    )
    table.insert(self.Modules, module)
    return module
end


function ModuleBase:Profiles(profiles)
    if settingsLoaded then
        error('Profiles need to be set up in module root')
    end
    if not profiles.Default then
        error('Profiles require at least a "Default" profile')
    end
    self.meta.profiles = profiles
end

LoadProfiles = function(module)
    local account = _G.SilverUISavedVariablesAccount
    local character = _G.SilverUISavedVariablesCharacter

    account.Modules[module.meta.name] = account.Modules[module.meta.name] or {}
    account.Profiles[module.meta.name] = account.Profiles[module.meta.name] or {}
    fillUnsetDefaults(
        account.Profiles[module.meta.name],
        module.meta.profiles or {}
    )
    fillUnsetDefaults(
        account.Profiles[module.meta.name][character.SelectedProfile],
        module.meta.profiles.Default or {}
    )

    module.profile = account.Profiles[module.meta.name][character.SelectedProfile]
end

---@param data table
function ModuleBase:AccountDB(data)
    if settingsLoaded then
        error('DB needs to be set up in module root')
    end
    self.meta.accountDb = data
end

LoadAccountDB = function(module)
    local account = _G.SilverUISavedVariablesAccount
    account[module.meta.name] = account[module.meta.name] or {}
    fillUnsetDefaults(account[module.meta.name], module.meta.accountDb or {})
    module.account = account.Modules[module.meta.name]
end

---@param data table
function ModuleBase:CharacterDB(data)
    if settingsLoaded then
        error('DB needs to be set up in module root')
    end
    self.meta.characterDb = data
end

LoadCharacterDB = function(module)
    local character = _G.SilverUISavedVariablesCharacter
    character.Modules[module.meta.name] = character.Modules[module.meta.name] or {}
    fillUnsetDefaults(character.Modules[module.meta.name], module.meta.characterDb or {})
    module.character = character.Modules[module.meta.name]
end

---@param settingsUi table
function ModuleBase:SettingsUI(settingsUi)
    if settingsLoaded then
        error('Settings UI needs to be set up in module root')
    end
    self.meta.settingsUi = settingsUi
end

--- Called after profiles, character and account storage is loaded
function ModuleBase:OnLoad() end



--## SETTINGS PANEL ##--

SilverUI.SettingsPanel = Addon.FrameSmoothScroll {
    lastOption = false,
    BuildPanel = function(self, module)
        local settings = module.meta.settingsUi
        for _, WidgetDefinition in ipairs(settings) do
            local widget = WidgetDefinition:Parent(self.Content).new()
            if self.lastOption then
                widget:SetPoint('TOPLEFT', self.lastOption, 'BOTTOMLEFT', 0, -10)
            else
                widget:SetPoint('TOPLEFT', self.Content, 'TOPLEFT', 10, -10)
            end
            self.lastOption = widget
        end
    end
}.new()

local category = Settings.RegisterCanvasLayoutCategory(SilverUI.SettingsPanel, "SilverUI")
Settings.RegisterAddOnCategory(category)

