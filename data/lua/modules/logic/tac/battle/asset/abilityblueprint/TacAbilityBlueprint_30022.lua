-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_30022.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_30022", package.seeall)

local TacAbilityBlueprint_30022 = class("TacAbilityBlueprint_30022", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_30022:ctor(abilityDefine)
	TacAbilityBlueprint_30022.super.ctor(self, abilityDefine)

	self._spawnParams = TacProjectileSpawnParams.New()
	self._spawnParams.projectileType = abilityDefine.nightmareProjectile.projectileType
	self._spawnParams.mustHitTarget = false
	self._spawnParams.pierceCount = math.huge
end

function TacAbilityBlueprint_30022:createBlueprint()
	return self:createTimelineBlueprint({
		[TacBattleAssetEnum.TimelineNotify.Main] = self._launchNightmareProjectile
	})
end

function TacAbilityBlueprint_30022:_launchNightmareProjectile(context)
	local abilityContext = context.context

	if not abilityContext.targetDirectionX then
		return
	end

	local caster = abilityContext.caster
	local abilityDefine = self.abilityDefine
	local levelAsset = abilityDefine:getLevelAsset(abilityContext.spec.level)
	local effectSpec = caster.effect:createEffectSpec(42007, abilityDefine)

	effectSpec:setDuration(levelAsset.effectDurationS)
	effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.AttackReductionRate, levelAsset.attackReductionRate)
	effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.HealingReductionRate, levelAsset.healingReductionRate)

	local hitExecutor = caster.world.tacPoolMgr.abilityHitExecutorPool:get(nil, effectSpec)

	if caster.tag:hasTag(TacGasAssetEnum.Tag.WarlockNightmareRoot) then
		local rootSpec = caster.effect:createEffectSpec(42004, abilityDefine, levelAsset.rootDurationS)

		hitExecutor:setExtraTargetEffectSpec(rootSpec)
	end

	local x, y, z = caster.data:getPosition()
	local spawnParams = self._spawnParams

	spawnParams.sourceUid = caster.data.uid
	spawnParams.targetX = x + abilityContext.targetDirectionX * levelAsset.range
	spawnParams.targetY = y
	spawnParams.targetZ = z + abilityContext.targetDirectionZ * levelAsset.range
	spawnParams.hitCallback = hitExecutor.execute
	spawnParams.hitCallbackObj = hitExecutor
	spawnParams.hitExecutor = hitExecutor

	caster.world.projectileMgr:spawnProjectile(spawnParams)

	spawnParams.hitCallback = nil
	spawnParams.hitCallbackObj = nil
	spawnParams.hitExecutor = nil
end

return TacAbilityBlueprint_30022
