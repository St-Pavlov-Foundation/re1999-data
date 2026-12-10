-- chunkname: @modules/logic/tac/battle/asset/TacHitFeedbackAsset.lua

module("modules.logic.tac.battle.asset.TacHitFeedbackAsset", package.seeall)

local TacHitFeedbackAsset = _M
local ChessType = TacBattleAssetEnum.ChessType

TacHitFeedbackAsset.enabled = true
TacHitFeedbackAsset.shapeEnabled = true
TacHitFeedbackAsset.colorEnabled = true

local largeUnitFeedback = {
	upgradeBlendDuration = 0.06,
	colorEnabled = false,
	minShapeUpgradeDuration = 0.2,
	shapeTiers = {
		{
			width = 0.019,
			height = 0.08
		},
		{
			width = 0.029,
			height = 0.12
		},
		{
			width = 0.038,
			height = 0.16
		},
		{
			width = 0.048,
			height = 0.2
		}
	}
}

TacHitFeedbackAsset.feedbackByChessType = {
	[ChessType.HeroCommander] = largeUnitFeedback,
	[ChessType.MeleeBoss] = largeUnitFeedback,
	[ChessType.RangedBoss] = largeUnitFeedback
}
TacHitFeedbackAsset.strongShapeComparisonEnabled = false
TacHitFeedbackAsset.strongColorComparisonEnabled = true
TacHitFeedbackAsset.tiers = {
	{
		shapeHoldDuration = 0.04,
		height = 0.12,
		flashWeight = 0.35,
		minRatio = 0.03,
		shapeDuration = 0.16,
		flashDuration = 0.05,
		width = 0.07,
		reboundRatio = 0.1
	},
	{
		shapeHoldDuration = 0.09,
		height = 0.23,
		flashWeight = 0.5,
		minRatio = 0.05,
		shapeDuration = 0.25,
		flashDuration = 0.07,
		width = 0.13,
		reboundRatio = 0.16
	},
	{
		shapeHoldDuration = 0.2,
		height = 0.35,
		flashWeight = 0.65,
		minRatio = 0.07,
		shapeDuration = 0.4,
		flashDuration = 0.09,
		width = 0.2,
		reboundRatio = 0.22
	},
	{
		shapeHoldDuration = 0.22,
		height = 0.42,
		flashWeight = 0.8,
		minRatio = 0.1,
		shapeDuration = 0.46,
		flashDuration = 0.11,
		width = 0.24,
		reboundRatio = 0.25
	}
}
TacHitFeedbackAsset.shapeWindow = 0.46
TacHitFeedbackAsset.shapeRest = 0.15
TacHitFeedbackAsset.upgradeBlendDuration = 0.025
TacHitFeedbackAsset.minShapeUpgradeDuration = 0.16
TacHitFeedbackAsset.reboundPoint = 0.45
TacHitFeedbackAsset.directColor = {
	1,
	0.96,
	0.9
}
TacHitFeedbackAsset.colorRetriggerInterval = 0.08
TacHitFeedbackAsset.colorWindow = 0.14
TacHitFeedbackAsset.colorRest = 0.04
TacHitFeedbackAsset.fatalFlashDuration = 0.06
TacHitFeedbackAsset.periodicColor = {
	1,
	0.35,
	0.25
}
TacHitFeedbackAsset.periodicWeight = 0.25
TacHitFeedbackAsset.periodicDuration = 0.07
TacHitFeedbackAsset.periodicInterval = 0.25

if TacHitFeedbackAsset.strongShapeComparisonEnabled then
	local standard = TacHitFeedbackAsset.tiers[3]

	for _, tier in ipairs(TacHitFeedbackAsset.tiers) do
		tier.height = standard.height
		tier.width = standard.width
		tier.shapeDuration = standard.shapeDuration
		tier.shapeHoldDuration = standard.shapeHoldDuration
		tier.reboundRatio = standard.reboundRatio
	end

	TacHitFeedbackAsset.shapeWindow = standard.shapeDuration
end

if TacHitFeedbackAsset.strongColorComparisonEnabled then
	for _, tier in ipairs(TacHitFeedbackAsset.tiers) do
		tier.flashWeight = 1
		tier.flashDuration = 0.4
	end

	TacHitFeedbackAsset.directColor = {
		1,
		0,
		0
	}
	TacHitFeedbackAsset.colorRetriggerInterval = 0.4
	TacHitFeedbackAsset.colorWindow = 0.4
	TacHitFeedbackAsset.colorRest = 0.15
end

return TacHitFeedbackAsset
