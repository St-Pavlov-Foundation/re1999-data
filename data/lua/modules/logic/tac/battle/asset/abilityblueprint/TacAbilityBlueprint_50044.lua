-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_50044.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_50044", package.seeall)

local TacAbilityBlueprint_50044 = class("TacAbilityBlueprint_50044", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_50044:createBlueprint()
	local defeatedNode = QBPNode_EventEntry_Ability.New(TacBattleEvent.OnActorDefeated_TacBattle, false)

	defeatedNode:next(QBPNode_Action.New(self, self._onActorDefeated, QBPEnum.ActionMode.Context))

	return defeatedNode
end

function TacAbilityBlueprint_50044:_onActorDefeated(context, eventParams)
	local target, isPursuitLandingDamage = eventParams[1], eventParams[2]
	local caster = context.context.caster

	if isPursuitLandingDamage or not target.data:isEnemy(caster.data.campId) or not caster.health:isAlive() then
		return
	end

	local nextTarget = caster.world.targetQuery:findBest(caster, self.abilityDefine.killTargetSelection)

	if not nextTarget then
		return
	end

	local x, z = caster.data:getPositionXZ()
	local targetX, targetZ = nextTarget.data:getPositionXZ()
	local dx, dz = targetX - x, targetZ - z
	local distance = math.sqrt(dx * dx + dz * dz)
	local ratio = distance > 0 and math.max(0, 1 - (caster.shape.radius + nextTarget.shape.radius) / distance) or 0

	caster.move:stopMove()
	caster.data:setPositionXZ(x + dx * ratio, z + dz * ratio)
	caster.data:setDirection(targetX - caster.data.x)
	caster.ai:setPreferredTargetUid(nextTarget.data.uid)

	local effectSpec = caster.effect:createEffectSpec(41005, self.abilityDefine)

	caster.effect:applyEffectSpecToSelf(effectSpec)

	if caster.tag:hasTag(TacGasAssetEnum.Tag.AssassinLandingDamage) then
		local teleportSpec = caster.abilitySystem:getAbilitySpec(30006)

		if teleportSpec then
			local teleport = TacBattleConfig.instance:getAbilityBlueprint(teleportSpec.abilityId, teleportSpec.abilityDefine)

			teleport:applyLandingDamage(caster, teleportSpec.level, TacGasAssetEnum.Tag.AssassinPursuitLandingDamage)
		end
	end
end

return TacAbilityBlueprint_50044
