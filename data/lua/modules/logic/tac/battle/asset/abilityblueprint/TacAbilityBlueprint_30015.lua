-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_30015.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_30015", package.seeall)

local TacAbilityBlueprint_30015 = class("TacAbilityBlueprint_30015", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_30015:ctor(abilityDefine)
	TacAbilityBlueprint_30015.super.ctor(self, abilityDefine)

	self._spawnParams = TacProjectileSpawnParams.New()
	self._spawnParams.projectileType = abilityDefine.piercingProjectile.projectileType
	self._spawnParams.mustHitTarget = false
end

function TacAbilityBlueprint_30015:createBlueprint()
	return self:createTimelineBlueprint({
		[TacBattleAssetEnum.TimelineNotify.Main] = self._launchPiercingProjectile
	})
end

function TacAbilityBlueprint_30015:_launchPiercingProjectile(context)
	local abilityContext = context.context

	if not abilityContext.targetDirectionX then
		return
	end

	local caster = abilityContext.caster
	local abilityDefine = self.abilityDefine
	local distance = abilityDefine:getRange(abilityContext.spec.level, caster)
	local levelAsset = abilityDefine:getLevelAsset(abilityContext.spec.level)
	local damageSpec = self:createDamageEffectSpec(40001, caster, TacGasAssetEnum.Attribute.Attack, levelAsset.damagePower)
	local damageDecayFactor = 0

	if not caster.tag:hasTag(TacGasAssetEnum.Tag.ArcherPiercingTraining) then
		damageDecayFactor = levelAsset.damageDecayFactor
	end

	local hitExecutor = self:createHitExecutor(caster, damageSpec, damageDecayFactor)

	if caster.tag:hasTag(TacGasAssetEnum.Tag.ArcherDistanceTraining) then
		hitExecutor:setDistanceBonus(caster, 10, 0.15)
	end

	local x, y, z = caster.data:getPosition()
	local spawnParams = self._spawnParams

	spawnParams.sourceUid = caster.data.uid
	spawnParams.targetX = x + abilityContext.targetDirectionX * distance
	spawnParams.targetY = y
	spawnParams.targetZ = z + abilityContext.targetDirectionZ * distance
	spawnParams.pierceCount = abilityDefine:getPierceCount(abilityContext.spec.level, caster)
	spawnParams.hitCallback = hitExecutor.execute
	spawnParams.hitCallbackObj = hitExecutor
	spawnParams.hitExecutor = hitExecutor

	caster.world.projectileMgr:spawnProjectile(spawnParams)

	spawnParams.hitCallback = nil
	spawnParams.hitCallbackObj = nil
	spawnParams.hitExecutor = nil
end

return TacAbilityBlueprint_30015
