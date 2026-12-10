-- chunkname: @modules/logic/college/model/CollegeOrderDispatchListModel.lua

module("modules.logic.college.model.CollegeOrderDispatchListModel", package.seeall)

local CollegeOrderDispatchListModel = class("CollegeOrderDispatchListModel", CollegeRoleListModel)
local TempSelf

function CollegeOrderDispatchListModel:initList(slotIndex, maxDispatchNum, preSelects, orderMo, heroUidToMatchOrderIndex)
	self._isBatch = false
	self._maxDispatchNum = maxDispatchNum
	self._preSelects = preSelects or {}
	self._slotIndex = slotIndex or self._slotIndex
	self._orderMo = orderMo
	self._heroUidToMatchOrderIndex = heroUidToMatchOrderIndex

	local characterBox = CollegeModel.instance:getSceneMo().characterBox
	local characters = {}

	tabletool.addValues(characters, characterBox and characterBox.characters)

	TempSelf = self

	table.sort(characters, self._characterSortFunc)

	TempSelf = nil
	self._selectMo = characterBox.charactersMap[preSelects[slotIndex]]

	self:setList(characters)

	if self._selectMo then
		local selectIndex = self:getIndex(self._selectMo) or 1

		self:selectCell(selectIndex, true)
	end
end

function CollegeOrderDispatchListModel:refreshList()
	self:onModelUpdate()
end

function CollegeOrderDispatchListModel._characterSortFunc(aRoleMo, bRoleMo)
	local self = TempSelf

	if self._preSelects then
		local isSelectA = tabletool.indexOf(self._preSelects, aRoleMo.uid) and true or false
		local isSelectB = tabletool.indexOf(self._preSelects, bRoleMo.uid) and true or false

		if isSelectA ~= isSelectB then
			return isSelectA
		end
	end

	if aRoleMo.inOrder ~= bRoleMo.inOrder then
		return bRoleMo.inOrder
	end

	if aRoleMo.inLocationStatus ~= nil ~= (bRoleMo.inLocationStatus ~= nil) then
		return aRoleMo.inLocationStatus == nil
	end

	local countA, countB = 0, 0

	if self._heroUidToMatchOrderIndex[aRoleMo.uid] then
		countA = #self._heroUidToMatchOrderIndex[aRoleMo.uid]
	end

	if self._heroUidToMatchOrderIndex[bRoleMo.uid] then
		countB = #self._heroUidToMatchOrderIndex[bRoleMo.uid]
	end

	if countA ~= countB then
		return countB < countA
	end

	local buildingId = CollegeConfig.instance:getBuildingIdByType(CollegeEnum.BuildingType.Market)
	local isARecommend = CollegeConfig.instance:isAnyEntryTendencyBuilding(aRoleMo.entries, buildingId)
	local isBRecommend = CollegeConfig.instance:isAnyEntryTendencyBuilding(bRoleMo.entries, buildingId)

	if isARecommend ~= isBRecommend then
		return isARecommend
	end

	local aCo = aRoleMo.co
	local bCo = bRoleMo.co
	local aRarity = aCo and aCo.rarity or 0
	local bRarity = bCo and bCo.rarity or 0

	if aRarity ~= bRarity then
		return bRarity < aRarity
	end

	local aLevel = aRoleMo.level
	local bLevel = bRoleMo.level

	if aLevel ~= bLevel then
		return bLevel < aLevel
	end

	local aId = aCo and aCo.id or 0
	local bId = bCo and bCo.id or 0

	if aId ~= bId then
		return aId < bId
	end

	return aRoleMo.uid < bRoleMo.uid
end

function CollegeOrderDispatchListModel:switchBatch(isBatch)
	if self._isBatch == isBatch then
		return
	end

	self._isBatch = isBatch

	local scrollView = self._scrollViews[1]

	scrollView._param.multiSelect = isBatch

	if self._isBatch then
		self:_onSwitchToBatch()
	else
		self:_onSwitchToSingle()
	end
end

function CollegeOrderDispatchListModel:_onSwitchToBatch()
	local characterUidList = self._preSelects

	if not characterUidList then
		return
	end

	local characterBox = CollegeModel.instance:getSceneMo().characterBox
	local characterMoList = {}

	for _, characterUid in ipairs(characterUidList) do
		local characterMo = characterBox:getCharacterMo(characterUid)

		if characterMo then
			table.insert(characterMoList, characterMo)
		end
	end

	self._scrollViews[1]:setSelectList(characterMoList)
end

function CollegeOrderDispatchListModel:_onSwitchToSingle()
	local selectList = self._scrollViews[1]:getSelectList()
	local selectNum = selectList and #selectList or 0

	if selectNum <= 0 then
		return
	end

	self._scrollViews[1]:setSelect(selectList[selectNum])
end

function CollegeOrderDispatchListModel:getSelectCount()
	local selectList = self._scrollViews[1]:getSelectList()

	return selectList and #selectList or 0
end

function CollegeOrderDispatchListModel:getMaxDispatchNum()
	return self._maxDispatchNum
end

function CollegeOrderDispatchListModel:isInBatch()
	return self._isBatch
end

function CollegeOrderDispatchListModel:getOrderIndex(uid)
	return self._heroUidToMatchOrderIndex[uid]
end

function CollegeOrderDispatchListModel:getDispatchUidList()
	local uidList = {}

	if self._scrollViews[1]._param.multiSelect then
		local selectList = self._scrollViews[1]:getSelectList()

		for _, selectMo in ipairs(selectList or {}) do
			table.insert(uidList, selectMo.uid)
		end
	else
		local curSelectMo = self._scrollViews[1]:getFirstSelect()
		local curSelectUid = curSelectMo and curSelectMo.uid
		local slotActorUidList = self._preSelects

		for i = 1, self._maxDispatchNum do
			if i == self._slotIndex then
				table.insert(uidList, curSelectUid)
			elseif slotActorUidList[i] and slotActorUidList[i] ~= curSelectUid then
				table.insert(uidList, slotActorUidList[i])
			end
		end
	end

	return uidList
end

function CollegeOrderDispatchListModel:selectCell(index, isSelect)
	local mo = self:getByIndex(index)

	if isSelect and mo and mo.inOrder then
		GameFacade.showToast(ToastEnum.CollegeCharacterInOrder_Dispatch)

		return
	end

	if isSelect and mo and mo.inLocationStatus then
		GameFacade.showToast(ToastEnum.CollegeCharacterOrder_Lock2)

		return
	end

	local scrollView = self._scrollViews[1]

	if isSelect and scrollView._param.multiSelect then
		local selectList = self._scrollViews[1]:getSelectList()
		local selectNum = selectList and #selectList or 0

		if selectNum >= self._maxDispatchNum then
			GameFacade.showToast(ToastEnum.CollegeMaxDispatchNum)

			return
		end
	end

	CollegeOrderDispatchListModel.super.selectCell(self, index, isSelect)

	return true
end

function CollegeOrderDispatchListModel:clear()
	self._isBatch = nil
	self._maxDispatchNum = nil
	self._selectMo = nil
	self._preSelects = nil
	self._slotIndex = nil

	CollegeOrderDispatchListModel.super.clear(self)
end

return CollegeOrderDispatchListModel
