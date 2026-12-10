-- chunkname: @modules/logic/tac/tac/model/outer/TacOuterRankModel.lua

module("modules.logic.tac.tac.model.outer.TacOuterRankModel", package.seeall)

local TacOuterRankModel = class("TacOuterRankModel", ListScrollModel)

function TacOuterRankModel:onInit()
	self:reInit()
end

function TacOuterRankModel:reInit()
	self.rankInfoMo = {}
	self.rankInfoMo.rankDataList = {}
	self.userLineUpMo = {}
	self.targetUserId = 0
end

function TacOuterRankModel:onUpdateRankInfo(msg)
	self.activityId = msg.activityId
	self.rankInfoMo = {}
	self.rankInfoMo.total = msg.total
	self.rankInfoMo.rankDataList = {}

	for index, entryData in ipairs(msg.entries) do
		local rankData = {}

		rankData.rank = entryData.rank
		rankData.userId = entryData.userId
		rankData.playerName = entryData.playerName
		rankData.portrait = entryData.portrait
		rankData.wins = entryData.maxWins
		rankData.rankRate = entryData.rankRate

		table.insert(self.rankInfoMo.rankDataList, rankData)
	end

	if #self.rankInfoMo.rankDataList == 1 and self.rankInfoMo.rankDataList[1].rankRate == 0 then
		return
	end

	self:setList(self.rankInfoMo.rankDataList)
end

function TacOuterRankModel:getRankInfoMo()
	return self.rankInfoMo
end

function TacOuterRankModel:getTargetRankData(userId)
	for _, rankData in ipairs(self.rankInfoMo.rankDataList) do
		if rankData.userId == userId then
			return rankData
		end
	end

	return nil
end

function TacOuterRankModel:onUpdateTargetUserLineUpData(msg)
	self.activityId = msg.activityId

	if not self.userLineUpMo or not next(self.userLineUpMo) then
		self.userLineUpMo = TacLineUpMo.New()

		self.userLineUpMo:init()
	end

	self.userLineUpMo:updateInfo(msg.snapshot)
	TacController.instance:dispatchEvent(TacOuterEvent.OnLineUpDataShow, self.userLineUpMo)
end

function TacOuterRankModel:getUserLineUpMo()
	return self.userLineUpMo
end

function TacOuterRankModel:setTargetUserId(userId)
	self.targetUserId = userId
end

function TacOuterRankModel:getTargetUserId()
	return self.targetUserId
end

TacOuterRankModel.instance = TacOuterRankModel.New()

return TacOuterRankModel
