-- chunkname: @modules/logic/tac/pvp/view/main/TacPvpViewContainer.lua

module("modules.logic.tac.pvp.view.main.TacPvpViewContainer", package.seeall)

local TacPvpViewContainer = class("TacPvpViewContainer", BaseViewContainer)

function TacPvpViewContainer:buildViews()
	self._pvpView = TacPvpView.New()

	return {
		self._pvpView,
		TabViewGroup.New(1, "#go_topleft")
	}
end

function TacPvpViewContainer:playOpenTransition()
	self:onPlayOpenTransitionFinish()
end

function TacPvpViewContainer:buildTabViews(tabContainerId)
	if tabContainerId == 1 then
		local navigateView = NavigateButtonsView.New({
			true,
			false,
			false
		})

		navigateView:setOverrideClose(self._pvpView.onClickClose, self._pvpView)

		return {
			navigateView
		}
	end
end

return TacPvpViewContainer
