-- chunkname: @modules/logic/versionactivity4_2/enter/view/subview/VersionActivity4_2TacEnterViewContainer.lua

module("modules.logic.versionactivity4_2.enter.view.subview.VersionActivity4_2TacEnterViewContainer", package.seeall)

local VersionActivity4_2TacEnterViewContainer = class("VersionActivity4_2TacEnterViewContainer", BaseViewContainer)

function VersionActivity4_2TacEnterViewContainer:buildViews()
	local views = {}

	table.insert(views, VersionActivity4_2TacEnterView.New())

	return views
end

return VersionActivity4_2TacEnterViewContainer
