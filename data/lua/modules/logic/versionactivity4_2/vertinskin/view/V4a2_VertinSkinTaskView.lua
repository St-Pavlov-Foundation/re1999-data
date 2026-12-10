-- chunkname: @modules/logic/versionactivity4_2/vertinskin/view/V4a2_VertinSkinTaskView.lua

module("modules.logic.versionactivity4_2.vertinskin.view.V4a2_VertinSkinTaskView", package.seeall)

local V4a2_VertinSkinTaskView = class("V4a2_VertinSkinTaskView", V4a2_VertinSkinBaseView)

function V4a2_VertinSkinTaskView:onInitView()
	self._goTask = gohelper.findChild(self.viewGO, "Task")
	self._goTaskItemTemplate = gohelper.findChild(self.viewGO, "Task/#go_taskitem")

	gohelper.setActive(self._goTaskItemTemplate, false)

	self._itemList = {}
end

function V4a2_VertinSkinTaskView:addEvents()
	self:addEventCb(V4a2_VertinSkinController.instance, V4a2_VertinSkinEvent.TaskListUpdate, self.refreshUI, self)
end

function V4a2_VertinSkinTaskView:removeEvents()
	self:removeEventCb(V4a2_VertinSkinController.instance, V4a2_VertinSkinEvent.TaskListUpdate, self.refreshUI, self)
end

function V4a2_VertinSkinTaskView:refreshUI()
	self:_clearItems()

	if not self._actId then
		return
	end

	local configList = V4a2_VertinSkinConfig.instance:getListTaskConfigList(self._actId)
	local layout = V4a2_VertinSkinEnum.TaskLayout

	for i, config in ipairs(configList) do
		local itemGo = gohelper.clone(self._goTaskItemTemplate, self._goTask, "taskitem_" .. config.id)

		gohelper.setActive(itemGo, true)

		local col = (i - 1) % layout.ColumnCount
		local row = math.floor((i - 1) / layout.ColumnCount)
		local x = (2 * col - (layout.ColumnCount - 1)) * layout.ColumnOffsetX

		transformhelper.setLocalPosXY(itemGo.transform, x, -row * layout.RowOffsetY)

		local item = V4a2_VertinSkinTaskItem.New()

		item:init(itemGo, self)
		item:onUpdateMO(V4a2_VertinSkinModel.instance:getTaskMo(self._actId, config.id), config)
		table.insert(self._itemList, item)
	end
end

function V4a2_VertinSkinTaskView:_clearItems()
	for _, item in ipairs(self._itemList) do
		item:onDestroyView()
		gohelper.destroy(item.viewGO)
	end

	tabletool.clear(self._itemList)
end

function V4a2_VertinSkinTaskView:onDestroyView()
	V4a2_VertinSkinTaskView.super.onDestroyView(self)
	self:_clearItems()
end

return V4a2_VertinSkinTaskView
