-- chunkname: @modules/logic/college/view/order/CollegeOrderDispatchEntryItem.lua

module("modules.logic.college.view.order.CollegeOrderDispatchEntryItem", package.seeall)

local CollegeOrderDispatchEntryItem = class("CollegeOrderDispatchEntryItem", CollegeRoleBaseEntryItem)

function CollegeOrderDispatchEntryItem:refreshOtherUI()
	local isTendency = CollegeConfig.instance:isEntryTendencyBuilding(self._entryId, CollegeConfig.instance:getBuildingIdByType(CollegeEnum.BuildingType.Market))

	gohelper.setActive(self._goLike, isTendency)
end

return CollegeOrderDispatchEntryItem
