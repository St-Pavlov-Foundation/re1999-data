-- chunkname: @modules/logic/tac/pve/system/leader/TacPveLeaderSkill_20005.lua

module("modules.logic.tac.pve.system.leader.TacPveLeaderSkill_20005", package.seeall)

local TacPveLeaderSkill_20005 = class("TacPveLeaderSkill_20005", QComponent)

function TacPveLeaderSkill_20005:onInitData(chessId)
	self.chessId = chessId
end

function TacPveLeaderSkill_20005:onInitialize()
	if self.world.playerMgr.leaderId == 20005 then
		self:_refreshSelection()
	end
end

function TacPveLeaderSkill_20005:isStarChess(chessId)
	return self.world.playerMgr.leaderId == 20005 and chessId == self.chessId
end

function TacPveLeaderSkill_20005:getSurvivorBonus()
	if self.world.playerMgr.leaderId == 20005 and self.chessId ~= 0 then
		return {
			coin = 1,
			chessType = self.chessId
		}
	end
end

function TacPveLeaderSkill_20005:selectChess(chessId)
	if self.chessId == chessId then
		return
	end

	self.world.rpc:beginOperation(TacEnum.PrepareOperationType.SelectSpecialty)

	self.chessId = chessId

	self:_refreshSelection()
	self.world.rpc:endOperation()
end

function TacPveLeaderSkill_20005:_refreshSelection()
	local chessId = self.chessId
	local formation = self.world.formation

	if chessId == 0 then
		formation.recruitWeights = nil
	else
		local selectedWeight = 50
		local weights = {}

		for index, id in ipairs(formation.chessIds) do
			if id == chessId then
				weights[index] = selectedWeight
			else
				weights[index] = (100 - selectedWeight) / (#formation.chessIds - 1)
			end
		end

		formation.recruitWeights = weights
	end

	for _, slot in ipairs(formation.slots) do
		if slot.chess then
			formation:setChessLevel(slot.chess, slot.chess.level)
		end
	end

	for _, chess in ipairs(formation.deployedChess) do
		formation:setChessLevel(chess, chess.level)
	end

	self.world:dispatchEvent(TacPveEvent.OnRecruitChange_TacPve)
end

return TacPveLeaderSkill_20005
