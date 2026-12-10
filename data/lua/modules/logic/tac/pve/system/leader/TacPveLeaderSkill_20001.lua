-- chunkname: @modules/logic/tac/pve/system/leader/TacPveLeaderSkill_20001.lua

module("modules.logic.tac.pve.system.leader.TacPveLeaderSkill_20001", package.seeall)

local TacPveLeaderSkill_20001 = class("TacPveLeaderSkill_20001", QComponent)

function TacPveLeaderSkill_20001:onInitialize()
	if self.world.playerMgr.leaderId == 20001 then
		self.winBonus = {
			timeLimitS = 25,
			quickWinCoin = 20,
			coin = 10
		}
	end
end

return TacPveLeaderSkill_20001
