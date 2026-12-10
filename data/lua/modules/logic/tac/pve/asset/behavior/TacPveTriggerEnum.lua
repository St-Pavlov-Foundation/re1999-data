-- chunkname: @modules/logic/tac/pve/asset/behavior/TacPveTriggerEnum.lua

module("modules.logic.tac.pve.asset.behavior.TacPveTriggerEnum", package.seeall)

local TacPveTriggerEnum = _M
local _get = QTriggerEnum.get

TacPveTriggerEnum.Event = {
	OnRoundStart = _get(),
	OnTechLevelUp = _get(),
	OnCapacityLevelUp = _get(),
	OnChessLevelUp = _get(),
	OnRecruitChess = _get(),
	OnTechSelect = _get(),
	OnBattleEnd = _get()
}
TacPveTriggerEnum.Condition = {
	TechLevelEqual = _get(),
	CapacityLevelEqual = _get(),
	ChessLevelEqual = _get(),
	Probability = _get(),
	BattleResultEqual = _get(),
	BenchEmpty = _get()
}

return TacPveTriggerEnum
