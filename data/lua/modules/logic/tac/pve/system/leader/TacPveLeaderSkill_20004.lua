-- chunkname: @modules/logic/tac/pve/system/leader/TacPveLeaderSkill_20004.lua

module("modules.logic.tac.pve.system.leader.TacPveLeaderSkill_20004", package.seeall)

local TacPveLeaderSkill_20004 = class("TacPveLeaderSkill_20004", QComponent)

function TacPveLeaderSkill_20004:onInitData()
	self._freeTrainingChance = {
		nil,
		nil,
		30,
		60,
		100
	}
end

function TacPveLeaderSkill_20004:onInitialize()
	if self.world.playerMgr.leaderId == 20004 then
		local formation = self.world.formation

		formation.recruitCost = formation.recruitCost - 1
		formation.sellBonusByLevel = {
			nil,
			1,
			2,
			4,
			8
		}
	end
end

function TacPveLeaderSkill_20004:onEnable()
	if self.world.playerMgr.leaderId == 20004 then
		self:addEventCb(self.world, TacPveEvent.OnChessSell_TacPve, self._onChessSell, self)
		self:addEventCb(self.world, TacPveEvent.OnGoldChange_TacPve, self._onGoldChange, self)
	end
end

function TacPveLeaderSkill_20004:_onGoldChange(delta)
	if delta > 0 then
		self.world:dispatchEvent(TacPveEvent.OnLeaderGoldGainEffect_TacPve)
	end
end

function TacPveLeaderSkill_20004:_onChessSell(chess)
	local chance = self._freeTrainingChance[chess.level]

	if not chance or chance < math.random(100) then
		return
	end

	self.world.techMgr.freeTraining:enqueue(TacEnum.FreeTrainingSource.Leader20004, 1)
end

return TacPveLeaderSkill_20004
