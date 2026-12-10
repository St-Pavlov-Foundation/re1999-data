-- chunkname: @modules/logic/vertinuiswitch/model/VertinUISwitchListModel.lua

module("modules.logic.vertinuiswitch.model.VertinUISwitchListModel", package.seeall)

local VertinUISwitchListModel = class("VertinUISwitchListModel", MixScrollModel)

function VertinUISwitchListModel:onInit()
	return
end

function VertinUISwitchListModel:reInit()
	return
end

function VertinUISwitchListModel:initMoList()
	self:setMoList()
end

function VertinUISwitchListModel:setMoList()
	local curSelectId = VertinUISwitchModel.instance:getSelectStyleId()
	local moList = VertinUISwitchModel.instance:getStyleMoList()

	table.sort(moList, VertinUISwitchListModel.sortMo)
	self:setList(moList)

	if curSelectId then
		self:onSelect(curSelectId, true)
	else
		for i, mo in ipairs(moList) do
			if mo:isUse() then
				self:_onSelectByMo(mo, true)

				return
			end
		end
	end

	for _, scrollView in ipairs(self._scrollViews) do
		for i = 0, #self._cellInfoList - 1 do
			local cell = scrollView:getCsScroll():GetRenderCell(i)

			if cell then
				gohelper.setActive(cell.gameObject, i < #moList)
			end
		end
	end
end

function VertinUISwitchListModel.sortMo(x, y)
	if x:isUse() then
		return true
	end

	if y:isUse() then
		return false
	end

	if x:isUnlock() ~= y:isUnlock() then
		return x:isUnlock()
	end

	if x:getRare() ~= y:getRare() then
		return x:getRare() > y:getRare()
	end

	return x.co.id < y.co.id
end

function VertinUISwitchListModel:onSelect(id, isSelect)
	local mo = self:getById(id)

	self:_onSelectByMo(mo, isSelect)
end

function VertinUISwitchListModel:_onSelectByMo(mo, isSelect)
	local index = self:getIndex(mo)

	self._selectedCellIndex = index

	self:refreshScroll()
end

function VertinUISwitchListModel:getSelectMo()
	return self:getByIndex(self._selectedCellIndex)
end

function VertinUISwitchListModel:refreshScroll()
	for _, scrollView in ipairs(self._scrollViews) do
		scrollView:refreshScroll()
	end
end

function VertinUISwitchListModel:getInfoList(scrollGO)
	self._cellInfoList = self._cellInfoList or {}

	local list = self:getList()

	for i, mo in ipairs(list) do
		local mixCellInfo = self._cellInfoList[i] or SLFramework.UGUI.MixCellInfo.New(MainSceneSwitchEnum.ItemTypeUnSelected, MainSceneSwitchEnum.ItemHeight, i)

		if i == self._selectedCellIndex then
			mixCellInfo.type = MainSceneSwitchEnum.ItemTypeSelected
			mixCellInfo.lineLength = MainSceneSwitchEnum.ItemHeight
		else
			mixCellInfo.type = MainSceneSwitchEnum.ItemTypeUnSelected
			mixCellInfo.lineLength = MainSceneSwitchEnum.ItemUnSelectedHeight
		end

		self._cellInfoList[i] = mixCellInfo
	end

	return self._cellInfoList
end

VertinUISwitchListModel.instance = VertinUISwitchListModel.New()

return VertinUISwitchListModel
