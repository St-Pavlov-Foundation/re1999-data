-- chunkname: @modules/logic/tac/battle/asset/behaviortreenode/common/TacBTNode_UseAbilityTask.lua

module("modules.logic.tac.battle.asset.behaviortreenode.common.TacBTNode_UseAbilityTask", package.seeall)

local TacBTNode_UseAbilityTask = class("TacBTNode_UseAbilityTask", QBTNode_Task)

function TacBTNode_UseAbilityTask:ctor(name)
	TacBTNode_UseAbilityTask.super.ctor(self, name)

	self.startTickGroup = QBTDefine.TickGroup.PrePhysics
end

function TacBTNode_UseAbilityTask:onStart(context)
	local key = TacBattleEnum.BlackboardKey
	local spec = context:get(key.AbilitySpec)
	local targetUid = context:get(key.AbilityTargetUid)

	context._activeSpec = spec

	local actor = context.owner.parent

	if not spec or spec:isActivationBlocked(actor) then
		return QBTDefine.NodeResult.Failed
	end

	context._activeAbility = spec:createAbility(actor, targetUid)

	context._activeAbility:addAbilityStoppedListener(context, self._onAbilityStopped, self)
	spec:activateAbility(context._activeAbility)

	return QBTDefine.NodeResult.InProgress
end

function TacBTNode_UseAbilityTask:onAbort(context)
	local ability = context._activeAbility

	if ability and context._activeSpec:isAbilityActive(ability) then
		ability:requestStopAbility()
	end

	return QBTDefine.NodeResult.Aborted
end

function TacBTNode_UseAbilityTask:onFinish(context, status)
	context._activeSpec = nil
	context._activeAbility = nil

	local key = TacBattleEnum.BlackboardKey

	context:set(key.AbilitySpec, nil)
	context:set(key.AbilityTargetUid, nil)
end

function TacBTNode_UseAbilityTask:_onAbilityStopped(context, isCancelled)
	context:finish(isCancelled and QBTDefine.NodeResult.Failed or QBTDefine.NodeResult.Succeeded)
end

return TacBTNode_UseAbilityTask
