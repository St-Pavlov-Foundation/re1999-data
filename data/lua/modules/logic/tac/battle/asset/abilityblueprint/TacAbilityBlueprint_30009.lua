-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_30009.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_30009", package.seeall)

local TacAbilityBlueprint_30009 = class("TacAbilityBlueprint_30009", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_30009:ctor(abilityDefine)
	TacAbilityBlueprint_30009.super.ctor(self, abilityDefine)

	self._spawnParams = TacProjectileSpawnParams.New()
	self._spawnParams.projectileType = abilityDefine.healProjectile.projectileType
	self._targetUids = {}
end

function TacAbilityBlueprint_30009:createBlueprint()
	return self:createTimelineBlueprint({
		[TacBattleAssetEnum.TimelineNotify.Main] = self._launchHealProjectiles
	})
end

function TacAbilityBlueprint_30009:_launchHealProjectiles(context)
	local abilityContext = context.context
	local caster = abilityContext.caster
	local define = self.abilityDefine
	local query = caster.world.targetQuery
	local range = define:getRange(abilityContext.spec.level, caster)
	local maxTargets = caster.tag:hasTag(TacGasAssetEnum.Tag.PriestTwinHeal) and 2 or 1
	local reservationKey = define.reservationKey
	local targetUids = self._targetUids
	local targetCount = 0

	for index = 1, maxTargets do
		local target = query:findBest(caster, define.targetSelection, range)

		if not target then
			break
		end

		local uid = target.data.uid

		query:reserveTarget(reservationKey, uid)

		targetCount = targetCount + 1
		targetUids[targetCount] = uid
	end

	if targetCount == 0 then
		return
	end

	abilityContext.targetUid = targetUids[1]

	local healSpec = self:_createHealEffectSpec(context)
	local protectionSpec

	if maxTargets > 1 then
		local durationS = define:getLevelAsset(abilityContext.spec.level).protectionDurationS

		protectionSpec = caster.effect:createEffectSpec(42016, define, durationS)

		protectionSpec:addReference()
	end

	healSpec:addReference()

	for index = 1, targetCount do
		local targetUid = targetUids[index]

		targetUids[index] = nil

		if context.isDispose or caster.isDispose then
			query:releaseTarget(reservationKey, targetUid)
		else
			self:_spawnHealProjectile(caster, query, reservationKey, targetUid, healSpec, protectionSpec)
		end
	end

	healSpec:removeReference()

	if protectionSpec then
		protectionSpec:removeReference()
	end
end

function TacAbilityBlueprint_30009:_spawnHealProjectile(caster, query, reservationKey, targetUid, healSpec, protectionSpec)
	local hitExecutor = caster.world.tacPoolMgr.abilityHitExecutorPool:get(nil, healSpec)

	hitExecutor:setExtraTargetEffectSpec(protectionSpec)
	hitExecutor:setTargetReservation(query, reservationKey, targetUid)

	local spawnParams = self._spawnParams

	spawnParams.sourceUid = caster.data.uid
	spawnParams.targetUid = targetUid
	spawnParams.hitCallback = hitExecutor.executeHealIfInjured
	spawnParams.hitCallbackObj = hitExecutor
	spawnParams.hitExecutor = hitExecutor

	caster.world.projectileMgr:spawnProjectile(spawnParams)

	spawnParams.hitCallback = nil
	spawnParams.hitCallbackObj = nil
	spawnParams.hitExecutor = nil
end

function TacAbilityBlueprint_30009:_createHealEffectSpec(context)
	local abilityContext = context.context
	local caster = abilityContext.caster
	local abilityDefine = self.abilityDefine
	local levelAsset = abilityDefine:getLevelAsset(abilityContext.spec.level)
	local effectSpec = caster.effect:createEffectSpec(40003, abilityDefine)

	effectSpec.cues = abilityDefine.healCues

	effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.HealSourceValue, caster.attr:getValue(TacGasAssetEnum.Attribute.MaxHp))

	local healPower = levelAsset.healPower

	if caster.tag:hasTag(TacGasAssetEnum.Tag.PriestTwinHeal) then
		healPower = healPower * levelAsset.twinHealMultiplier
	end

	effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.HealPower, healPower)

	if caster.tag:hasTag(TacGasAssetEnum.Tag.PriestMedicalAidTraining) then
		effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.HealLowHpThreshold, levelAsset.lowHpThreshold)
		effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.HealLowHpBonus, levelAsset.lowHpHealBonus)
	end

	return effectSpec
end

return TacAbilityBlueprint_30009
