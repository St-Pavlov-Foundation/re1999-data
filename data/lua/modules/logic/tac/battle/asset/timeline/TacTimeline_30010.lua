-- chunkname: @modules/logic/tac/battle/asset/timeline/TacTimeline_30010.lua

module("modules.logic.tac.battle.asset.timeline.TacTimeline_30010", package.seeall)

local TacTimeline_30010 = class("TacTimeline_30010", TacTimelineAsset)

function TacTimeline_30010:onInit()
	local effectApplyTimeS = 0.5

	self:addAnimation(0, TacBattleAssetEnum.AnimState.Attack)
	self:addNotify(effectApplyTimeS - 0.16666666666666666, TacBattleAssetEnum.TimelineNotify.PlayCue)
	self:addNotify(effectApplyTimeS, TacBattleAssetEnum.TimelineNotify.Main)
end

return TacTimeline_30010
