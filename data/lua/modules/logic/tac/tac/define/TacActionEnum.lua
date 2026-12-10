-- chunkname: @modules/logic/tac/tac/define/TacActionEnum.lua

module("modules.logic.tac.tac.define.TacActionEnum", package.seeall)

local TacActionEnum = _M
local _get = QTriggerEnum.get

TacActionEnum.Action = {
	GainFreeRecruitment = _get(),
	GainChess = _get(),
	GainRandomChess = _get(),
	GainGold = _get(),
	ConvertAllChessToRandom = _get(),
	UpgradeRandomChess = _get(),
	GainTechExperience = _get(),
	GainTechRefreshCount = _get(),
	GainExtraGold = _get(),
	AddDeployCapacity = _get(),
	SetBaseLevelLimit = _get(),
	GainGoldBySurvivors = _get(),
	GainGoldByHoldings = _get(),
	SetUpgradeLifeCost = _get(),
	CreateAllianceEffects = _get(),
	CreateAllianceEffectsByCount = _get(),
	CreateAllianceShield = _get(),
	CreateLeaderAbility = _get(),
	CreateAllianceTags = _get(),
	CreateAllianceAbilities = _get(),
	SpendGoldToUpgradeBoard = _get(),
	GainCapacityLevel = _get(),
	TradeLifeForGold = _get(),
	GainTrainingByBoardStars = _get(),
	EnableMergeTraining = _get()
}

return TacActionEnum
