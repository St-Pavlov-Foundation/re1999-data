-- chunkname: @modules/logic/tac/battle/asset/behaviortreenode/common/TacBTNode_CombatStateService.lua

module("modules.logic.tac.battle.asset.behaviortreenode.common.TacBTNode_CombatStateService", package.seeall)

local TacBTNode_CombatStateService = class("TacBTNode_CombatStateService", QBTNode_Service)

function TacBTNode_CombatStateService:onStart(context)
	local actor = context.owner.parent
	local tag = TacGasAssetEnum.Tag.CombatAIBlocked
	local eventType = TacBattleEnum.GameplayTagEventType

	context:bindEvent(actor, TacBattleEvent.getOnGameplayTagEvent(tag, eventType.Added), self._updateCombatState, self)
	context:bindEvent(actor, TacBattleEvent.getOnGameplayTagEvent(tag, eventType.Removed), self._updateCombatState, self)
	self:_updateCombatState(context)
end

function TacBTNode_CombatStateService:_updateCombatState(context)
	local owner = context.owner
	local actor = owner.parent
	local enabled = not actor.tag:hasTag(TacGasAssetEnum.Tag.CombatAIBlocked)
	local key = TacBattleEnum.BlackboardKey

	context:set(key.CombatAIEnabled, enabled)

	if not enabled then
		owner:setPreferredTargetUid(nil)
		context:set(key.TargetUid, nil)
		context:set(key.NeedsMove, false)
		context:set(key.AbilitySpec, nil)
		context:set(key.AbilityTargetUid, nil)
		actor.move:stopMove()
	end
end

return TacBTNode_CombatStateService
