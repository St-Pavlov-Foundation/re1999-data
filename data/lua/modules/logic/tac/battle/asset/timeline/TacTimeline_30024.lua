-- chunkname: @modules/logic/tac/battle/asset/timeline/TacTimeline_30024.lua

module("modules.logic.tac.battle.asset.timeline.TacTimeline_30024", package.seeall)

local TacTimeline_30024 = class("TacTimeline_30024", TacTimelineAsset)

function TacTimeline_30024:onInit()
	local damageDelayS = 0.26666666666666666
	local damageIntervalS = 0.4
	local damageCount = 9
	local damageEndTime = damageDelayS + (damageCount - 1) * damageIntervalS

	self:addAnimation(0, TacBattleAssetEnum.AnimState.Skill1)
	self:addCue(0, damageEndTime, TacBattleAssetEnum.CueType.WpyySkill1, 17.5)
	self:addNotifyInterval(damageDelayS, damageIntervalS, damageCount, TacBattleAssetEnum.TimelineNotify.Hit)
	self:addAudioInterval(damageDelayS, damageIntervalS, damageCount, AudioEnum4_2.TacBattle.Slam)
end

return TacTimeline_30024
