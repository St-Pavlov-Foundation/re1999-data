-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_50071.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_50071", package.seeall)

local TacAbilityBlueprint_50071 = class("TacAbilityBlueprint_50071", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_50071:createBlueprint()
	local node = QBPNode_EventEntry_Ability.New(TacBattleEvent.OnAbilityActivated_TacBattle, false)

	node:next(QBPNode_Action.New(self, self._onAttack, QBPEnum.ActionMode.Context))

	return node
end

function TacAbilityBlueprint_50071:_onAttack(context, eventParams)
	local caster = context.context.caster

	if eventParams[1].spec ~= caster.abilitySystem.basicAttackSpec then
		return
	end

	for _, spec in ipairs(caster.abilitySystem:getAbilitySpecsByPriority()) do
		if spec.abilityId == 30024 then
			spec:reduceCooldown(self.abilityDefine:getLevelAsset(context.context.spec.level).cooldownReductionS)

			return
		end
	end
end

return TacAbilityBlueprint_50071
