-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterBeginViewContainer.lua

module("modules.logic.tac.tac.view.outer.TacOuterBeginViewContainer", package.seeall)

local TacOuterBeginViewContainer = class("TacOuterBeginViewContainer", BaseViewContainer)

function TacOuterBeginViewContainer:buildViews()
	local views = {
		TacOuterBeginView.New(),
		TabViewGroup.New(1, "#go_topleft")
	}

	return views
end

function TacOuterBeginViewContainer:buildTabViews(tabContainerId)
	if tabContainerId == 1 then
		self.navigateView = NavigateButtonsView.New({
			true,
			true,
			false
		})

		return {
			self.navigateView
		}
	end
end

function TacOuterBeginViewContainer:setOverrideCloseClick(overrideCloseFunc, overrideCloseObj)
	self.navigateView:setOverrideClose(overrideCloseFunc, overrideCloseObj)
end

function TacOuterBeginViewContainer:setSetting(viewName, viewSetting)
	TacOuterBeginViewContainer.super.setSetting(self, viewName, viewSetting)

	local actorCoList = TacBattleConfig.instance:getUnitConfigList()

	if viewSetting and #actorCoList > 0 then
		for index, actorConfig in ipairs(actorCoList) do
			local actorAnimatorPath = string.format(TacEnum.ActorAnimatorPath, actorConfig.res)

			viewSetting.otherRes[actorConfig.res] = actorAnimatorPath
		end
	end
end

return TacOuterBeginViewContainer
