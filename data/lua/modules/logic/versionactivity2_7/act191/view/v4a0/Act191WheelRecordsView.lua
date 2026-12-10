-- chunkname: @modules/logic/versionactivity2_7/act191/view/v4a0/Act191WheelRecordsView.lua

module("modules.logic.versionactivity2_7.act191.view.v4a0.Act191WheelRecordsView", package.seeall)

local Act191WheelRecordsView = class("Act191WheelRecordsView", BaseView)

function Act191WheelRecordsView:onInitView()
	self._scrollRecord = gohelper.findChildScrollRect(self.viewGO, "#scroll_Record")
	self._goEmpty = gohelper.findChild(self.viewGO, "#scroll_Record/Viewport/#go_Empty")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function Act191WheelRecordsView:onClickModalMask()
	self:closeThis()
end

function Act191WheelRecordsView:_editableInitView()
	local gameInfo = Activity191Model.instance:getActInfo():getGameInfo()
	local rouletteInfo = gameInfo and gameInfo.rouletteInfo

	self.logs = rouletteInfo and rouletteInfo.logs
end

function Act191WheelRecordsView:onOpen()
	recthelper.setAnchor(self.viewGO.transform, -220, 0)
	self:buildRecordScrollView()
	self._recordModel:setList(self.logs or {})

	local logCount = self.logs and #self.logs or 0

	gohelper.setActive(self._goEmpty, logCount == 0)

	self._scrollRecord.verticalNormalizedPosition = 0
end

function Act191WheelRecordsView:buildRecordScrollView()
	if self._recordModel then
		return
	end

	self._recordModel = ListScrollModel.New()

	local scrollParam = ListScrollParam.New()

	scrollParam.scrollGOPath = "#scroll_Record"
	scrollParam.prefabType = ScrollEnum.ScrollPrefabFromView
	scrollParam.prefabUrl = "#scroll_Record/Viewport/Content/#go_DescItem"
	scrollParam.cellClass = Act191WheelRecordItem
	scrollParam.scrollDir = ScrollEnum.ScrollDirV
	scrollParam.lineCount = 1
	scrollParam.cellWidth = 482
	scrollParam.cellHeight = 44
	scrollParam.cellSpaceV = 16
	scrollParam.startSpace = 18
	scrollParam.endSpace = 28
	self._listScrollView = LuaListScrollView.New(self._recordModel, scrollParam)

	self:addChildView(self._listScrollView)
end

return Act191WheelRecordsView
