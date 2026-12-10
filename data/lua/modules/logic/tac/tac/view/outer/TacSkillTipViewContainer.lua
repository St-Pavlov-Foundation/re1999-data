-- chunkname: @modules/logic/tac/tac/view/outer/TacSkillTipViewContainer.lua

module("modules.logic.tac.tac.view.outer.TacSkillTipViewContainer", package.seeall)

local TacSkillTipViewContainer = class("TacSkillTipViewContainer", BaseViewContainer)

function TacSkillTipViewContainer:buildViews()
	local views = {}

	table.insert(views, TacSkillTipView.New())

	return views
end

return TacSkillTipViewContainer
