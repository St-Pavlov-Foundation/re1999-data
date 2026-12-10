-- chunkname: @modules/logic/tac/pve/view/TacPveViewContainer.lua

module("modules.logic.tac.pve.view.TacPveViewContainer", package.seeall)

local TacPveViewContainer = class("TacPveViewContainer", BaseViewContainer)

function TacPveViewContainer:buildViews()
	self._pveView = TacPveView.New()

	return {
		self._pveView,
		TabViewGroup.New(1, "#go_topleft")
	}
end

function TacPveViewContainer:buildTabViews(tabContainerId)
	if tabContainerId == 1 then
		local navigateView = NavigateButtonsView.New({
			true,
			false,
			false
		})

		navigateView:setOverrideClose(self._pveView.onClickClose, self._pveView)

		return {
			navigateView
		}
	end
end

return TacPveViewContainer
