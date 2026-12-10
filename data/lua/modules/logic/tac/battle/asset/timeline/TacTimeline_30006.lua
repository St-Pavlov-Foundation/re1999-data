-- chunkname: @modules/logic/tac/battle/asset/timeline/TacTimeline_30006.lua

module("modules.logic.tac.battle.asset.timeline.TacTimeline_30006", package.seeall)

local TacTimeline_30006 = class("TacTimeline_30006", TacTimelineAsset)

function TacTimeline_30006:onInit()
	local chargingDuration = 5

	self:addCue(0, chargingDuration, TacBattleAssetEnum.CueType.ChargingUp)
	self:addAnimation(chargingDuration, TacBattleAssetEnum.AnimState.Skill1)
	self:addCue(chargingDuration, 0, TacBattleAssetEnum.CueType.TjmjSkill1)
	self:addNotify(chargingDuration + 0.33, TacBattleAssetEnum.TimelineNotify.Teleport)
end

return TacTimeline_30006
