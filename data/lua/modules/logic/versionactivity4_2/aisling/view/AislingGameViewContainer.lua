-- chunkname: @modules/logic/versionactivity4_2/aisling/view/AislingGameViewContainer.lua

module("modules.logic.versionactivity4_2.aisling.view.AislingGameViewContainer", package.seeall)

local AislingGameViewContainer = class("AislingGameViewContainer", BaseViewContainer)

function AislingGameViewContainer:buildViews()
	local views = {}

	table.insert(views, AislingGameView.New())
	table.insert(views, TabViewGroup.New(1, "#go_topleft"))

	return views
end

function AislingGameViewContainer:buildTabViews(tabContainerId)
	if tabContainerId == 1 then
		self.navigateView = NavigateButtonsView.New({
			true,
			false,
			false
		})

		self.navigateView:setOverrideClose(self.overrideCloseFunc, self)

		return {
			self.navigateView
		}
	end
end

function AislingGameViewContainer:overrideCloseFunc()
	AislingController.instance:openExitTipView()
end

return AislingGameViewContainer
