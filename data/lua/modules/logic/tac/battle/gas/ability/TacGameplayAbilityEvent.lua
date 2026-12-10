-- chunkname: @modules/logic/tac/battle/gas/ability/TacGameplayAbilityEvent.lua

module("modules.logic.tac.battle.gas.ability.TacGameplayAbilityEvent", package.seeall)

local TacGameplayAbilityEvent = _M

TacGameplayAbilityEvent.AbilityStopped = "TacGameplayAbilityEvent.AbilityStopped"
TacGameplayAbilityEvent._cooldownEndedEvents = {}

function TacGameplayAbilityEvent.getCooldownEndedEvent(abilityId)
	local eventName = TacGameplayAbilityEvent._cooldownEndedEvents[abilityId]

	if not eventName then
		eventName = "TacGameplayAbilityEvent.CooldownEnded_" .. abilityId
		TacGameplayAbilityEvent._cooldownEndedEvents[abilityId] = eventName
	end

	return eventName
end

return TacGameplayAbilityEvent
