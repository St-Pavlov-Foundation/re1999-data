-- chunkname: @modules/logic/college/view/order/CollegeOrderDispatchPanelItem.lua

module("modules.logic.college.view.order.CollegeOrderDispatchPanelItem", package.seeall)

local CollegeOrderDispatchPanelItem = class("CollegeOrderDispatchPanelItem", CollegeRoleDispatchPanelItem)

function CollegeOrderDispatchPanelItem:getEntryClass()
	return CollegeOrderDispatchEntryItem
end

return CollegeOrderDispatchPanelItem
