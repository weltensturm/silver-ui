---@class Addon
local Addon = select(2, ...)

local LQT = Addon.LQT
local query = LQT.query
local Event = LQT.Event
local Script = LQT.Script
local Style = LQT.Style
local Frame = LQT.Frame
local FontString = LQT.FontString


if WOW_PROJECT_ID ~= WOW_PROJECT_MAINLINE then return end

---@class SilverUI.Modules.QuestTracker: SilverUI.Module
local Module = Addon:Module 'Quest Tracker'

Module:Profiles {
    Default = {
        enabled = true
    }
}

Module:SettingsUI {

    Frame:Size(4, 4),

    FontString
        :Font('Fonts/FRIZQT__.ttf', 16, '')
        :TextColor(1, 0.8196, 0)
        :Text 'Quest Tracker',

    Addon.CheckBox
        :Label 'Enable'
        :Get(function(self) return Module.profile.enabled end)
        :Set(function(self, value) Module.profile.enabled = value end),

}

local trackerHeaderAlpha = 0.1
local trackerHeaderAlphaTarget = 0

local AlphaHooks = Style {
    [Script.OnEnter] = function()
        trackerHeaderAlphaTarget = 1
    end,
    [Script.OnLeave] = function()
        trackerHeaderAlphaTarget = 0
    end
}


local frames_hide = {}
local buttons_hide = {}


local function refresh_frames(e)
    frames_hide = query(ObjectiveTrackerFrame, '@Frame > .Header')
    buttons_hide = query(ObjectiveTrackerFrame.Header, '@Button')
end


function Module:OnLoad()
    if self.profile.enabled then

        Frame {
            [Script.OnUpdate] = function(self, dt)
                if trackerHeaderAlphaTarget ~= trackerHeaderAlpha then
                    local sign = trackerHeaderAlpha >= trackerHeaderAlphaTarget and -1 or 1
                    trackerHeaderAlpha = math.min(1, math.max(0, trackerHeaderAlpha + sign * dt*5))
                    local anim = math.sqrt(trackerHeaderAlpha)

                    ObjectiveTrackerFrame:SetAlpha(0.5 + trackerHeaderAlpha/2)
                    -- ObjectiveTrackerFrame.Bg:SetAlpha(anim)
                    -- ObjectiveTrackerFrame.HeaderMenu:SetAlpha(anim)
                    for frame in frames_hide do
                        if frame.MinimizeButton and frame.Background then
                            frame:SetAlpha(anim)
                            frame.MinimizeButton:SetAlpha(anim)
                        end
                    end
                    for btn in buttons_hide do
                        btn:SetAlpha(anim)
                    end
                end
            end,

            [Event.PLAYER_ENTERING_WORLD] = refresh_frames,
            -- [Event.QUEST_WATCH_LIST_CHANGED] = refresh_frames, -- called way too often, bad performance
            [Event.QUEST_WATCH_UPDATE] = refresh_frames,
            [Event.QUEST_LOG_UPDATE] = refresh_frames,
            [Event.SUPER_TRACKING_CHANGED] = refresh_frames
        }
            .new()

        print(ObjectiveTrackerFrame:GetChildren())
        print(QuestObjectiveTracker)

        Style
            :EnableMouse(false)
        {
            ['.Header'] = Style {
                ['@Button'] =  AlphaHooks,
                HoverFrame = Frame { AlphaHooks }
                    :FrameStrata('BACKGROUND', -1)
                    .TOPLEFT:TOPLEFT(ObjectiveTrackerFrame)
                    .TOPRIGHT:TOPRIGHT(ObjectiveTrackerFrame)
                {
                    [Script.OnMouseDown] = function(self)
                        self:GetParent().MinimizeButton:Click()
                    end
                }
            },

            ['.*'] = Style {
                function(self)
                    print('all', self:GetDebugName())
                end
            },

            ['@Frame'] = Style
                {
                    function(self)
                        print('prefilter', self:GetDebugName())
                    end
                }
                .filter(function(self)
                    print(self:GetDebugName())
                    return self.Header and self.ContentsFrame
                end)
            {
                ['.Header'] = Style {
                    ['.Background'] = Style:Hide(),
                    ['.MinimizeButton'] = Style { AlphaHooks } {
                        [Script.OnClick] = refresh_frames
                    },
                    TitleClickBackground = Frame { AlphaHooks }
                        -- :FrameStrata 'BACKGROUND'
                        :AllPoints()
                    {
                        [Script.OnMouseDown] = function(self)
                            self:GetParent().MinimizeButton:Click()
                        end
                    }
                }
            }

        }(ObjectiveTrackerFrame)

    end

end
