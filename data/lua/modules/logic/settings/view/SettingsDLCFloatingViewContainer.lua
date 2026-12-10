-- chunkname: @modules/logic/settings/view/SettingsDLCFloatingViewContainer.lua

module("modules.logic.settings.view.SettingsDLCFloatingViewContainer", package.seeall)

local SettingsDLCFloatingViewContainer = class("SettingsDLCFloatingViewContainer", BaseViewContainer)

function SettingsDLCFloatingViewContainer:buildViews()
	local scrollParam = ListScrollParam.New()

	scrollParam.scrollGOPath = "#go_move/scroll"
	scrollParam.prefabType = ScrollEnum.ScrollPrefabFromView
	scrollParam.prefabUrl = "#go_move/scroll/Viewport/Content/#go_item"
	scrollParam.cellClass = SettingsDLCFloatingItem
	scrollParam.scrollDir = ScrollEnum.ScrollDirV
	scrollParam.lineCount = 1
	scrollParam.cellWidth = 778
	scrollParam.cellHeight = 212
	scrollParam.cellSpaceH = 0
	scrollParam.cellSpaceV = 4
	scrollParam.startSpace = 0
	self._dlcScroll = LuaListScrollView.New(DLCDownloadQueueModel.instance, scrollParam)

	return {
		self._dlcScroll,
		SettingsDLCFloatingView.New()
	}
end

function SettingsDLCFloatingViewContainer:onContainerClickModalMask()
	ViewMgr.instance:closeView(ViewName.SettingsDLCFloatingView)
end

return SettingsDLCFloatingViewContainer
