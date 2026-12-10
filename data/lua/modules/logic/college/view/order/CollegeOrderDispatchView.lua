-- chunkname: @modules/logic/college/view/order/CollegeOrderDispatchView.lua

module("modules.logic.college.view.order.CollegeOrderDispatchView", package.seeall)

local CollegeOrderDispatchView = class("CollegeOrderDispatchView", CollegeRoleDispatchView)

function CollegeOrderDispatchView:onInitView()
	CollegeOrderDispatchView.super.onInitView(self)

	self._goitem = gohelper.findChild(self.viewGO, "Right/#go_vertical/#go_Order/label/items/#go_item")

	gohelper.setActive(self._goDispatch, false)
	gohelper.setActive(self._goOrder, true)
end

function CollegeOrderDispatchView:initViewParam()
	self._selectMos = self.viewParam.selectMos
	self._slotIndex = self.viewParam.slotIndex or 1
	self._orderMo = self.viewParam.orderMo
	self._heroUidToMatchOrderIndex = self.viewParam.heroUidToMatchOrderIndex
	self._conditionIds = self.viewParam.conditionIds
	self._maxDispatchNum = self.viewParam.orderMo.co.num
end

function CollegeOrderDispatchView:initData()
	self._roleListModel:initList(self._slotIndex, self._maxDispatchNum, self._selectMos, self._orderMo, self._heroUidToMatchOrderIndex)
	self._roleListModel:switchBatch(true)
end

function CollegeOrderDispatchView:_btnConfirmOnClick()
	local selectUidList = self._roleListModel:getDispatchUidList()

	CollegeController.instance:dispatchEvent(CollegeEvent.OrderDispatcherSelect, selectUidList)
	self:closeThis()
end

function CollegeOrderDispatchView:getPanelClass()
	return CollegeOrderDispatchPanelItem
end

function CollegeOrderDispatchView:refreshBtnVisible()
	CollegeOrderDispatchView.super.refreshBtnVisible(self)

	local datas = {}
	local selectUidList = self._roleListModel:getDispatchUidList()

	for i, v in ipairs(self._conditionIds) do
		local isVaild = CollegeOrderConditionHelper.getCondition(v, true, selectUidList)

		table.insert(datas, isVaild and 1 or 0)
	end

	gohelper.CreateObjList(self, self._createItem, datas, nil, self._goitem)
end

function CollegeOrderDispatchView:_createItem(obj, data, index)
	local on = gohelper.findChild(obj, "#go_on")
	local off = gohelper.findChild(obj, "#go_off")
	local txtIndex = gohelper.findChildTextMesh(obj, "#txt_index")

	gohelper.setActive(on, data == 1)
	gohelper.setActive(off, data == 0)

	txtIndex.text = string.format("<color=#%s>%d</color>", data == 1 and "f6edcc" or "9d313c", index)
end

return CollegeOrderDispatchView
