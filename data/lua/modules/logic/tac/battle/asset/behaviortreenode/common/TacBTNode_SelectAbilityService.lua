-- chunkname: @modules/logic/tac/battle/asset/behaviortreenode/common/TacBTNode_SelectAbilityService.lua

module("modules.logic.tac.battle.asset.behaviortreenode.common.TacBTNode_SelectAbilityService", package.seeall)

local TacBTNode_SelectAbilityService = class("TacBTNode_SelectAbilityService", QBTNode_Service)

function TacBTNode_SelectAbilityService:ctor(name, interval, randomDeviation)
	TacBTNode_SelectAbilityService.super.ctor(self, name, interval, randomDeviation)

	self.tickGroup = QBTDefine.TickGroup.PrePhysics
	self.callTickOnSearchStart = true
end

function TacBTNode_SelectAbilityService:onTick(context, dt)
	local key = TacBattleEnum.BlackboardKey

	if not context:get(key.CombatAIEnabled) or context:get(key.AbilitySpec) then
		return
	end

	local actor = context.owner.parent

	for _, spec in ipairs(actor.abilitySystem:getAbilitySpecsByPriority()) do
		local canActivate, targetUid = spec:canActivateAbility(actor)

		if canActivate then
			context:set(key.AbilityTargetUid, targetUid)
			context:set(key.AbilitySpec, spec)

			return
		end
	end
end

function TacBTNode_SelectAbilityService:onFinish(context)
	local key = TacBattleEnum.BlackboardKey

	context:set(key.AbilitySpec, nil)
	context:set(key.AbilityTargetUid, nil)
end

return TacBTNode_SelectAbilityService
