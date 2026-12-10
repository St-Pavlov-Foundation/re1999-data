-- chunkname: @modules/logic/tac/battle/system/leader/TacLeaderAbilityComponent.lua

module("modules.logic.tac.battle.system.leader.TacLeaderAbilityComponent", package.seeall)

local TacLeaderAbilityComponent = class("TacLeaderAbilityComponent", TacAbilitySystemComponent)

function TacLeaderAbilityComponent:_createDefaultAbilities()
	local leader = self.parent
	local config = leader.config

	if not config then
		logWarn(string.format("[TAC] 没有指挥官: commanderId=%s, campId=%s", tostring(leader.leaderId), tostring(leader.campId)))

		return
	end

	self:createAbility(1, tonumber(config.abilityId))
end

function TacLeaderAbilityComponent:onRegister()
	self:addEventCb(self.world, TacBattleEvent.OnBattleStart_TacBattle, self.activateAbilities, self)
end

return TacLeaderAbilityComponent
