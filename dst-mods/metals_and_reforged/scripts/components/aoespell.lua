-- MAM aoespell: superconjunto compativel da API vanilla.
-- Este arquivo sombreia scripts/components/aoespell.lua do jogo; sem
-- SetSpellFn/spellfn, qualquer outro mod (ou prefab vanilla) que use a
-- API de magia crasha com "attempt to call method 'SetSpellFn' (a nil
-- value)".
-- Contrato (revisao cruzada PR #96):
--   * spellfn definido  -> caminho VANILLA exato (CanCast/CastSpell
--     identicos ao scripts.zip do servidor), um unico callback.
--   * spellfn nil e aoe_cast definido -> caminho MAM (Forge):
--     rechargeable gate, reticule_spawner, evento "aoe_casted".
--   * Ambos definidos -> so spellfn executa (nunca os dois).
local AOESpell = Class(function(self, inst)
    self.inst = inst
    self.spell_type = nil
    self.aoe_cast = nil
    self.spellfn = nil
end)

function AOESpell:SetAOESpell(fn)
    self.aoe_cast = fn
end

function AOESpell:SetSpellFn(fn)
    self.spellfn = fn
end

function AOESpell:CastSpell(doer, pos)
    local success, reason = true, nil
    if self.spellfn ~= nil then
        success, reason = self.spellfn(self.inst, doer, pos)
        if success == nil and reason == nil then
            success = true
        end
    elseif self.aoe_cast ~= nil then
        if self.inst.components.reticule_spawner ~= nil then
            self.inst.components.reticule_spawner:Spawn(pos)
        end
        self.aoe_cast(self.inst, doer, pos)
        self.inst:PushEvent("aoe_casted", { caster = doer, pos = pos })
    end
    if doer ~= nil and doer:IsValid() then
        doer:PushEvent("oncastaoespell", { item = self.inst, pos = pos, success = success })
    end
    return success, reason
end

function AOESpell:CanCast(doer, pos)
    if self.spellfn == nil and self.aoe_cast == nil then
        return false
    end
    if self.inst.components.spellbook ~= nil then
        if not self.inst.components.spellbook:CanBeUsedBy(doer) then
            return false
        elseif self.inst.components.inventoryitem ~= nil then
            if self.inst.components.inventoryitem:GetGrandOwner() ~= doer then
                return false
            elseif self.inst.components.fueled ~= nil and self.inst.components.fueled:IsEmpty() then
                return false
            end
        elseif self.inst.isplayer then
            if self.inst ~= doer then
                return false
            end
        else
            return false
        end
    end
    local aoetargeting = self.inst.components.aoetargeting
    if self.spellfn == nil then
        -- Caminho MAM: gate rechargeable + passabilidade (Forge).
        if aoetargeting ~= nil and not aoetargeting:IsEnabled() then
            return false
        end
        local x, y, z = pos:Get()
        return self.inst.components.rechargeable ~= nil
            and self.inst.components.rechargeable:IsCharged()
            and (aoetargeting ~= nil and aoetargeting.alwaysvalid
                or TheWorld.Map:IsPassableAtPoint(x, y, z)
                    and not TheWorld.Map:IsGroundTargetBlocked(pos))
    end
    -- Caminho vanilla exato.
    local alwayspassable, allowwater, deployradius, allowriding
    if aoetargeting ~= nil then
        if not aoetargeting:IsEnabled() then
            return false
        end
        alwayspassable = aoetargeting.alwaysvalid
        allowwater = aoetargeting.allowwater
        deployradius = aoetargeting.deployradius
        allowriding = aoetargeting.allowriding
    end
    if not allowriding and doer ~= nil and doer.components.rider ~= nil
        and doer.components.rider:IsRiding() then
        return false
    end
    return TheWorld.Map:CanCastAtPoint(pos, alwayspassable, allowwater, deployradius)
end

function AOESpell:SetSpellType(spell_type)
    self.spell_type = spell_type
end

function AOESpell:OnSpellCast(doer, targets, projectiles)
    self.casting = false
    doer:PushEvent("spell_complete", {
        weapon = self.inst,
        spell_type = self.spell_type,
        targets = targets,
        projectiles = projectiles,
    })
end

return AOESpell
