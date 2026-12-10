-- chunkname: @modules/logic/tac/pvp/view/loading/TacPvpLoadingViewContainer.lua

module("modules.logic.tac.pvp.view.loading.TacPvpLoadingViewContainer", package.seeall)

local TacPvpLoadingViewContainer = class("TacPvpLoadingViewContainer", BaseViewContainer)

function TacPvpLoadingViewContainer:buildViews()
	self.loadingView = TacPvpLoadingView.New()

	return {
		self.loadingView
	}
end

function TacPvpLoadingViewContainer:playOpenTransition()
	self.loadingView:playOpenAnimation()
end

return TacPvpLoadingViewContainer
