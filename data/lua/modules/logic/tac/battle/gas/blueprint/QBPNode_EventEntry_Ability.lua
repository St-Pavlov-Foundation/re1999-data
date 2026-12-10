-- chunkname: @modules/logic/tac/battle/gas/blueprint/QBPNode_EventEntry_Ability.lua

module("modules.logic.tac.battle.gas.blueprint.QBPNode_EventEntry_Ability", package.seeall)

local QBPNode_EventEntry_Ability = class("QBPNode_EventEntry_Ability", QBPNode_EventEntry)

function QBPNode_EventEntry_Ability:ctor(event, once, source)
	QBPNode_EventEntry_Ability.super.ctor(self, nil, event, once)

	self._source = source or TacBattleEnum.AbilityEventSource.Caster
end

function QBPNode_EventEntry_Ability:onExecute(executor)
	local ability = executor:getContext()
	local obj = ability.context.caster

	if self._source == TacBattleEnum.AbilityEventSource.World then
		obj = ability.world
	elseif self._source == TacBattleEnum.AbilityEventSource.ActorMgr then
		obj = ability.world.actorMgr
	elseif self._source == TacBattleEnum.AbilityEventSource.Target then
		obj = ability.world.targetQuery:getAliveActor(ability.context.targetUid)

		if not obj then
			return
		end
	end

	executor:bindAsyncEvent(obj, self.event, self._onEvent)
end

return QBPNode_EventEntry_Ability
