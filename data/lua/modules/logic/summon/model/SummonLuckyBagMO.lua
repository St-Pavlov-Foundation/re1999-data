-- chunkname: @modules/logic/summon/model/SummonLuckyBagMO.lua

module("modules.logic.summon.model.SummonLuckyBagMO", package.seeall)

local SummonLuckyBagMO = pureTable("SummonLuckyBagMO")

function SummonLuckyBagMO:ctor()
	self.luckyBagIdUseDic = {}
	self.luckyBagIdGotDic = {}
	self.chooseLuckyBagIds = {}
	self.summonTimes = 0
	self.openedTimes = 0
	self.getTimes = 0
	self.notSSRCount = 0
end

function SummonLuckyBagMO:update(info)
	self.luckyBagIdGotDic = {}
	self.luckyBagIdUseDic = {}

	local openedTimes = 0
	local getTimes = 0

	if info.singleBagInfos and #info.singleBagInfos > 0 then
		for _, singleBagInfo in ipairs(info.singleBagInfos) do
			if singleBagInfo.isOpen then
				openedTimes = openedTimes + 1
			end

			getTimes = getTimes + 1

			local bagId = singleBagInfo.bagId

			self.luckyBagIdGotDic[bagId] = bagId

			local prevOpen = self.luckyBagIdUseDic[bagId]

			if prevOpen == nil then
				self.luckyBagIdUseDic[bagId] = singleBagInfo.isOpen
			else
				self.luckyBagIdUseDic[bagId] = prevOpen and singleBagInfo.isOpen
			end
		end
	end

	self.openedTimes = openedTimes
	self.getTimes = getTimes
	self.summonTimes = info.count or 0
	self.notSSRCount = info.notSSRCount or 0

	self:_updateChooseIds(info.chooseLuckyBagIds)
end

function SummonLuckyBagMO:_updateChooseIds(chooseLuckyBagIds)
	self.chooseLuckyBagIds = {}

	if not chooseLuckyBagIds then
		return
	end

	for _, luckyBagId in ipairs(chooseLuckyBagIds) do
		table.insert(self.chooseLuckyBagIds, luckyBagId)
	end
end

function SummonLuckyBagMO:isGot(luckyBagId)
	if luckyBagId == nil then
		return self.getTimes > 0
	else
		if self.luckyBagIdGotDic == nil then
			return false
		end

		return self.luckyBagIdGotDic[luckyBagId] ~= nil
	end
end

function SummonLuckyBagMO:isOpened(luckyBagId)
	if luckyBagId == nil then
		return self:isGot() and self.getTimes <= self.openedTimes
	else
		if self.luckyBagIdUseDic == nil then
			return false
		end

		return self.luckyBagIdUseDic[luckyBagId]
	end
end

function SummonLuckyBagMO:getOpenTimes()
	return self.openedTimes or 0
end

function SummonLuckyBagMO:isChosen(luckyBagId)
	if luckyBagId == nil then
		return self:getChosenCount() > 0
	end

	for _, chooseId in ipairs(self.chooseLuckyBagIds) do
		if chooseId == luckyBagId then
			return true
		end
	end

	return false
end

function SummonLuckyBagMO:getChosenCount()
	return #self.chooseLuckyBagIds
end

function SummonLuckyBagMO:getChosenId(index)
	return self.chooseLuckyBagIds[index]
end

function SummonLuckyBagMO:hasChosenAll(chooseCount)
	if not chooseCount or chooseCount <= 0 then
		return true
	end

	return chooseCount <= self:getChosenCount()
end

return SummonLuckyBagMO
