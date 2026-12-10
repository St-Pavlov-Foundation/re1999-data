-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterRecordPreviewViewContainer.lua

module("modules.logic.tac.tac.view.outer.TacOuterRecordPreviewViewContainer", package.seeall)

local TacOuterRecordPreviewViewContainer = class("TacOuterRecordPreviewViewContainer", BaseViewContainer)

function TacOuterRecordPreviewViewContainer:buildViews()
	local views = {
		TacOuterRecordPreviewView.New(),
		TabViewGroup.New(1, "#go_topleft")
	}

	return views
end

function TacOuterRecordPreviewViewContainer:buildTabViews(tabContainerId)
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

function TacOuterRecordPreviewViewContainer:setSetting(viewName, viewSetting)
	TacOuterRecordPreviewViewContainer.super.setSetting(self, viewName, viewSetting)

	local actorCoList = TacBattleConfig.instance:getUnitConfigList()

	if viewSetting and #actorCoList > 0 then
		for index, actorConfig in ipairs(actorCoList) do
			local actorAnimatorPath = string.format(TacEnum.ActorAnimatorPath, actorConfig.res)

			viewSetting.otherRes[actorConfig.res] = actorAnimatorPath
		end
	end
end

return TacOuterRecordPreviewViewContainer
