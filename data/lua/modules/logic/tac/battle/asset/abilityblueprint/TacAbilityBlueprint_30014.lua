-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_30014.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_30014", package.seeall)

local TacAbilityBlueprint_30014 = class("TacAbilityBlueprint_30014", TacAbilityBlueprint_ProjectileBasicAttack)

function TacAbilityBlueprint_30014:ctor(abilityDefine)
	TacAbilityBlueprint_30014.super.ctor(self, abilityDefine)

	self._splitFilter = {
		relation = TacGasAssetEnum.TargetRelation.Enemy
	}
end

function TacAbilityBlueprint_30014:createBlueprint()
	return self:createTimelineBlueprint({
		[TacBattleAssetEnum.TimelineNotify.Projectile] = self._onProjectileNotify
	}, self._getBasicAttackPlaySpeed)
end

function TacAbilityBlueprint_30014:_onProjectileNotify(context, shotIndex)
	if shotIndex == 1 then
		self:_launchBasicAttackProjectiles(context)
	else
		self:_spawnNextBasicAttackProjectile(context, shotIndex - 1)
	end
end

function TacAbilityBlueprint_30014:_launchBasicAttackProjectiles(context)
	local abilityContext = context.context
	local actor = abilityContext.caster
	local query = actor.world.targetQuery
	local primaryTarget = query:getAliveActor(abilityContext.targetUid)

	if not primaryTarget then
		return
	end

	local splitSpec = actor.abilitySystem:getAbilitySpecByTag(TacGasAssetEnum.Tag.ArcherSplitArrowAbility)

	if splitSpec and math.random() < splitSpec.abilityDefine:getSplitTriggerRate(splitSpec.level, actor) then
		local attackRange = actor.attr:getValue(TacGasAssetEnum.Attribute.AttackRange)
		local filter = self._splitFilter

		filter.excludedUid = primaryTarget.data.uid

		local targets = query:collectCircle(actor.data.campId, actor.data.x, actor.data.z, attackRange, filter, self.abilityDefine.basicAttackProjectile.splitCount)

		if #targets > 0 then
			local targetUids = {}

			for index = 1, #targets do
				targetUids[index] = targets[index].data.uid
			end

			local dataMap = context.handler.dataMap

			dataMap.splitSpec = splitSpec
			dataMap.splitTargetUids = targetUids
		end
	end

	self:_spawnArrow(context, primaryTarget, nil)
end

function TacAbilityBlueprint_30014:_spawnNextBasicAttackProjectile(context, index)
	local dataMap = context.handler.dataMap
	local targetUids = dataMap.splitTargetUids

	if not targetUids then
		return
	end

	local query = context.context.caster.world.targetQuery

	while index <= #targetUids do
		local target = query:getAliveActor(targetUids[index])

		if target then
			self:_spawnArrow(context, target, dataMap.splitSpec)

			return
		end

		table.remove(targetUids, index)
	end
end

function TacAbilityBlueprint_30014:_spawnArrow(context, target, splitSpec)
	local abilityContext = context.context
	local actor = abilityContext.caster
	local damageSpec = self:createDamageEffectSpec(40001, actor, TacGasAssetEnum.Attribute.Attack, self.abilityDefine:getLevelAsset(abilityContext.spec.level).damagePower)
	local healSpec

	if splitSpec then
		local levelAsset = splitSpec.abilityDefine:getLevelAsset(splitSpec.level)

		damageSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.DamageMultiplier, levelAsset.splitDamageMultiplier)

		if actor.tag:hasTag(TacGasAssetEnum.Tag.ArcherSplitTraining) then
			damageSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.DamageTargetMaxHpRate, levelAsset.trainingDamageMaxHpRate)

			healSpec = actor.world.gameplayAbilitySystem:createEffectSpec(splitSpec.abilityDefine.effectDefines.splitHeal, actor, splitSpec.abilityDefine)

			healSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.HealPower, levelAsset.trainingHealMaxHpRate)
		end
	end

	local hitExecutor = self:createHitExecutor(actor, damageSpec, 0, healSpec)

	if actor.tag:hasTag(TacGasAssetEnum.Tag.ArcherDistanceTraining) then
		hitExecutor:setDistanceBonus(actor, 10, 0.15)
	end

	self:_spawnBasicAttackProjectile(abilityContext, target.data.uid, hitExecutor)
end

return TacAbilityBlueprint_30014
