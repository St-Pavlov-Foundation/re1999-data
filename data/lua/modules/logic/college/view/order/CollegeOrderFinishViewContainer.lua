-- chunkname: @modules/logic/college/view/order/CollegeOrderFinishViewContainer.lua

module("modules.logic.college.view.order.CollegeOrderFinishViewContainer", package.seeall)

local CollegeOrderFinishViewContainer = class("CollegeOrderFinishViewContainer", BaseViewContainer)

function CollegeOrderFinishViewContainer:buildViews()
	return {
		CollegeOrderFinishView.New()
	}
end

return CollegeOrderFinishViewContainer
