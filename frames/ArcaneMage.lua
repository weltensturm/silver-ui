if true then return end

---@class Addon
local Addon = select(2, ...)

if WOW_PROJECT_ID ~= WOW_PROJECT_MAINLINE then return end

local LQT = Addon.LQT
local query = LQT.query
local Script = LQT.Script
local Event = LQT.Event
local UnitEvent = LQT.UnitEvent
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

if select(2, UnitClass('player')) ~= 'MAGE' then
    return
end

local QUACK = 12


local LeftCluster = Frame { LQT.UnitEventBase }
    .CENTER:CENTER(0, -200)
    :Size(12, 12)
    :EventUnit 'player'
{
    Update = function(self)
        do -- TOPLEFT
            local sfs = C_UnitAuras.GetAuraDataBySpellName('player', 'Spellfire Spheres')
            self.spellfireSpheres = sfs
            local bop = C_UnitAuras.GetAuraDataBySpellName('player', 'Burden of Power') -- blast +20%
            self.burdenOfPower = bop
            local gi = C_UnitAuras.GetAuraDataBySpellName('player', 'Glorious Incandescence') -- barrage free + 20% + meteor
            self.gloriousIncandescence = gi
            local as = C_UnitAuras.GetAuraDataBySpellName('player', 'Arcane Soul') -- barrage free + clearcasting
            self.arcaneSoul = as
            local arcaneHarmony = C_UnitAuras.GetAuraDataBySpellName('player', 'Arcane Harmony') -- barrage 5% * 20
            local arcanecharges = UnitPower('player', Enum.PowerType.ArcaneCharges)

            self.HarmonyLine:SetVertexColor(1, 1, 1, 0.8)
            self.HarmonyLine:SetWidth(0.01)
            if arcaneHarmony then
                self.HarmonyLine:SetWidth(140 * (arcaneHarmony.applications + 0.1) / 20)
                if arcaneHarmony.applications >= 20 then
                    self.HarmonyLine:SetVertexColor(0, 1, 0, 1)
                end
            end

            if as then
                self.Top1:SetVertexColor(0.5, 0, 1, arcanecharges > 4 and 1 or 0.5)
                self.Top2:SetVertexColor(0.5, 0, 1, arcanecharges > 3 and 0.5 or 0)
                self.Top3:SetVertexColor(0.5, 0, 1, arcanecharges > 2 and 0.5 or 0)
                self.Top4:SetVertexColor(0.5, 0, 1, arcanecharges > 1 and 0.5 or 0)
                self.Top5:SetVertexColor(0.5, 0, 1, arcanecharges > 0 and 0.5 or 0)
            else
                self.Top1:SetVertexColor(1, 1, 1, arcanecharges > 4 and 1 or 0.5)
                self.Top2:SetVertexColor(1, 1, 1, arcanecharges > 3 and 0.5 or 0)
                self.Top3:SetVertexColor(1, 1, 1, arcanecharges > 2 and 0.5 or 0)
                self.Top4:SetVertexColor(1, 1, 1, arcanecharges > 1 and 0.5 or 0)
                self.Top5:SetVertexColor(1, 1, 1, arcanecharges > 0 and 0.5 or 0)
            end

            if as then
                self.Top1Glow:SetVertexColor(0.5, 0, 1, 1)
                self.Top1Glow2:SetVertexColor(0.5, 0, 1, 1)
                if not self.ArcaneSoulAnim:IsPlaying() then
                    self.ArcaneSoulAnim.translate:SetDuration(as.expirationTime - GetTime())
                    self.ArcaneSoulAnim:Play(true)
                end
            elseif gi then
                self.Top1Glow:SetVertexColor(0.5, 0.7, 1, 1)
                self.Top1Glow2:SetVertexColor(0.5, 0.7, 1, 1)
                if not self.ArcaneSoulAnim:IsPlaying() then
                    self.ArcaneSoulAnim.translate:SetDuration(gi.expirationTime - GetTime())
                    self.ArcaneSoulAnim:Play(true)
                end
            elseif bop then
                self.Top1Glow:SetVertexColor(0.5, 0.7, 0.3, 0.7)
                self.Top1Glow2:SetVertexColor(0.5, 0.7, 0.3, 0.7)
                if not self.ArcaneSoulAnim:IsPlaying() then
                    self.ArcaneSoulAnim.translate:SetDuration(bop.expirationTime - GetTime())
                    self.ArcaneSoulAnim:Play(true)
                end
            else
                self.Top1Glow:SetVertexColor(1, 1, 1, 0)
            end

            if sfs then
                self.TopCircle1:SetAlpha(1)
                self.TopCircle1:SetPoint('CENTER', self, 'CENTER', 0, sfs.applications*QUACK)
            else
                self.TopCircle1:SetAlpha(0)
            end

            if not as and not gi and not bop then
                self.Top1Glow2:SetVertexColor(0.5, 0, 1, 0)
            end

            -- if bop then
            --     self.TopLeft:SetScale(1)
            --     self.TopLeft:SetAlpha(1)
            -- elseif sfs then
            --     self.TopLeft:SetScale(sfs.applications / 7)
            --     self.TopLeft:SetAlpha(1)
            -- else
            --     self.TopLeft:SetScale(0.1)
            --     self.TopLeft:SetAlpha(0)
            -- end

            -- if gi then
            --     self.TopLeft:SetVertexColor(1, 0, 0)
            -- else
            --     self.TopLeft:SetVertexColor(1, 1, 1)
            -- end

        end

        -- do -- TOPRIGHT
        --     local ah = C_UnitAuras.GetAuraDataBySpellName('player', 'Arcane Harmony')
        --     if ah then
        --         self.TopRight:SetScale(ah.applications / 20)
        --         self.TopRight:SetAlpha(1)
        --     else
        --         self.TopRight:SetAlpha(0)
        --     end
        -- end

        local intuition = C_UnitAuras.GetAuraDataBySpellName('player', 'Intuition') -- barrage free +20%

        if intuition then
            self.BottomTriangle:SetVertexColor(1, 1, 1, 1)
            self.BottomTriangleGlow:SetVertexColor(0.5, 0.7, 1, 1)
            self.BottomTriangleGlow2:SetVertexColor(0.5, 0.7, 1, 1)
            if not self.IntuitionAnim:IsPlaying() then
                self.IntuitionAnim.translate:SetDuration(intuition.expirationTime - GetTime())
                self.IntuitionAnim:Play(true)
            end
        else
            self.BottomTriangle:SetVertexColor(1, 1, 1, 0)
            self.BottomTriangleGlow:SetVertexColor(0.5, 0.7, 1, 0)
            self.BottomTriangleGlow2:SetVertexColor(0.5, 0.7, 1, 0)
        end

        local cc = C_UnitAuras.GetAuraDataBySpellName('player', 'Clearcasting')
        local aa = C_UnitAuras.GetAuraDataBySpellName('player', 'Aether Attunement')

        if cc then
            self.Bottom1:SetVertexColor(0.7, 0.4, 0, cc.applications > 2 and 1 or 0)
            self.Bottom2:SetVertexColor(0.7, 0.4, 0, cc.applications > 1 and 1 or 0)
            self.Bottom3:SetVertexColor(0.7, 0.4, 0, cc.applications > 0 and 1 or 0)
        else
            self.Bottom1:SetVertexColor(1, 1, 1, 0)
            self.Bottom2:SetVertexColor(1, 1, 1, 0)
            self.Bottom3:SetVertexColor(1, 1, 1, 0)
        end

        self.BottomCenter:SetAlpha(aa and (aa.duration or 0) > 0 and 1 or 0)
    end,

    [UnitEvent.UNIT_AURA] = SELF.Update,
    [UnitEvent.UNIT_DISPLAYPOWER] = SELF.Update,

    UpdateCast = function(self)
        local name, text, texture, startTimeMS, endTimeMS, isTradeSkill, castID, notInterruptible, spellId
            = UnitCastingInfo('player')
        if name == 'Arcane Blast' and (self.burdenOfPower or self.gloriousIncandescence) then
            self.CastAnim:ArcaneBlast(endTimeMS/1000 - GetTime())
        end
    end,

    -- [UnitEvent.UNIT_SPELLCAST_START] = SELF.UpdateCast,
    -- [UnitEvent.UNIT_SPELLCAST_DELAYED] = SELF.UpdateCast,
    -- [UnitEvent.UNIT_SPELLCAST_STOP] = SELF.UpdateCast,

    NetherPrecisionGlow = Texture
        .CENTER:CENTER()
        :Size(210, 210)
        :Texture 'Interface/AddOns/SilverUI/art/arcane/outwardglow',

    [Hook.Update] = function(self)
        local netherPrecision = C_UnitAuras.GetAuraDataBySpellName('player', 'Nether Precision') -- blast/barrage +20%
        self.NetherPrecisionGlow:SetVertexColor(0, 0, 0, 0)
        if netherPrecision then
            self.NetherPrecisionGlow:SetVertexColor(0.5, 1, 0.5, 1)
            if netherPrecision.applications > 1 then
                self.NetherPrecisionGlow:SetVertexColor(0.5, 1, 0.5, 0.8)
            end
        end
    end,

    HarmonyLine = Texture
        .CENTER:CENTER()
        :Size(128, 5)
        :Texture 'Interface/AddOns/SilverUI/art/arcane/line',

    TopMask = MaskTexture
        .BOTTOM:CENTER()
        :Size(128*2, 64*2)
        :Texture('Interface/AddOns/SilverUI/art/arcane/whiterect', 'CLAMPTOBLACKADDITIVE', 'CLAMPTOBLACKADDITIVE'),

    Top1 = Texture
        .CENTER:CENTER(0, -0*QUACK)
        :Size(128, 128)
        :Texture 'Interface/AddOns/SilverUI/art/arcane/dumb2'
        :BlendMode 'ADD'
        :AddMaskTexture(PARENT.TopMask),

    Top2 = Texture
        .CENTER:CENTER(0, -1*QUACK)
        :Size(128, 128)
        :Texture 'Interface/AddOns/SilverUI/art/arcane/dumb2'
        :BlendMode 'ADD'
        :AddMaskTexture(PARENT.TopMask),

    Top3 = Texture
        .CENTER:CENTER(0, -2*QUACK)
        :Size(128, 128)
        :Texture 'Interface/AddOns/SilverUI/art/arcane/dumb2'
        :BlendMode 'ADD'
        :AddMaskTexture(PARENT.TopMask),

    Top4 = Texture
        .CENTER:CENTER(0, -3*QUACK)
        :Size(128, 128)
        :Texture 'Interface/AddOns/SilverUI/art/arcane/dumb2'
        :BlendMode 'ADD'
        :AddMaskTexture(PARENT.TopMask),

    Top5 = Texture
        .CENTER:CENTER(0, -4*QUACK)
        :Size(128, 128)
        :Texture 'Interface/AddOns/SilverUI/art/arcane/dumb2'
        :BlendMode 'ADD'
        :AddMaskTexture(PARENT.TopMask),

    TopCircle1 = Texture
        .CENTER:CENTER(0, 4*QUACK)
        :Size(16, 16)
        :Texture 'Interface/AddOns/SilverUI/art/arcane/dumbcirclesmall'
        :BlendMode 'ADD'
        :AddMaskTexture(PARENT.TopMask),

    Top1Glow = Texture
        .CENTER:CENTER(0, -0*QUACK)
        :Size(128, 128)
        :Texture 'Interface/AddOns/SilverUI/art/arcane/dumb2glow'
        :BlendMode 'ADD'
        :AddMaskTexture(PARENT.TopMask),

    Top1Glow2 = Texture
        .CENTER:CENTER(0, -0*QUACK)
        :Size(128, 128)
        :SetVertexColor(0.5, 0, 1, 1)
        :Texture 'Interface/AddOns/SilverUI/art/arcane/dumb2glow'
        :BlendMode 'ADD'
        :AddMaskTexture(PARENT.TopMask),

    ArcaneSoulAnim = AnimationGroup {
        translate = Animation.Translation
            :Target(PARENT:GetParent().Top1Glow2)
            :Offset(0, -4*QUACK)
            :SetDuration(6)
    }:Play(true),

    CastAnim = AnimationGroup {
        ArcaneBlast = function(self, duration)
            self.rotateGlow:SetDuration(duration)
            self.scaleGlow:SetDuration(duration)
            self.rotateTop1:SetDuration(duration)
            self.scaleTop1:SetDuration(duration)
            self:Play()
        end,

        rotateGlow = Animation.Rotation
            :Duration(1)
            :Target(PARENT:GetParent().Top1Glow)
            :Degrees(45),
        scaleGlow = Animation.Scale
            :Duration(1)
            :Target(PARENT:GetParent().Top1Glow)
            :Scale(0.5, 0.5),
        rotateTop1 = Animation.Rotation
            :Duration(1)
            :Target(PARENT:GetParent().Top1)
            :Degrees(45),
        scaleTop1 = Animation.Scale
            :Duration(1)
            :Target(PARENT:GetParent().Top1)
            :Scale(0.5, 0.5),
    },

    BottomMask = MaskTexture
        .TOP:CENTER()
        :Size(128, 64)
        :Texture('Interface/AddOns/SilverUI/art/arcane/whiterect', 'CLAMPTOBLACKADDITIVE', 'CLAMPTOBLACKADDITIVE'),

    BottomTriangle = Texture
        .CENTER:CENTER(0, -0*QUACK)
        :Size(128, 128)
        :Texture 'Interface/AddOns/SilverUI/art/arcane/dumb2'
        :BlendMode 'ADD'
        :AddMaskTexture(PARENT.BottomMask),

    BottomTriangleGlow = Texture
        .CENTER:CENTER(0, -0*QUACK)
        :Size(128, 128)
        :Texture 'Interface/AddOns/SilverUI/art/arcane/dumb2glow'
        :BlendMode 'ADD'
        :AddMaskTexture(PARENT.BottomMask),

    BottomTriangleGlow2 = Texture
        .CENTER:CENTER(0, -0*QUACK)
        :Size(128, 128)
        :Texture 'Interface/AddOns/SilverUI/art/arcane/dumb2glow'
        :BlendMode 'ADD'
        :AddMaskTexture(PARENT.BottomMask),

    IntuitionAnim = AnimationGroup {
        translate = Animation.Translation
            :Target(PARENT:GetParent().BottomTriangleGlow2)
            :Offset(0, 4*QUACK)
            :SetDuration(6)
            :Smoothing 'IN'
    }:Play(true),

    Bottom1 = Texture
        .CENTER:CENTER(0, -0*QUACK)
        :Size(128, 128)
        :Texture 'Interface/AddOns/SilverUI/art/arcane/dumbcircle'
        :BlendMode 'ADD'
        :VertexColor(0.7, 0.4, 0, 1)
        :AddMaskTexture(PARENT.BottomMask),

    Bottom2 = Texture
        .CENTER:CENTER(0, -0*QUACK)
        :Size(128, 128)
        :Scale(0.8)
        :Texture 'Interface/AddOns/SilverUI/art/arcane/dumbcircle'
        :BlendMode 'ADD'
        :VertexColor(0.7, 0.4, 0, 1)
        :AddMaskTexture(PARENT.BottomMask),

    Bottom3 = Texture
        .CENTER:CENTER(0, -0*QUACK)
        :Size(128, 128)
        :Scale(0.8*0.8)
        :Texture 'Interface/AddOns/SilverUI/art/arcane/dumbcircle'
        :BlendMode 'ADD'
        :VertexColor(0.7, 0.4, 0, 1)
        :AddMaskTexture(PARENT.BottomMask),

    BottomCenter = Texture
        .CENTER:CENTER()
        :Size(128, 128)
        :Scale(0.3)
        :Texture 'Interface/AddOns/SilverUI/art/arcane/circle'
        :BlendMode 'ADD'
        :VertexColor(0.7, 0.4, 0, 1)
        :AddMaskTexture(PARENT.BottomMask),

    -- Top6 = Texture
    --     .BOTTOM:TOP(0, -50 -6*QUACK)
    --     :Size(128, 128)
    --     :Texture 'Interface/AddOns/SilverUI/art/arcane/dumb2'
    --     :TexCoord(0, 1, 0, 1),

    TopLeft = Texture
        .BOTTOMRIGHT:CENTER()
        :Size(128, 128)
        :Texture 'Interface/AddOns/SilverUI/art/arcane/dumb'
        :TexCoord(0, 0.5, 0, 0.5)
        :Alpha(0),

    TopRight = Texture
        .BOTTOMLEFT:CENTER()
        :Size(128, 128)
        :Texture 'Interface/AddOns/SilverUI/art/arcane/dumb'
        :TexCoord(0.5, 1, 0, 0.5)
        :Alpha(0),

}.new(nil, 'bimmlbomml')




