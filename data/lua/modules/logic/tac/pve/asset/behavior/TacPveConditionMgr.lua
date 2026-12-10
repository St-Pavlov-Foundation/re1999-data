-- chunkname: @modules/logic/tac/pve/asset/behavior/TacPveConditionMgr.lua

module("modules.logic.tac.pve.asset.behavior.TacPveConditionMgr", package.seeall)

local TacPveConditionMgr = class("TacPveConditionMgr", QConditionMgr)

function TacPveConditionMgr:onInitData()
	TacPveConditionMgr.super.onInitData(self)

	self._conditions = {
		[TacPveTriggerEnum.Condition.TechLevelEqual] = self._techLevelEqual,
		[TacPveTriggerEnum.Condition.CapacityLevelEqual] = self._capacityLevelEqual,
		[TacPveTriggerEnum.Condition.ChessLevelEqual] = self._chessLevelEqual,
		[TacPveTriggerEnum.Condition.Probability] = self._probability,
		[TacPveTriggerEnum.Condition.BattleResultEqual] = self._battleResultEqual,
		[TacPveTriggerEnum.Condition.BenchEmpty] = self._benchEmpty
	}
end

function TacPveConditionMgr:_techLevelEqual(level, eventParams)
	local reachedLevel = eventParams and eventParams[1] or self.world.techMgr.level

	return reachedLevel == level
end

function TacPveConditionMgr:_capacityLevelEqual(level, eventParams)
	local reachedLevel = eventParams and eventParams[1] or self.world.chessCapacity.level

	return reachedLevel == level
end

function TacPveConditionMgr:_chessLevelEqual(level, eventParams)
	return eventParams[2] == level
end

function TacPveConditionMgr:_probability(rate)
	return rate > math.random()
end

function TacPveConditionMgr:_battleResultEqual(result, eventParams)
	return eventParams[1] == result
end

function TacPveConditionMgr:_benchEmpty()
	for _, slot in ipairs(self.world.formation.slots) do
		if slot.chess then
			return false
		end
	end

	return true
end

return TacPveConditionMgr
