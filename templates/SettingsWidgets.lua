---@class Addon
local Addon = select(2, ...)


---@class Addon.SettingsWidgets
Addon.SettingsWidgets = {}


local LQT = Addon.LQT
local PARENT = LQT.PARENT
local SELF = LQT.SELF
local Style = LQT.Style
local Script = LQT.Script
local FontString = LQT.FontString
local CheckButton = LQT.CheckButton
local Texture = LQT.Texture


Addon.SettingsWidgets.CheckBox = CheckButton
    :Size(24, 24)
    :NormalTexture 'Interface/Buttons/UI-CheckBox-Up'
    :PushedTexture 'Interface/Buttons/UI-CheckBox-Down'
    :HighlightTexture 'Interface/Buttons/UI-CheckBox-Highlight'
    :CheckedTexture 'Interface/Buttons/UI-CheckBox-Check'
    :DisabledCheckedTexture 'Interface/Buttons/UI-CheckBox-Check-Disabled'
    :HitRectInsets(-4, -100, -4, -4)
{

    SetLabel = function(self, text)
        self.Label:SetText(text)
    end,

    SetGet = function(self, fn)
        self.Get = fn
        self:SetChecked(self:Get())
    end,

    SetSet = function(self, fn)
        self.Set = fn
    end,

    [Script.OnClick] = function(self)
        self:Set(self:GetChecked())
    end,

    Label = FontString
        .LEFT:RIGHT()
        :Font('Fonts/FRIZQT__.ttf', 12, '')
        :Text 'Enable'
}

local DropdownEntry = LQT.Button {
    Highlight = LQT.Texture
        :AllPoints()
        :Texture 'Interface/Buttons/UI-Listbox-Highlight2'
        :Alpha(0.3)
        :BlendMode 'ADD'
        :Hide(),
    Text = LQT.FontString
        :AllPoints()
        :JustifyH 'LEFT'
        :Font('Fonts/FRIZQT__.ttf', 12, ''),
    SetEntry = function(self, label, value)
        self.label = label
        self.Text:SetText(label)
        self.value = value
    end,
    [Script.OnClick] = function(self)
        self:GetParent()
            .dropdown
            :Select(self.value)
    end,
    [Script.OnEnter] = function(self)
        self.Highlight:Show()
        self:GetParent()
            .dropdown
            :OnEntryEnter(self.label, self.value)
    end,
    [Script.OnLeave] = function(self)
        self.Highlight:Hide()
        self:GetParent()
            .dropdown
            :OnEntryLeave(self.label, self.value)
    end,
}


Addon.SettingsWidgets.Slider = LQT.Frame
    :Size(200, 20)
{
    SetLabel = function(self, label)
        self.Label:SetText(label)
    end,
    SetMinMaxValues = function(self, min, max)
        self.Slider:SetMinMaxValues(min, max)
    end,
    Bind = function(self, dataEvent)
        self.dataEvent = dataEvent
        dataEvent:Hook(function(value)
            self.Slider:SetValue(value)
        end)
    end,

    Label = FontString
        .LEFT:LEFT()
        :Font('Fonts/FRIZQT__.ttf', 12, '')
        :Text 'Enable',
    Slider = LQT.Slider
        :Size(150, 20)
        .LEFT:RIGHT(PARENT.Label, 5, 0)
    {
        [Script.OnValueChanged] = function(self, value)
            self:GetParent().dataEvent(value)
        end
    },
}


Addon.SettingsWidgets.Dropdown = LQT.Button
    :Size(200, 20)
{
    active = false,
    buttons = {},

    Button = LQT.Button
        .LEFT:RIGHT(10, 0)
        :Size(150, 20)
    {
        CurrentValueLabel = LQT.FontString
            :AllPoints()
            :JustifyH 'LEFT'
            :Font('Fonts/FRIZQT__.ttf', 12, ''),
        [Script.OnClick] = function(self)
            self:GetParent():Toggle()
        end
    },

    Popout = LQT.Frame
        .TOPLEFT:TOPRIGHT(10, 0)
        :Height(20)
        :Width(200)
        :Hide()
    {
        function(self, parent)
            self.dropdown = parent
            self:SetParent(UIParent)
            self:SetFrameStrata 'FULLSCREEN_DIALOG'
            self:SetFrameLevel(9999)
            self.BackdropClickCloser:SetFrameLevel(9998)
        end,

        BackdropClickCloser = LQT.Frame
            :AllPoints(UIParent)
            :EnableMouse(true)
            :PropagateMouseClicks(true)
        {
            [Script.OnMouseDown] = function(self)
                self:GetParent().dropdown:Close()
            end
        },

        Background = LQT.Texture
            :AllPoints()
            :ColorTexture(0, 0, 0, 0.7),

        AddEntry = function(self, label, value)
            local btn = DropdownEntry.new(self)
            self.dropdown.buttonStyle.apply(btn)
            table.insert(self.dropdown.buttons, btn)
            local offset = (#self.dropdown.buttons-1) * 20
            btn:SetPoint('TOPLEFT', self, 'TOPLEFT', 0, -offset)
            btn:SetPoint('TOPRIGHT', self, 'TOPRIGHT', 0, -offset)
            btn:SetHeight(20)
            btn:SetEntry(label, value)
            self:SetHeight(#self.dropdown.buttons * 20)
        end,
    },

    OpenBackground = LQT.Texture
        .TOPLEFT:TOPLEFT()
        .BOTTOMLEFT:BOTTOMLEFT()
        .RIGHT:LEFT(PARENT.Popout)
        :ColorTexture(0, 0, 0, 0.7)
        :Hide(),

    Label = LQT.FontString
        .TOPLEFT:TOPLEFT()
        .BOTTOMLEFT:BOTTOMLEFT()
        :JustifyH 'LEFT'
        :Font('Fonts/FRIZQT__.ttf', 12, '')
        :Text '<Dropdown: no label set>',

    Open = function(self)
        if not self.active then
            self:Toggle()
        end
    end,

    Close = function(self)
        if self.active then
            self:Toggle()
        end
    end,

    Toggle = function(self)
        self.active = not self.active
        self.Popout:SetShown(self.active)
        self.Button:SetShown(not self.active)
        self.OpenBackground:SetShown(self.active)
        if self.active then
        else
        end
    end,

    Select = function(self, value)
        self.dataEvent(value)
        self:Close()
    end,

    OnEntryEnter = function(self, label, value) end,

    OnEntryLeave = function(self, label, value) end,

    SetLabel = function(self, text)
        self.Label:SetText(text)
        self:SetWidth(self.Label:GetWidth())
    end,

    SetBind = function(self, dataEvent)
        self.dataEvent = dataEvent
        self.dataEvent:Hook(function(value)
            self.value = value
            for i, v in ipairs(self.choices) do
                if v[1] == value then
                    self.Button.CurrentValueLabel:SetText(v[2])
                    self.Popout:SetPoint('TOPLEFT', self, 'TOPRIGHT', 10, (i-1)*20)
                end
            end
        end)
    end,

    SetButtonStyle = function(self, class)
        self.buttonStyle = class
    end,

    SetOptions = function(self, choices)
        self.choices = choices
    end,

    [Script.OnShow] = function(self)
        if self.initialized then
            return
        end
        self.initialized = true
        if not self.buttonStyle then
            self.buttonStyle = Style
            -- self.Label:SetText('<ButtonStyle not set>')
            -- return
        end
        if not self.dataEvent then
            self.Label:SetText('<Bind not set>')
        end
        if #self.choices < 1 then
            self.Label:SetText('<Choices not set>')
            return
        end
        for _, v in ipairs(self.choices) do
            self.Popout:AddEntry(v[2], v[1])
        end
    end,

}
