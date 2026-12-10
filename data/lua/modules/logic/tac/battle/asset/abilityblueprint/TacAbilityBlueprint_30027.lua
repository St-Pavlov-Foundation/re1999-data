-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_30027.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_30027", package.seeall)

local TacAbilityBlueprint_30027 = class("TacAbilityBlueprint_30027", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_30027:ctor(abilityDefine)
	TacAbilityBlueprint_30027.super.ctor(self, abilityDefine)

	self._targetFilter = {
		relation = TacGasAssetEnum.TargetRelation.Enemy
	}
	self._targets = {}
end

function TacAbilityBlueprint_30027:createBlueprint()
	return self:createTimelineBlueprint({
		[TacBattleAssetEnum.TimelineNotify.PlayCue] = self._playAreaCue,
		[TacBattleAssetEnum.TimelineNotify.Main] = self._applyEffects
	})
end

function TacAbilityBlueprint_30027:_playAreaCue(context)
	local abilityContext = context.context
	local caster = abilityContext.caster
	local abilityDefine = self.abilityDefine
	local targetArea = abilityDefine:getLevelAsset(abilityContext.spec.level).targetArea

	caster.cue:playCue(abilityDefine.areaCueType, targetArea.shape.radius, targetArea.offsetX)
end

function TacAbilityBlueprint_30027:_applyEffects(context)
	local abilityContext = context.context
	local caster = abilityContext.caster

	caster.world.camera:shake(0.3, 0.5, 1)

	local abilityDefine = self.abilityDefine
	local query = caster.world.targetQuery
	local levelAsset = abilityDefine:getLevelAsset(abilityContext.spec.level)
	local x, y, z = caster.data:getPosition()
	local forwardX = caster:getForwardX()
	local targets = self._targets or {}

	self._targets = nil

	query:collectArea(caster.data.campId, levelAsset.targetArea, x, z, forwardX, self._targetFilter, targets)

	if #targets > 0 then
		local effectSpec = self:createDamageEffectSpec(40001, caster, TacGasAssetEnum.Attribute.Attack, levelAsset.damagePower)

		for index = 1, #targets do
			local target = targets[index]

			if query:isAlive(target) then
				caster.effect:applyEffectSpecToTarget(effectSpec, target)
			end
		end
	end

	tabletool.clear(targets)

	self._targets = targets
end

return TacAbilityBlueprint_30027
