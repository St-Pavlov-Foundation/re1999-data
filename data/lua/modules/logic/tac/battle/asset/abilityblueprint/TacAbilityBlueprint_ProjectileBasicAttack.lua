-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_ProjectileBasicAttack.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_ProjectileBasicAttack", package.seeall)

local TacAbilityBlueprint_ProjectileBasicAttack = class("TacAbilityBlueprint_ProjectileBasicAttack", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_ProjectileBasicAttack:ctor(abilityDefine)
	TacAbilityBlueprint_ProjectileBasicAttack.super.ctor(self, abilityDefine)

	self._spawnParams = TacProjectileSpawnParams.New()
end

function TacAbilityBlueprint_ProjectileBasicAttack:createBlueprint()
	return self:createTimelineBlueprint({
		[TacBattleAssetEnum.TimelineNotify.Main] = self._launchBasicAttackProjectiles
	}, self._getBasicAttackPlaySpeed)
end

function TacAbilityBlueprint_ProjectileBasicAttack:_launchBasicAttackProjectiles(context)
	local abilityContext = context.context
	local actor = abilityContext.caster
	local targetActor = actor.world.targetQuery:getAliveActor(abilityContext.targetUid)

	if not targetActor then
		return
	end

	self:_spawnBasicAttackProjectile(abilityContext, targetActor.data.uid)
end

function TacAbilityBlueprint_ProjectileBasicAttack:_spawnBasicAttackProjectile(abilityContext, targetUid, hitExecutor)
	local actor = abilityContext.caster
	local abilityDefine = self.abilityDefine
	local projectileConfig = abilityDefine.basicAttackProjectile

	if not hitExecutor then
		local damageSpec = self:createDamageEffectSpec(40001, actor, TacGasAssetEnum.Attribute.Attack, abilityDefine:getLevelAsset(abilityContext.spec.level).damagePower)

		hitExecutor = actor.world.tacPoolMgr.abilityHitExecutorPool:get(nil, damageSpec)
	end

	local spawnParams = self._spawnParams

	spawnParams.projectileType = projectileConfig.projectileType
	spawnParams.sourceUid = actor.data.uid
	spawnParams.targetUid = targetUid
	spawnParams.hitCallback = hitExecutor.execute
	spawnParams.hitCallbackObj = hitExecutor
	spawnParams.hitExecutor = hitExecutor

	actor.world.projectileMgr:spawnProjectile(spawnParams)

	spawnParams.hitCallback = nil
	spawnParams.hitCallbackObj = nil
	spawnParams.hitExecutor = nil
end

return TacAbilityBlueprint_ProjectileBasicAttack
