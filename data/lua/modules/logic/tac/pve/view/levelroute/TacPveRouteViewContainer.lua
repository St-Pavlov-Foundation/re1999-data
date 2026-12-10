-- chunkname: @modules/logic/tac/pve/view/levelroute/TacPveRouteViewContainer.lua

module("modules.logic.tac.pve.view.levelroute.TacPveRouteViewContainer", package.seeall)

local TacPveRouteViewContainer = class("TacPveRouteViewContainer", BaseViewContainer)

function TacPveRouteViewContainer:buildViews()
	self.routeView = TacPveRouteView.New()

	return {
		self.routeView
	}
end

function TacPveRouteViewContainer:playOpenTransition()
	self.routeView:playOpenAnimation()
end

return TacPveRouteViewContainer
