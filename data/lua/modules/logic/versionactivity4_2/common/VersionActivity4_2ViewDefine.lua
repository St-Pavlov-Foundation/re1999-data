-- chunkname: @modules/logic/versionactivity4_2/common/VersionActivity4_2ViewDefine.lua

module("modules.logic.versionactivity4_2.common.VersionActivity4_2ViewDefine", package.seeall)

local VersionActivity4_2ViewDefine = class("VersionActivity4_2ViewDefine")

function VersionActivity4_2ViewDefine.init(module_views)
	VersionActivity4_2ViewDefine.initEnter(module_views)
	VersionActivity4_2ViewDefine.initNgqz(module_views)
	VersionActivity4_2ViewDefine.initAisling(module_views)
end

function VersionActivity4_2ViewDefine.initEnter(module_views)
	module_views.VersionActivity4_2EnterView = {
		destroy = 0,
		container = "VersionActivity4_2EnterViewContainer",
		mainRes = "ui/viewres/versionactivity_4_2/v4a2_enter/v4a2_enterview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Full,
		tabRes = {
			{
				{
					NavigateButtonsView.prefabPath
				}
			},
			{
				{
					"ui/viewres/versionactivity_4_2/v4a2_enter/v4a2_dungeonenterview.prefab"
				},
				{
					"modules/college/ui/viewres/college_enterview_4_2.prefab"
				},
				{
					"ui/viewres/versionactivity_4_2/v4a2_tac/v4a2_tac_enterview.prefab"
				},
				{
					"ui/viewres/versionactivity_3_1/v3a1_enter/v3a1_act191enterview.prefab"
				},
				{
					"ui/viewres/versionactivity_4_2/v4a2_ngqz/v4a2_ngqz_enterview.prefab"
				},
				{
					"ui/viewres/versionactivity_4_2/v4a2_aisilin/v4a2_aisilin_enterview.prefab"
				},
				{
					"ui/viewres/dungeon/rolestory/rolestoryenterview.prefab"
				},
				{
					"ui/viewres/versionactivity_1_4/v1a4_bossrush/v4a1_bossrush/v4a1_bossrush_enterview.prefab"
				},
				{
					"ui/viewres/activity/show/activityweekwalkdeepshowview.prefab"
				},
				{
					"ui/viewres/tower/towermainentryview.prefab"
				},
				{
					"ui/viewres/activity/show/activiyweekwalkheartshowview.prefab"
				},
				{
					"ui/viewres/cloudredemption/cloudredemption_enterview.prefab"
				}
			}
		}
	}
end

function VersionActivity4_2ViewDefine.initNgqz(module_views)
	module_views.NgqzGameView = {
		destroy = 0,
		container = "NgqzGameViewContainer",
		mainRes = "ui/viewres/versionactivity_4_2/v4a2_ngqz/v4a2_ngqz_gameview.prefab",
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
	module_views.NgqzGameEnterView = {
		destroy = 0,
		container = "NgqzGameEnterViewContainer",
		bgBlur = 4,
		mainRes = "ui/viewres/versionactivity_4_2/v4a2_ngqz/v4a2_ngqz_gameenterview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Normal,
		anim = ViewAnim.Internal
	}
	module_views.NgqzLevelView = {
		destroy = 0,
		container = "NgqzLevelViewContainer",
		mainRes = "ui/viewres/versionactivity_4_2/v4a2_ngqz/v4a2_ngqz_levelview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Full,
		anim = ViewAnim.Internal,
		tabRes = {
			{
				{
					NavigateButtonsView.prefabPath
				}
			}
		},
		otherRes = {
			[1] = "ui/viewres/versionactivity_4_2/v4a2_ngqz/v4a2_ngqz_levelitem.prefab"
		}
	}
	module_views.NgqzTaskView = {
		bgBlur = 0,
		container = "NgqzTaskViewContainer",
		destroy = 0,
		mainRes = "ui/viewres/versionactivity_4_2/v4a2_ngqz/v4a2_ngqz_taskview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Normal,
		anim = ViewAnim.Default,
		tabRes = {
			{
				{
					NavigateButtonsView.prefabPath
				}
			}
		},
		otherRes = {
			[1] = "ui/viewres/versionactivity_4_2/v4a2_ngqz/v4a2_ngqz_taskitem.prefab"
		}
	}
	module_views.NgqzResultView = {
		destroy = 0,
		container = "NgqzResultViewContainer",
		bgBlur = 0,
		mainRes = "ui/viewres/versionactivity_4_2/v4a2_ngqz/v4a2_ngqz_resultview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Modal,
		anim = ViewAnim.Default
	}
end

function VersionActivity4_2ViewDefine.initAisling(module_views)
	module_views.AislingLevelView = {
		destroy = 0,
		container = "AislingLevelViewContainer",
		mainRes = "ui/viewres/versionactivity_4_2/v4a2_aisilin/v4a2_aisilin_levelview.prefab",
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
			[1] = "ui/viewres/versionactivity_4_2/v4a2_aisilin/v4a2_aisilin_levelitem.prefab"
		}
	}
	module_views.AislingTaskView = {
		bgBlur = 0,
		container = "AislingTaskViewContainer",
		destroy = 0,
		mainRes = "ui/viewres/versionactivity_4_2/v4a2_aisilin/v4a2_aisilin_taskview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Normal,
		anim = ViewAnim.Default,
		tabRes = {
			{
				{
					NavigateButtonsView.prefabPath
				}
			}
		},
		otherRes = {
			[1] = "ui/viewres/versionactivity_4_2/v4a2_aisilin/v4a2_aisilin_taskitem.prefab"
		}
	}
	module_views.AislingGameView = {
		destroy = 0,
		container = "AislingGameViewContainer",
		mainRes = "ui/viewres/versionactivity_4_2/v4a2_aisilin/v4a2_aisilin_gameview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Full,
		tabRes = {
			{
				{
					NavigateButtonsView.prefabPath
				}
			}
		}
	}
	module_views.AislingExitTipView = {
		destroy = 0,
		container = "AislingExitTipViewContainer",
		bgBlur = 1,
		mainRes = "ui/viewres/versionactivity_4_2/v4a2_aisilin/v4a2_aisilin_quittipview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Modal
	}
	module_views.AislingResultView = {
		destroy = 0,
		container = "AislingResultViewContainer",
		bgBlur = 1,
		mainRes = "ui/viewres/versionactivity_4_2/v4a2_aisilin/v4a2_aisilin_resultview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Modal
	}
	module_views.AislingStartView = {
		destroy = 0,
		container = "AislingStartViewContainer",
		bgBlur = 1,
		mainRes = "ui/viewres/versionactivity_4_2/v4a2_aisilin/v4a2_aisilin_gamestartview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Modal,
		anim = ViewAnim.Internal
	}
	module_views.AislingBlackView = {
		destroy = 1,
		container = "AislingBlackViewContainer",
		mainRes = "ui/viewres/scene/loadingblackview.prefab",
		layer = "TOP",
		viewType = ViewType.Normal,
		anim = ViewAnim.Default,
		customAnimFadeTime = {
			0,
			0.2
		}
	}
end

return VersionActivity4_2ViewDefine
