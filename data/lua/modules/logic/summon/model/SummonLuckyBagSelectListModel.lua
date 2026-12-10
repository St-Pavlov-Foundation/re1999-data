-- chunkname: @modules/logic/summon/model/SummonLuckyBagSelectListModel.lua

module("modules.logic.summon.model.SummonLuckyBagSelectListModel", package.seeall)

local SummonLuckyBagSelectListModel = class("SummonLuckyBagSelectListModel", ListScrollModel)

function SummonLuckyBagSelectListModel:onInit()
	self:clear()
end

function SummonLuckyBagSelectListModel:reInit()
	self:clear()
end

function SummonLuckyBagSelectListModel:initData(poolId)
	self._poolId = poolId
	self._chooseCount = SummonConfig.instance:getLuckyBagChooseCount(poolId)
	self._chooseIds = {}

	local chosenIds = SummonLuckyBagModel.instance:getChosenLuckyBagIds(poolId) or {}

	for i = 1, self._chooseCount do
		if chosenIds[i] then
			self._chooseIds[i] = chosenIds[i]
		end
	end

	self._curIndex = self:getEmptyIndex() or 1

	self:initList()
end

function SummonLuckyBagSelectListModel:initList()
	local poolId = self._poolId
	local moList = {}
	local luckyBagIds = SummonConfig.instance:getLuckyBagIdsByGroupIndex(poolId, self:getCurIndex())

	luckyBagIds = SummonConfig.instance:sortLuckyBagIdsByOrder(poolId, luckyBagIds)

	for _, luckyBagId in ipairs(luckyBagIds) do
		local luckyBagCo = SummonConfig.instance:getLuckyBag(poolId, luckyBagId)
		local mo = {}

		mo.id = luckyBagId
		mo.name = luckyBagCo and luckyBagCo.name or ""
		mo.icon = luckyBagCo and luckyBagCo.icon or ""
		mo.survivalIcon = luckyBagCo and luckyBagCo.survivalIcon or ""
		mo.heroIds = SummonConfig.instance:getLuckyBagHeroIds(poolId, luckyBagId)

		table.insert(moList, mo)
	end

	self:setList(moList)
end

function SummonLuckyBagSelectListModel:getPoolId()
	return self._poolId
end

function SummonLuckyBagSelectListModel:getChooseCount()
	return self._chooseCount or 0
end

function SummonLuckyBagSelectListModel:getCurIndex()
	return self._curIndex or 1
end

function SummonLuckyBagSelectListModel:setCurIndex(index)
	if index < 1 or index > self:getChooseCount() then
		return false
	end

	if self._curIndex == index then
		return true
	end

	self._curIndex = index

	self:initList()

	return true
end

function SummonLuckyBagSelectListModel:getChooseId(index)
	return self._chooseIds[index or self:getCurIndex()]
end

function SummonLuckyBagSelectListModel:setChooseId(luckyBagId)
	self._chooseIds[self:getCurIndex()] = luckyBagId
end

function SummonLuckyBagSelectListModel:isChosenInCurSlot(luckyBagId)
	return self._chooseIds[self:getCurIndex()] == luckyBagId
end

function SummonLuckyBagSelectListModel:isSlotUnlocked(index)
	for i = 1, index - 1 do
		if not self._chooseIds[i] then
			return false
		end
	end

	return true
end

function SummonLuckyBagSelectListModel:getEmptyIndex()
	for i = 1, self:getChooseCount() do
		if not self._chooseIds[i] then
			return i
		end
	end
end

function SummonLuckyBagSelectListModel:getEmptyCount()
	local count = 0

	for i = 1, self:getChooseCount() do
		if not self._chooseIds[i] then
			count = count + 1
		end
	end

	return count
end

function SummonLuckyBagSelectListModel:getOtherEmptyCount()
	local count = self:getEmptyCount()

	if not self:getChooseId() then
		count = count - 1
	end

	return count
end

function SummonLuckyBagSelectListModel:getNextEmptyIndex(index)
	local count = self:getChooseCount()

	for i = 1, count do
		local curIndex = (index + i - 1) % count + 1

		if not self._chooseIds[curIndex] then
			return curIndex
		end
	end
end

function SummonLuckyBagSelectListModel:isFull()
	for i = 1, self:getChooseCount() do
		if not self._chooseIds[i] then
			return false
		end
	end

	return true
end

function SummonLuckyBagSelectListModel:getChooseIds()
	local ids = {}

	for i = 1, self:getChooseCount() do
		if self._chooseIds[i] then
			table.insert(ids, self._chooseIds[i])
		end
	end

	return ids
end

SummonLuckyBagSelectListModel.instance = SummonLuckyBagSelectListModel.New()

return SummonLuckyBagSelectListModel
