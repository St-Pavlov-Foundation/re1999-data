-- chunkname: @modules/logic/tac/tac/define/TacViewDefine.lua

module("modules.logic.tac.tac.define.TacViewDefine", package.seeall)

local TacViewDefine = {}

function TacViewDefine.init(module_views)
	module_views.TacActorCardView = {
		destroy = 0,
		container = "TacActorCardViewContainer",
		bgBlur = 0,
		mainRes = "modules/tac/ui/viewres/tac/tac_actorcardview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Modal,
		otherRes = {
			[1] = "modules/tac/ui/viewres/tac/tac_soldieritem.prefab",
			[2] = "modules/tac/ui/viewres/tac/tac_actorgroupitem.prefab"
		}
	}
	module_views.TacPveView = {
		destroy = 0,
		container = "TacPveViewContainer",
		mainRes = "modules/tac/ui/viewres/pve/tacpveview.prefab",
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
	module_views.TacPveRouteView = {
		destroy = 0,
		container = "TacPveRouteViewContainer",
		mainRes = "modules/tac/ui/viewres/pve/tacpverouteview.prefab",
		layer = "TOP",
		viewType = ViewType.Normal
	}
	module_views.TacPvpView = {
		destroy = 0,
		container = "TacPvpViewContainer",
		mainRes = "modules/tac/ui/viewres/pvp/tacpvpview.prefab",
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
	module_views.TacPvpLoadingView = {
		destroy = 0,
		container = "TacPvpLoadingViewContainer",
		mainRes = "modules/tac/ui/viewres/pvp/tacpvploadingview.prefab",
		layer = "TOP",
		viewType = ViewType.Normal
	}
	module_views.TacPveTechSelectView = {
		destroy = 0,
		container = "TacPveTechSelectViewContainer",
		bgBlur = 1,
		mainRes = "modules/tac/ui/viewres/pve/tacpvetechselect.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Modal,
		otherRes = {
			[1] = "modules/tac/ui/viewres/tac/tech/tactechitem.prefab"
		}
	}
	module_views.TacPveEncounterSelectView = {
		destroy = 0,
		container = "TacPveEncounterSelectViewContainer",
		mainRes = "modules/tac/ui/viewres/pve/tacencounterselectview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Modal,
		otherRes = {
			[1] = "modules/tac/ui/viewres/tac/tech/tacencounteritem.prefab"
		}
	}
	module_views.TacBattleView = {
		destroy = 0,
		container = "TacBattleViewContainer",
		mainRes = "modules/tac/ui/viewres/battle/tacbattleview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Normal
	}
	module_views.TacBattleResultView = {
		destroy = 0,
		container = "TacBattleResultViewContainer",
		bgBlur = 1,
		mainRes = "modules/tac/ui/viewres/battle/tacbattleresultview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Modal
	}
	module_views.TacOuterBeginView = {
		destroy = 0,
		container = "TacOuterBeginViewContainer",
		mainRes = "modules/tac/ui/viewres/tac/tac_beginview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Normal,
		anim = ViewAnim.Internal,
		tabRes = {
			{
				{
					NavigateButtonsView.prefabPath
				}
			}
		},
		otherRes = {
			[1] = "modules/tac/ui/viewres/tac/tac_soldieritem.prefab",
			[2] = "modules/tac/ui/viewres/tac/tac_actorgroupitem.prefab"
		}
	}
	module_views.TacOuterRecordPreviewView = {
		destroy = 0,
		container = "TacOuterRecordPreviewViewContainer",
		mainRes = "modules/tac/ui/viewres/tac/tac_recordpreviewview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Normal,
		anim = ViewAnim.Internal,
		tabRes = {
			{
				{
					NavigateButtonsView.prefabPath
				}
			}
		},
		otherRes = {
			[1] = "modules/tac/ui/viewres/tac/tac_actorgroupitem.prefab"
		}
	}
	module_views.TacOuterRecordLoadView = {
		bgBlur = 1,
		container = "TacOuterRecordLoadViewContainer",
		destroy = 0,
		mainRes = "modules/tac/ui/viewres/tac/tac_recordloadview.prefab",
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
			[1] = "modules/tac/ui/viewres/tac/tac_actorgroupitem.prefab"
		}
	}
	module_views.TacOuterMainView = {
		destroy = 0,
		container = "TacOuterMainViewContainer",
		mainRes = "modules/tac/ui/viewres/tac/tac_mainview.prefab",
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
	module_views.TacOuterPveResultView = {
		destroy = 0,
		container = "TacOuterPveResultViewContainer",
		mainRes = "modules/tac/ui/viewres/tac/tac_pveresultview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Normal,
		otherRes = {
			[1] = "modules/tac/ui/viewres/tac/tac_actorgroupitem.prefab"
		}
	}
	module_views.TacOuterPvpResultView = {
		destroy = 0,
		container = "TacOuterPvpResultViewContainer",
		mainRes = "modules/tac/ui/viewres/tac/tac_pvpresultview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Normal
	}
	module_views.TacOuterTaskView = {
		destroy = 0,
		container = "TacOuterTaskViewContainer",
		bgBlur = 1,
		mainRes = "modules/tac/ui/viewres/tac/tac_taskview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Modal,
		tabRes = {
			{
				{
					NavigateButtonsView.prefabPath
				}
			}
		},
		otherRes = {
			[1] = "modules/tac/ui/viewres/tac/tac_taskitem.prefab"
		}
	}
	module_views.TacOuterLevelView = {
		bgBlur = 1,
		container = "TacOuterLevelViewContainer",
		destroy = 0,
		mainRes = "modules/tac/ui/viewres/tac/tac_levelview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Modal,
		anim = ViewAnim.Internal,
		tabRes = {
			{
				{
					NavigateButtonsView.prefabPath
				}
			}
		},
		otherRes = {
			[1] = "modules/tac/ui/viewres/tac/tac_levelitem.prefab"
		}
	}
	module_views.TacTechView = {
		bgBlur = 1,
		container = "TacTechViewContainer",
		destroy = 0,
		mainRes = "modules/tac/ui/viewres/tac/tech/tactechview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Modal,
		anim = ViewAnim.Internal,
		tabRes = {
			{
				{
					NavigateButtonsView.prefabPath
				}
			}
		},
		otherRes = {
			[1] = "modules/tac/ui/viewres/tac/tech/tactechitem.prefab",
			[2] = "modules/tac/ui/viewres/tac/tech/tacencounteritem.prefab"
		}
	}
	module_views.TacOuterTalentView = {
		destroy = 0,
		container = "TacOuterTalentViewContainer",
		mainRes = "modules/tac/ui/viewres/tac/tac_talentview.prefab",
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
			[1] = "modules/tac/ui/viewres/tac/tac_talentitem.prefab",
			[2] = "modules/tac/ui/viewres/tac/tac_actorgroupitem.prefab"
		}
	}
	module_views.TacOuterTalentEditView = {
		destroy = 0,
		container = "TacOuterTalentEditViewContainer",
		bgBlur = 1,
		mainRes = "modules/tac/ui/viewres/tac/tac_talenteditview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Normal,
		tabRes = {
			{
				{
					NavigateButtonsView.prefabPath
				}
			},
			{
				{
					CurrencyView.prefabPath
				}
			}
		},
		otherRes = {
			[1] = "modules/tac/ui/viewres/tac/tac_talentitem.prefab",
			[2] = "modules/tac/ui/viewres/tac/tac_actorgroupitem.prefab"
		}
	}
	module_views.TacOuterRankView = {
		destroy = 0,
		container = "TacOuterRankViewContainer",
		bgBlur = 1,
		mainRes = "modules/tac/ui/viewres/tac/tac_rankview.prefab",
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
	module_views.TacOuterLevelUpgradeView = {
		destroy = 0,
		container = "TacOuterLevelUpgradeViewContainer",
		mainRes = "modules/tac/ui/viewres/tac/tac_levelupgradeview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Normal
	}
	module_views.TacSkillTipView = {
		destroy = 0,
		container = "TacSkillTipViewContainer",
		mainRes = "modules/tac/ui/viewres/tac/tac_skilltipview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Normal
	}
end

return TacViewDefine
