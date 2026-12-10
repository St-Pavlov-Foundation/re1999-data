-- chunkname: @modules/logic/versionactivity2_7/act191/view/v4a0/Act191WheelCheckView.lua

module("modules.logic.versionactivity2_7.act191.view.v4a0.Act191WheelCheckView", package.seeall)

local Act191WheelCheckView = class("Act191WheelCheckView", BaseView)

function Act191WheelCheckView:onInitView()
	self._btnClose = gohelper.findChildButtonWithAudio(self.viewGO, "root/#btn_Close")
	self._goArea1 = gohelper.findChild(self.viewGO, "root/#go_Area1")
	self._scrollList1 = gohelper.findChildScrollRect(self.viewGO, "root/#go_Area1/#scroll_List1")
	self._goItem1 = gohelper.findChild(self.viewGO, "root/#go_Area1/#scroll_List1/Viewport/Content/#go_Item1")
	self._goEmpty1 = gohelper.findChild(self.viewGO, "root/#go_Area1/#go_Empty1")
	self._goArea2 = gohelper.findChild(self.viewGO, "root/#go_Area2")
	self._scrollList2 = gohelper.findChildScrollRect(self.viewGO, "root/#go_Area2/#scroll_List2")
	self._goItem2 = gohelper.findChild(self.viewGO, "root/#go_Area2/#scroll_List2/Viewport/Content/#go_Item2")
	self._goEmpty2 = gohelper.findChild(self.viewGO, "root/#go_Area2/#go_Empty2")
	self._goArea3 = gohelper.findChild(self.viewGO, "root/#go_Area3")
	self._scrollList3 = gohelper.findChildScrollRect(self.viewGO, "root/#go_Area3/#scroll_List3")
	self._goItem3 = gohelper.findChild(self.viewGO, "root/#go_Area3/#scroll_List3/Viewport/Content/#go_Item3")
	self._goEmpty3 = gohelper.findChild(self.viewGO, "root/#go_Area3/#go_Empty3")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function Act191WheelCheckView:addEvents()
	self._btnClose:AddClickListener(self._btnCloseOnClick, self)
end

function Act191WheelCheckView:removeEvents()
	self._btnClose:RemoveClickListener()
end

function Act191WheelCheckView:onClickModalMask()
	self:closeThis()
end

function Act191WheelCheckView:_btnCloseOnClick()
	self:closeThis()
end

function Act191WheelCheckView:onOpen()
	self.boolList = {}

	local gameInfo = Activity191Model.instance:getActInfo():getGameInfo()
	local enhanceIds = gameInfo.warehouseInfo.enhanceId

	for _, id in ipairs(enhanceIds) do
		local config = Activity191Config.instance:getEnhanceCo(gameInfo.actId, id)

		if config then
			local type = config.type
			local go = self["_goItem" .. type]
			local cloneGo = gohelper.cloneInPlace(go)
			local txtDesc = gohelper.findChildText(cloneGo, "txt_Desc")

			txtDesc.text = config.desc

			if not self.boolList[type] then
				self.boolList[type] = true
			end
		end
	end

	for i = 1, 3 do
		local goItem = self["_goItem" .. i]

		gohelper.setActive(goItem, false)

		local goEmpty = self["_goEmpty" .. i]

		gohelper.setActive(goEmpty, not self.boolList[i])
	end
end

return Act191WheelCheckView
