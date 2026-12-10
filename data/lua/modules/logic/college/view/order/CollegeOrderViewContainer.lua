-- chunkname: @modules/logic/college/view/order/CollegeOrderViewContainer.lua

module("modules.logic.college.view.order.CollegeOrderViewContainer", package.seeall)

local CollegeOrderViewContainer = class("CollegeOrderViewContainer", BaseViewContainer)

function CollegeOrderViewContainer:buildViews()
	return {
		CollegeOrderView.New(),
		CollegeCurrencyView.New("#go_righttop"),
		TabViewGroup.New(1, "#go_topleft")
	}
end

function CollegeOrderViewContainer:buildTabViews(tabContainerId)
	if tabContainerId == 1 then
		self.navigationView = NavigateButtonsView.New({
			true,
			false,
			false
		})

		return {
			self.navigationView
		}
	end
end

return CollegeOrderViewContainer
