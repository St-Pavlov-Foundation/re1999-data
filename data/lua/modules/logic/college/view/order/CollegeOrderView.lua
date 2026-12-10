-- chunkname: @modules/logic/college/view/order/CollegeOrderView.lua

module("modules.logic.college.view.order.CollegeOrderView", package.seeall)

local CollegeOrderView = class("CollegeOrderView", BaseView)

function CollegeOrderView:onInitView()
	self.gotabitem = gohelper.findChild(self.viewGO, "#scroll_tabs/Viewport/tabs/#go_tab")
	self.goinfo = gohelper.findChild(self.viewGO, "Right")
end

function CollegeOrderView:addEvents()
	CollegeController.instance:registerCallback(CollegeEvent.ClickOrderTab, self._onTabClick, self)
	CollegeController.instance:registerCallback(CollegeEvent.UpdateBuilding, self._onBuildingUpdate, self)
end

function CollegeOrderView:removeEvents()
	CollegeController.instance:unregisterCallback(CollegeEvent.ClickOrderTab, self._onTabClick, self)
	CollegeController.instance:unregisterCallback(CollegeEvent.UpdateBuilding, self._onBuildingUpdate, self)
end

function CollegeOrderView:onOpen()
	CollegeAudioHelper.instance:playAudio(CollegeAudioEnum.OpenMarketOrder)
	CollegeHelper.instance:setViewVisible(self.viewName, true, {
		ViewName.CollegeMainView,
		ViewName.CollegeBuildingView
	})

	local buildingMo = CollegeModel.instance:getBuildingMoByType(CollegeEnum.BuildingType.Market)

	if not buildingMo then
		return
	end

	self._orderMo = buildingMo.orderProp
	self._maxOrder = 0

	local datas = {}
	local list = lua_college_building_level.configDict[buildingMo.id]

	for i, v in ipairs(list) do
		local orderCount = tonumber(v.param) or 0

		if orderCount > self._maxOrder then
			for _ = self._maxOrder + 1, orderCount do
				table.insert(datas, v.level)
			end

			self._maxOrder = orderCount
		end
	end

	self._tabs = {}

	gohelper.CreateObjList(self, self._createTab, datas, nil, self.gotabitem, CollegeOrderTabItem)

	self._curIndex = 1
	self._infoComp = MonoHelper.addNoUpdateLuaComOnceToGo(self.goinfo, CollegeOrderInfoItem)

	self._infoComp:updateInfo(self._orderMo.orders[self._curIndex], 1)
end

function CollegeOrderView:_createTab(obj, data, index)
	obj:setTabData(self._orderMo, data, index)

	self._tabs[index] = obj
end

function CollegeOrderView:_onTabClick(index)
	if index == self._curIndex then
		return
	end

	self._curIndex = index

	self._infoComp:updateInfo(self._orderMo.orders[self._curIndex], self._curIndex)
end

function CollegeOrderView:_onBuildingUpdate()
	for index, orderMo in ipairs(self._orderMo.orders) do
		local started = self._tabs[index]:_refreshOrder(orderMo)

		if index == self._curIndex then
			self._infoComp:updateInfo(orderMo, index, started)

			if started then
				CollegeAudioHelper.instance:playAudio(CollegeAudioEnum.NewEntry)
			end
		end
	end
end

function CollegeOrderView:onClose()
	CollegeHelper.instance:setViewVisible(self.viewName, false)
end

return CollegeOrderView
