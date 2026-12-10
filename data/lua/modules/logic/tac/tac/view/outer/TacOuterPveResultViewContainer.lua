-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterPveResultViewContainer.lua

module("modules.logic.tac.tac.view.outer.TacOuterPveResultViewContainer", package.seeall)

local TacOuterPveResultViewContainer = class("TacOuterPveResultViewContainer", BaseViewContainer)

function TacOuterPveResultViewContainer:buildViews()
	local views = {}

	table.insert(views, TacOuterPveResultView.New())

	return views
end

function TacOuterPveResultViewContainer:setSetting(viewName, viewSetting)
	TacOuterPveResultViewContainer.super.setSetting(self, viewName, viewSetting)

	local actorCoList = TacBattleConfig.instance:getUnitConfigList()

	if viewSetting and #actorCoList > 0 then
		for index, actorConfig in ipairs(actorCoList) do
			local actorAnimatorPath = string.format(TacEnum.ActorAnimatorPath, actorConfig.res)

			viewSetting.otherRes[actorConfig.res] = actorAnimatorPath
		end
	end
end

return TacOuterPveResultViewContainer
