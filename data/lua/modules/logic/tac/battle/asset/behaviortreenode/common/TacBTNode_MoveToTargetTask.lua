-- chunkname: @modules/logic/tac/battle/asset/behaviortreenode/common/TacBTNode_MoveToTargetTask.lua

module("modules.logic.tac.battle.asset.behaviortreenode.common.TacBTNode_MoveToTargetTask", package.seeall)

local TacBTNode_MoveToTargetTask = class("TacBTNode_MoveToTargetTask", QBTNode_Task)

function TacBTNode_MoveToTargetTask:ctor(name)
	TacBTNode_MoveToTargetTask.super.ctor(self, name)

	self.tickGroup = QBTDefine.TickGroup.PrePhysics
end

function TacBTNode_MoveToTargetTask:onStart(context)
	return QBTDefine.NodeResult.InProgress
end

function TacBTNode_MoveToTargetTask:onTick(context, dt)
	local actor = context.owner.parent
	local target = actor.world.targetQuery:getAliveActor(context:get(TacBattleEnum.BlackboardKey.TargetUid))

	if not target then
		actor.move:stopMove()

		return QBTDefine.NodeResult.InProgress
	end

	local x, z = target.data:getPositionXZ()
	local range = actor.abilitySystem:getBasicAttackRange(target)

	if actor.move:isInRange(x, z, range) then
		actor.move:stopMove()

		return QBTDefine.NodeResult.Succeeded
	end

	actor.move:moveTo(x, z, range)

	return QBTDefine.NodeResult.InProgress
end

function TacBTNode_MoveToTargetTask:onFinish(context, status)
	context.owner.parent.move:stopMove()
end

return TacBTNode_MoveToTargetTask
