-- chunkname: @modules/logic/versionactivity4_2/aisling/view/AislingStartViewContainer.lua

module("modules.logic.versionactivity4_2.aisling.view.AislingStartViewContainer", package.seeall)

local AislingStartViewContainer = class("AislingStartViewContainer", BaseViewContainer)

function AislingStartViewContainer:buildViews()
	local views = {}

	table.insert(views, AislingStartView.New())

	return views
end

return AislingStartViewContainer
