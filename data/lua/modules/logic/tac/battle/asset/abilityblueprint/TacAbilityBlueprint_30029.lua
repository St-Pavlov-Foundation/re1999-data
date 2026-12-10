-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_30029.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_30029", package.seeall)

local TacAbilityBlueprint_30029 = class("TacAbilityBlueprint_30029", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_30029:ctor(abilityDefine)
	TacAbilityBlueprint_30029.super.ctor(self, abilityDefine)

	self._targetFilter = {
		relation = TacGasAssetEnum.TargetRelation.Enemy
	}
	self._targets = {}
end

function TacAbilityBlueprint_30029:createBlueprint()
	return self:createTimelineBlueprint({
		[TacBattleAssetEnum.TimelineNotify.Main] = self._applyEffects
	})
end

function TacAbilityBlueprint_30029:_applyEffects(context)
	local abilityContext = context.context
	local caster = abilityContext.caster
	local abilityDefine = self.abilityDefine
	local query = caster.world.targetQuery
	local targetActor = query:getAliveActor(abilityContext.targetUid)

	if not targetActor then
		return
	end

	local x, y, z = targetActor.data:getPosition()
	local targetArea = abilityDefine:getLevelAsset(abilityContext.spec.level).targetArea
	local targets = self._targets or {}

	self._targets = nil

	query:collectArea(caster.data.campId, targetArea, x, z, caster:getForwardX(), self._targetFilter, targets)

	if #targets > 0 then
		local effectSpec = caster.effect:createEffectSpec(42004, abilityDefine)

		for index = 1, #targets do
			local target = targets[index]

			if query:isAlive(target) then
				caster.effect:applyEffectSpecToTarget(effectSpec, target)
			end
		end
	end

	tabletool.clear(targets)

	self._targets = targets

	caster.world.cueSystem:playCue(abilityDefine.areaCueType, x, y, z, targetArea.shape.radius)
end

return TacAbilityBlueprint_30029
