-- chunkname: @modules/logic/college/model/CollegeRoleDispatchListModel.lua

module("modules.logic.college.model.CollegeRoleDispatchListModel", package.seeall)

local CollegeRoleDispatchListModel = class("CollegeRoleDispatchListModel", CollegeRoleListModel)
local TempSelf

function CollegeRoleDispatchListModel:initList(selectMo, slotIndex, locationMo)
	self._locationMo = locationMo
	self._selectMo = selectMo
	self._isBatch = false
	self._maxDispatchNum = locationMo and locationMo.slotNum
	self._maxDispatchNum = self._maxDispatchNum or 0
	self._slotIndex = slotIndex or self._slotIndex

	local characterBox = CollegeModel.instance:getSceneMo().characterBox
	local characters = {}

	tabletool.addValues(characters, characterBox and characterBox.characters)

	TempSelf = self

	table.sort(characters, self._characterSortFunc)

	TempSelf = nil

	self:setList(characters)

	local selectIndex = self:getIndex(selectMo) or 1

	self:selectCell(selectIndex, true)
end

function CollegeRoleDispatchListModel:refreshList()
	self:onModelUpdate()
end

function CollegeRoleDispatchListModel._characterSortFunc(aRoleMo, bRoleMo)
	local self = TempSelf

	if aRoleMo.inOrder ~= bRoleMo.inOrder then
		return bRoleMo.inOrder
	end

	if aRoleMo.inLocationStatus ~= bRoleMo.inLocationStatus then
		if aRoleMo.inLocationStatus == self._locationMo or bRoleMo.inLocationStatus == self._locationMo then
			return aRoleMo.inLocationStatus == self._locationMo
		elseif not aRoleMo.inLocationStatus or not bRoleMo.inLocationStatus then
			return bRoleMo.inLocationStatus and bRoleMo.inLocationStatus ~= self._locationMo
		end
	elseif aRoleMo.inLocationStatus == self._locationMo and bRoleMo.inLocationStatus == self._locationMo then
		local aIndex = self._locationMo.characterUidIndex[aRoleMo.uid]
		local bIndex = self._locationMo.characterUidIndex[bRoleMo.uid]

		if aRoleMo == self._selectMo or bRoleMo == self._selectMo then
			return aRoleMo == self._selectMo
		end

		return aIndex < bIndex
	end

	local isARecommend = CollegeConfig.instance:isAnyEntryTendencyBuilding(aRoleMo.entries, self._locationMo.id)
	local isBRecommend = CollegeConfig.instance:isAnyEntryTendencyBuilding(bRoleMo.entries, self._locationMo.id)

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

function CollegeRoleDispatchListModel:switchBatch(isBatch)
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

function CollegeRoleDispatchListModel:_onSwitchToBatch()
	local characterUidList = self._locationMo.slotCharacterUid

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

function CollegeRoleDispatchListModel:_onSwitchToSingle()
	local selectList = self._scrollViews[1]:getSelectList()
	local selectNum = selectList and #selectList or 0

	if selectNum <= 0 then
		return
	end

	self._scrollViews[1]:setSelect(selectList[selectNum])
end

function CollegeRoleDispatchListModel:getSelectCount()
	local selectList = self._scrollViews[1]:getSelectList()

	return selectList and #selectList or 0
end

function CollegeRoleDispatchListModel:getMaxDispatchNum()
	return self._maxDispatchNum
end

function CollegeRoleDispatchListModel:isInBatch()
	return self._isBatch
end

function CollegeRoleDispatchListModel:getDispatchUidList()
	local uidList = {}

	if self._scrollViews[1]._param.multiSelect then
		local selectList = self._scrollViews[1]:getSelectList()

		for _, selectMo in ipairs(selectList or {}) do
			table.insert(uidList, selectMo.uid)
		end
	else
		local curSelectMo = self._scrollViews[1]:getFirstSelect()
		local curSelectUid = curSelectMo and curSelectMo.uid
		local slotActorUidList = self._locationMo.slotCharacterUid

		for i = 1, self._locationMo.slotNum do
			if i == self._slotIndex then
				table.insert(uidList, curSelectUid)
			elseif slotActorUidList[i] and slotActorUidList[i] ~= curSelectUid then
				table.insert(uidList, slotActorUidList[i])
			end
		end
	end

	return uidList
end

function CollegeRoleDispatchListModel:selectCell(index, isSelect)
	local mo = self:getByIndex(index)

	if isSelect and mo and mo.inOrder then
		GameFacade.showToast(ToastEnum.CollegeCharacterInOrder_Dispatch)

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

	CollegeRoleDispatchListModel.super.selectCell(self, index, isSelect)

	return true
end

function CollegeRoleDispatchListModel:clear()
	self._locationMo = nil
	self._selectMo = nil

	CollegeRoleDispatchListModel.super.clear(self)
end

return CollegeRoleDispatchListModel
