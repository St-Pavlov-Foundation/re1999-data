-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_30006.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_30006", package.seeall)

local TacAbilityBlueprint_30006 = class("TacAbilityBlueprint_30006", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_30006:ctor(abilityDefine)
	TacAbilityBlueprint_30006.super.ctor(self, abilityDefine)

	self._enemyFilter = {
		relation = TacGasAssetEnum.TargetRelation.Enemy
	}
	self._targets = {}
end

function TacAbilityBlueprint_30006:createBlueprint()
	return self:createTimelineBlueprint({
		[TacBattleAssetEnum.TimelineNotify.Teleport] = self._teleport
	})
end

function TacAbilityBlueprint_30006:_teleport(context)
	local actor = context.context.caster
	local x, y, z = actor.data:getPosition()

	actor.data:setPosition(actor.world.mapMgr.mapCenter.x * 2 - x, y, z)
	actor.ai:setPreferredTargetUid(nil)

	if actor.tag:hasTag(TacGasAssetEnum.Tag.AssassinTeleportTraining) then
		local levelAsset = self.abilityDefine:getLevelAsset(context.context.spec.level)
		local effectSpec = actor.world.gameplayAbilitySystem:createEffectSpec(self.abilityDefine.effectDefines.teleportTraining, actor, self.abilityDefine)

		effectSpec:setDuration(levelAsset.trainingDurationS)
		effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.AttackBonus, levelAsset.trainingAttackBonus)
		actor.effect:applyEffectSpecToSelf(effectSpec)
	end

	if actor.tag:hasTag(TacGasAssetEnum.Tag.AssassinLandingDamage) then
		self:applyLandingDamage(actor, context.context.spec.level)
	end
end

function TacAbilityBlueprint_30006:applyLandingDamage(actor, level, damageTag)
	local levelAsset = self.abilityDefine:getLevelAsset(level)
	local query = actor.world.targetQuery
	local targets = self._targets or {}

	self._targets = nil

	query:collectCircle(actor.data.campId, actor.data.x, actor.data.z, levelAsset.landingRadius, self._enemyFilter, nil, targets)

	if #targets > 0 then
		local damage = self:createDamageEffectSpec(40001, actor, TacGasAssetEnum.Attribute.Attack, levelAsset.landingPower)

		if damageTag then
			damage.tags[damageTag] = true
		end

		for index = 1, #targets do
			local target = targets[index]

			if query:isAlive(target) then
				target.effect:applyEffectSpecToSelf(damage)
			end
		end
	end

	tabletool.clear(targets)

	self._targets = targets
end

return TacAbilityBlueprint_30006
