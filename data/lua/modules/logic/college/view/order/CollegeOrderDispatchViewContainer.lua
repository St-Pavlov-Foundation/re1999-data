-- chunkname: @modules/logic/college/view/order/CollegeOrderDispatchViewContainer.lua

module("modules.logic.college.view.order.CollegeOrderDispatchViewContainer", package.seeall)

local CollegeOrderDispatchViewContainer = class("CollegeOrderDispatchViewContainer", CollegeRoleBaseViewContainer)

function CollegeOrderDispatchViewContainer:buildMainViews()
	return {
		CollegeOrderDispatchView.New(),
		CollegeVisibleBaseView.New()
	}
end

function CollegeOrderDispatchViewContainer:onContainerInit()
	CollegeOrderDispatchViewContainer.super.onContainerInit(self)
	self._model:clear()
end

function CollegeOrderDispatchViewContainer:getRoleCellClass()
	return CollegeRoleDispatchListItem
end

function CollegeOrderDispatchViewContainer:getRoleListModelCls()
	return CollegeOrderDispatchListModel
end

return CollegeOrderDispatchViewContainer
