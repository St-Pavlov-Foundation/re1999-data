-- chunkname: @modules/logic/tac/battle/system/leader/TacBattleLeader.lua

module("modules.logic.tac.battle.system.leader.TacBattleLeader", package.seeall)

local TacBattleLeader = class("TacBattleLeader", QComponent)

function TacBattleLeader:onInitData(leaderId, campId)
	self.leaderId = leaderId
	self.campId = campId
	self.config = TacOuterConfig.instance:getLeaderConfig(leaderId)
	self.abilitySystem = self:addComponentByObject(TacLeaderAbilityComponent.New())
end

function TacBattleLeader:onRelease()
	self.leaderId = nil
	self.campId = nil
	self.config = nil
	self.abilitySystem = nil
end

return TacBattleLeader
