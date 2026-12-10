-- chunkname: @modules/logic/versionactivity4_2/ngqz/view/NgqzResultViewContainer.lua

module("modules.logic.versionactivity4_2.ngqz.view.NgqzResultViewContainer", package.seeall)

local NgqzResultViewContainer = class("NgqzResultViewContainer", BaseViewContainer)

function NgqzResultViewContainer:buildViews()
	local views = {}

	table.insert(views, NgqzResultView.New())

	return views
end

return NgqzResultViewContainer
