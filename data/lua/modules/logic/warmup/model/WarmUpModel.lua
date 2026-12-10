-- chunkname: @modules/logic/warmup/model/WarmUpModel.lua

module("modules.logic.warmup.model.WarmUpModel", package.seeall)

local WarmUpModel = class("WarmUpModel", BaseModel)
local kPrefsKey = "Activity125|"
local kEpisodeKey = "Act125Episode|"

function WarmUpModel:onInit()
	return
end

function WarmUpModel:reInit()
	self._actId = nil
end

function WarmUpModel:getActId()
	if not self._actId then
		self._actId = ActivityConfig.instance:getConstAsNum(ActivityEnum.ConstId.WarmUpAct)
	end

	return self._actId
end

function WarmUpModel:getEpisodeCount()
	local actId = self:getActId()

	if not actId then
		return 0
	end

	return Activity125Config.instance:getEpisodeCount(actId)
end

function WarmUpModel:getCurSelectedEpisode()
	local actId = self:getActId()

	if not actId then
		return nil
	end

	return Activity125Model.instance:getSelectEpisodeId(actId)
end

function WarmUpModel:isEpisodeUnLock(episodeId)
	local actId = self:getActId()

	if not actId then
		return false
	end

	return Activity125Model.instance:isEpisodeUnLock(actId, episodeId)
end

function WarmUpModel:getLatestOpenEpisodeId()
	local actId = self:getActId()

	if not actId then
		return nil
	end

	local episodeId = Activity125Model.instance:getLastEpisode(actId)

	if episodeId and Activity125Model.instance:isEpisodeReallyOpen(actId, episodeId) then
		return episodeId
	end

	return nil
end

function WarmUpModel:getEpisodeState(episodeId, defaultValue)
	local key = kPrefsKey .. tostring(self:getActId()) .. kEpisodeKey .. tostring(episodeId)

	return GameUtil.playerPrefsGetNumberByUserId(key, defaultValue or WarmUpEnum.EpisodeState.None)
end

function WarmUpModel:saveEpisodeState(episodeId, value)
	local key = kPrefsKey .. tostring(self:getActId()) .. kEpisodeKey .. tostring(episodeId)

	GameUtil.playerPrefsSetNumberByUserId(key, value or WarmUpEnum.EpisodeState.None)
end

function WarmUpModel:getRLOCCur()
	local mo = Activity125Model.instance:getById(self:getActId())

	if not mo then
		return
	end

	local episodeId = mo:getSelectEpisodeId()

	if not episodeId then
		return
	end

	return mo:getRLOC(episodeId)
end

function WarmUpModel:checkIsDone(episodeId)
	if self:getRLOCCur() then
		return true
	end

	episodeId = episodeId or self:getCurSelectedEpisode()

	return self:getEpisodeState(episodeId) == WarmUpEnum.EpisodeState.Done
end

WarmUpModel.instance = WarmUpModel.New()

return WarmUpModel
