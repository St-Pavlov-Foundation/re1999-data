-- chunkname: @modules/logic/tac/pve/system/TacPvePlayerMgr.lua

module("modules.logic.tac.pve.system.TacPvePlayerMgr", package.seeall)

local TacPvePlayerMgr = class("TacPvePlayerMgr", QComponent)

function TacPvePlayerMgr:onInitData(leaderId, hp)
	self.leaderId = leaderId
	self.hp = hp
end

function TacPvePlayerMgr:onEnable()
	self:addEventCb(self.world.battleWorld, TacBattleEvent.OnBattleEnd_TacBattle, self._onBattleEnd, self)
end

function TacPvePlayerMgr:_onBattleEnd(result)
	if result.winnerCampId ~= TacBattleAssetEnum.CampId.Player then
		self:changeHp(-self:getBattleLoseHp())
	end
end

function TacPvePlayerMgr:getBattleLoseHp()
	local nodeConfig = TacPveConfig.instance:getRouteNodeConfig(self.world.pveHandler.difficultyId, self.world.pveProcess.currentRound)

	return nodeConfig.loseHP
end

function TacPvePlayerMgr:changeHp(delta)
	if delta == 0 then
		return
	end

	self.hp = math.max(0, self.hp + delta)

	self.world:dispatchEvent(TacPveEvent.OnPlayerHpChange_TacPve)
end

return TacPvePlayerMgr
