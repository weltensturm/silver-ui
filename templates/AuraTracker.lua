---@class Addon
local Addon = select(2, ...)

local LQT = Addon.LQT
local Hook = LQT.Hook
local UnitEvent = LQT.UnitEvent
local Style = LQT.Style


---@class Addon.Templates
Addon.Templates = Addon.Templates or {}

local ADD = 1
local KEEP = 2
local UPDATE = 3
local REMOVE = 4


local function FullUpdate(self, unit)
    for k, _ in pairs(self.aurasTracked) do
        self.aurasTracked[k] = REMOVE
    end
    for _, filter in pairs { 'HELPFUL', 'HARMFUL' } do
        local i = 1 ---@type integer?
        while i do
            local info = C_UnitAuras.GetAuraDataByIndex(unit, i, filter)
            if info then
                if self.aurasTracked[info.auraInstanceID] then
                    self.aurasTracked[info.auraInstanceID] = KEEP
                else
                    self.aurasTracked[info.auraInstanceID] = ADD
                    self.aurasData[info.auraInstanceID] = info
                end
                i = i+1
            else
                i = nil
            end
        end
    end
    for instance, action in pairs(self.aurasTracked) do
        if action == ADD then
            self:AuraAdd(instance, self.aurasData[instance])
        elseif action == REMOVE then
            self:AuraRemove(instance, self.aurasData[instance])
            self.aurasTracked[instance] = nil
        end
    end
end


---@param updateInfo UnitAuraUpdateInfo
local function Update(self, unit, updateInfo)
    if not updateInfo or updateInfo.isFullUpdate then
        FullUpdate(self, unit)
        return
    end
    for _, aura in pairs(updateInfo.addedAuras or {}) do
        self.aurasTracked[aura.auraInstanceID] = KEEP
        self:AuraAdd(aura.auraInstanceID, aura)
    end
    for _, id in pairs(updateInfo.removedAuraInstanceIDs or {}) do
        self.aurasTracked[id] = REMOVE
        self:AuraRemove(id)
    end
    for _, id in pairs(updateInfo.updatedAuraInstanceIDs or {}) do
        local aura = C_UnitAuras.GetAuraDataByAuraInstanceID(unit, id)
        self:AuraUpdate(id, aura)
    end
end


Addon.Templates.AuraTracker = Style { LQT.UnitEventBase } {

    AuraAdd = function(self, instance, aura) end,
    AuraUpdate = function(self, instance, aura) end,
    AuraRemove = function(self, instance) end,

    aurasTracked = {},
    aurasData = {},

    [UnitEvent.UNIT_AURA] = Update,
    [Hook.SetEventUnit] = FullUpdate

}
