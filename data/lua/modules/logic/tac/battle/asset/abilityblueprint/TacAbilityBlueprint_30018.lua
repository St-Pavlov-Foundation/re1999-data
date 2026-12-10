-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_30018.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_30018", package.seeall)

local TacAbilityBlueprint_30018 = class("TacAbilityBlueprint_30018", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_30018:ctor(abilityDefine)
	TacAbilityBlueprint_30018.super.ctor(self, abilityDefine)

	self._extraTargetSelection = abilityDefine.extraEffectTag and tabletool.copy(abilityDefine.targetSelection) or nil
	self._spawnParams = {}
end

function TacAbilityBlueprint_30018:createBlueprint()
	return self:createTimelineBlueprint({
		[TacBattleAssetEnum.TimelineNotify.Main] = self._applyEffects
	})
end

function TacAbilityBlueprint_30018:_applyEffects(context)
	local abilityContext = context.context
	local caster = abilityContext.caster
	local abilityDefine = self.abilityDefine
	local query = caster.world.targetQuery
	local targetActor = query:getAliveActor(abilityContext.targetUid)

	if not targetActor then
		return
	end

	local x, y, z = targetActor.data:getPosition()
	local secondX, secondY, secondZ
	local level = abilityContext.spec.level
	local levelAsset = abilityDefine:getLevelAsset(level)
	local extraEffectTag = abilityDefine.extraEffectTag

	if extraEffectTag and caster.tag:hasTag(extraEffectTag) and math.random() < levelAsset.extraEffectChance then
		local selection = self._extraTargetSelection

		selection.excludedUid = targetActor.data.uid

		local range = abilityDefine:getRange(level, caster)
		local secondTarget = query:findBest(caster, selection, range, abilityDefine.includeTargetRadius)

		if secondTarget then
			secondX, secondY, secondZ = secondTarget.data:getPosition()
		end
	end

	local targetArea = levelAsset.targetArea

	if levelAsset.trainedIceArea and caster.tag:hasTag(TacGasAssetEnum.Tag.MageIceAreaTraining) then
		targetArea = levelAsset.trainedIceArea
	end

	local damageSpec = self:createDamageEffectSpec(40001, caster, TacGasAssetEnum.Attribute.Attack, levelAsset.damagePower / #levelAsset.impactTimesS)

	damageSpec.cues = abilityDefine.hitCues

	local statusSpec

	if levelAsset.statusDamagePower then
		statusSpec = self:createDamageEffectSpec(abilityDefine.statusEffectId, caster, TacGasAssetEnum.Attribute.Attack, levelAsset.statusDamagePower)
	else
		statusSpec = caster.effect:createEffectSpec(abilityDefine.statusEffectId, abilityDefine)
	end

	local forwardX = caster:getForwardX()
	local actorMgr = caster.world.actorMgr

	self:_spawnArea(actorMgr, x, y, z, forwardX, targetArea, levelAsset.impactTimesS, abilityDefine.areaCueType, damageSpec, statusSpec, 0)

	if secondX ~= nil then
		self:_spawnArea(actorMgr, secondX, secondY, secondZ, forwardX, targetArea, levelAsset.impactTimesS, abilityDefine.areaCueType, damageSpec, statusSpec, 0.06)
	end
end

function TacAbilityBlueprint_30018:_spawnArea(actorMgr, x, y, z, forwardX, targetArea, impactTimesS, cueType, damageSpec, statusSpec, impactTimeOffsetS)
	local spawnParams = self._spawnParams

	spawnParams.x, spawnParams.y, spawnParams.z = x, y, z
	spawnParams.forwardX = forwardX
	spawnParams.targetArea = targetArea
	spawnParams.impactTimesS = impactTimesS
	spawnParams.impactTimeOffsetS = impactTimeOffsetS
	spawnParams.cueType = cueType
	spawnParams.damageSpec = damageSpec
	spawnParams.statusSpec = statusSpec

	actorMgr:spawnMultiHitAreaActor(spawnParams)

	spawnParams.damageSpec = nil
	spawnParams.statusSpec = nil
	spawnParams.impactTimeOffsetS = nil
end

return TacAbilityBlueprint_30018
