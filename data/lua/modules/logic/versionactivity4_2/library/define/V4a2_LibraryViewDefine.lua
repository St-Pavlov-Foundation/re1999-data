-- chunkname: @modules/logic/versionactivity4_2/library/define/V4a2_LibraryViewDefine.lua

module("modules.logic.versionactivity4_2.library.define.V4a2_LibraryViewDefine", package.seeall)

local V4a2_LibraryViewDefine = {}

function V4a2_LibraryViewDefine.init(module_views)
	module_views.V4a2_Library_SeaLevelView = {
		destroy = 0,
		container = "V4a2_Library_SeaLevelViewContainer",
		mainRes = "ui/viewres/versionactivity_4_1/v4a1_library/v4a1_library_sealevelview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Normal,
		tabRes = {
			{
				{
					NavigateButtonsView.prefabPath
				}
			}
		},
		otherRes = {
			[1] = "ui/viewres/versionactivity_4_1/v4a1_library/v4a1_library_sealevelitem.prefab"
		}
	}
	module_views.V4a2_Library_SeaGameView = {
		destroy = 0,
		container = "V4a2_Library_SeaGameViewContainer",
		bgBlur = 2,
		mainRes = "ui/viewres/versionactivity_4_1/v4a1_library/v4a1_library_seagameview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Normal,
		tabRes = {
			{
				{
					NavigateButtonsView.prefabPath
				}
			}
		}
	}
	module_views.V4a2_Library_SeaPauseView = {
		destroy = 0,
		container = "V4a2_Library_SeaPauseViewContainer",
		bgBlur = 1,
		mainRes = "ui/viewres/versionactivity_4_1/v4a1_library/v4a1_library_seapauseview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Normal
	}
	module_views.V4a2_Library_SeaResultView = {
		destroy = 0,
		container = "V4a2_Library_SeaResultViewContainer",
		bgBlur = 1,
		mainRes = "ui/viewres/versionactivity_4_1/v4a1_library/v4a1_library_searesultview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Normal
	}
end

return V4a2_LibraryViewDefine
