-- chunkname: @modules/logic/tac/battle/asset/behaviortreenode/common/TacBTNode_SelectTargetService.lua

module("modules.logic.tac.battle.asset.behaviortreenode.common.TacBTNode_SelectTargetService", package.seeall)

local TacBTNode_SelectTargetService = class("TacBTNode_SelectTargetService", QBTNode_Service)

function TacBTNode_SelectTargetService:ctor(name, interval, randomDeviation)
	TacBTNode_SelectTargetService.super.ctor(self, name, interval, randomDeviation)

	self.tickGroup = QBTDefine.TickGroup.PrePhysics
	self.callTickOnSearchStart = true
end

function TacBTNode_SelectTargetService:onTick(context, dt)
	if not context:get(TacBattleEnum.BlackboardKey.CombatAIEnabled) then
		return
	end

	local owner = context.owner
	local actor = owner.parent

	owner:updatePreferredTarget(dt)

	local target = owner:getCombatTarget()
	local needsMove = false

	if target then
		local x, z = target.data:getPositionXZ()
		local range = actor.abilitySystem:getBasicAttackRange(target)

		needsMove = not actor.move:isInRange(x, z, range)
	end

	context:set(TacBattleEnum.BlackboardKey.TargetUid, target and target.data.uid)
	context:set(TacBattleEnum.BlackboardKey.NeedsMove, needsMove)
end

return TacBTNode_SelectTargetService
