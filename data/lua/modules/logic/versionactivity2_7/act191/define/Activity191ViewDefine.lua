-- chunkname: @modules/logic/versionactivity2_7/act191/define/Activity191ViewDefine.lua

module("modules.logic.versionactivity2_7.act191.define.Activity191ViewDefine", package.seeall)

local Activity191ViewDefine = class("Activity191ViewDefine")

function Activity191ViewDefine.init(module_views)
	module_views.Act191MainView = {
		destroy = 0,
		container = "Act191MainViewContainer",
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191mainview.prefab",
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
	module_views.Act191BadgeView = {
		destroy = 0,
		container = "Act191BadgeViewContainer",
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191badgeview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Full
	}
	module_views.Act191InfoView = {
		destroy = 0,
		container = "Act191InfoViewContainer",
		maskAlpha = 0,
		bgBlur = 0,
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191infoview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Modal,
		tabRes = {
			{
				{
					NavigateButtonsView.prefabPath
				}
			}
		}
	}
	module_views.Act191StoreView = {
		destroy = 0,
		container = "Act191StoreViewContainer",
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191storeview.prefab",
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
	module_views.Act191InitBuildView = {
		destroy = 0,
		container = "Act191InitBuildViewContainer",
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191initbuildview.prefab",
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
			Activity191Enum.PrefabPath.HeroHeadItem,
			Activity191Enum.PrefabPath.FetterItem
		}
	}
	module_views.Act191StageView = {
		destroy = 0,
		container = "Act191StageViewContainer",
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191stageview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Full,
		tabRes = {
			{
				{
					NavigateButtonsView.prefabPath
				}
			}
		},
		otherRes = {
			Activity191Enum.PrefabPath.NodeListItem,
			Activity191Enum.PrefabPath.TeamComp
		}
	}
	module_views.Act191ShopView = {
		destroy = 0,
		container = "Act191ShopViewContainer",
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191shopview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Full,
		tabRes = {
			{
				{
					NavigateButtonsView.prefabPath
				}
			}
		},
		otherRes = {
			Activity191Enum.PrefabPath.NodeListItem,
			Activity191Enum.PrefabPath.TeamComp,
			Activity191Enum.PrefabPath.HeroHeadItem
		}
	}
	module_views.Act191EnhancePickView = {
		destroy = 0,
		container = "Act191EnhancePickViewContainer",
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191enhancepickview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Full
	}
	module_views.Act191AdventureView = {
		destroy = 0,
		container = "Act191AdventureViewContainer",
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191adventureview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Full,
		tabRes = {
			{
				{
					NavigateButtonsView.prefabPath
				}
			}
		},
		otherRes = {
			Activity191Enum.PrefabPath.RewardItem
		}
	}
	module_views.Act191HeroGroupView = {
		destroy = 0,
		container = "Act191HeroGroupViewContainer",
		bgBlur = 4,
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191herogroupview.prefab",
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
			Activity191Enum.PrefabPath.FetterItem,
			Activity191Enum.PrefabPath.RewardItem
		}
	}
	module_views.Act191EnemyInfoView = {
		destroy = 0,
		container = "Act191EnemyInfoViewContainer",
		bgBlur = 1,
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191enemyinfoview.prefab",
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
			Activity191Enum.PrefabPath.HeroHeadItem,
			Activity191Enum.PrefabPath.FetterItem
		}
	}
	module_views.Act191HeroEditView = {
		container = "Act191HeroEditViewContainer",
		destroy = 5,
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191heroeditview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Full,
		anim = ViewAnim.Default,
		customAnimBg = {
			"bg"
		},
		tabRes = {
			{
				{
					NavigateButtonsView.prefabPath
				}
			}
		},
		otherRes = {
			Activity191Enum.PrefabPath.HeroEditItem,
			Activity191Enum.PrefabPath.FetterItem
		}
	}
	module_views.Act191CharacterExSkillView = {
		container = "Act191CharacterExSkillViewContainer",
		destroy = 0,
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191characterexskillview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Full,
		anim = ViewAnim.Default,
		otherRes = {
			[1] = "ui/viewres/character/characterskilldescripte.prefab"
		},
		tabRes = {
			{
				{
					NavigateButtonsView.prefabPath
				}
			}
		},
		customAnimBg = {
			"bg"
		}
	}
	module_views.Act191HeroTipView = {
		destroy = 0,
		container = "Act191HeroTipViewContainer",
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191herotipview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Normal
	}
	module_views.Act191CollectionTipView = {
		destroy = 0,
		container = "Act191CollectionTipViewContainer",
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191collectiontipview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Normal
	}
	module_views.Act191EnhanceTipView = {
		destroy = 0,
		container = "Act191EnhanceTipViewContainer",
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191enhancetipview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Normal
	}
	module_views.Act191FetterTipView = {
		destroy = 0,
		container = "Act191FetterTipViewContainer",
		bgBlur = 0,
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191fettertipview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Modal,
		otherRes = {
			Activity191Enum.PrefabPath.HeroHeadItem
		}
	}
	module_views.Act191FightSuccView = {
		destroy = 0,
		container = "Act191FightSuccViewContainer",
		bgBlur = 1,
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191fightsuccview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Modal,
		otherRes = {
			Activity191Enum.PrefabPath.BossHpItem,
			Activity191Enum.PrefabPath.RewardItem
		}
	}
	module_views.Act191SettlementView = {
		destroy = 0,
		container = "Act191SettlementViewContainer",
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191settlementview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Full,
		otherRes = {
			Activity191Enum.PrefabPath.NodeListItem,
			Activity191Enum.PrefabPath.FetterItem
		}
	}
	module_views.Act191CharacterTipView = {
		bgBlur = 2,
		container = "Act191CharacterTipViewContainer",
		maskAlpha = 0,
		destroy = 0,
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191charactertipview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Modal,
		anim = ViewAnim.Default,
		customAnimBg = {
			"#go_passiveskilltip/talentbg"
		}
	}
	module_views.Act191CharacterDestinyView = {
		destroy = 0,
		container = "Act191CharacterDestinyViewContainer",
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191characterdestinyview.prefab",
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
	module_views.Act191SwitchView = {
		destroy = 0,
		container = "Act191SwitchViewContainer",
		bgBlur = 0.5,
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191switchview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Normal
	}
	module_views.Act191BuffTipView = {
		destroy = 10,
		container = "Act191BuffTipViewContainer",
		bgBlur = 0,
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191bufftipview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Normal,
		anim = ViewAnim.Default
	}
	module_views.Act191ItemView = {
		destroy = 0,
		container = "Act191ItemViewContainer",
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191itemview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Modal
	}
	module_views.Act191GetView = {
		destroy = 0,
		container = "Act191GetViewContainer",
		bgBlur = 1,
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191getview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Modal,
		otherRes = {
			Activity191Enum.PrefabPath.HeroHeadItem
		}
	}
	module_views.Act191CollectionView = {
		destroy = 0,
		container = "Act191CollectionViewContainer",
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191collectionview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Full,
		tabRes = {
			{
				{
					NavigateButtonsView.prefabPath
				}
			}
		},
		otherRes = {
			Activity191Enum.PrefabPath.CollectionItem,
			Activity191Enum.PrefabPath.HeroHeadItem
		}
	}
	module_views.Act191AssistantView = {
		destroy = 0,
		container = "Act191AssistantViewContainer",
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191assistantview.prefab",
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
	module_views.Act191CollectionChangeView = {
		destroy = 0,
		container = "Act191CollectionChangeViewContainer",
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191collectionchangeview.prefab",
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
					"ui/viewres/versionactivity_2_7/act191/act191collectiontipview.prefab"
				}
			}
		},
		otherRes = {
			Activity191Enum.PrefabPath.CollectionItem
		}
	}
	module_views.Act191CollectionGetView = {
		destroy = 0,
		container = "Act191CollectionGetViewContainer",
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191collectiongetview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Modal,
		otherRes = {
			Activity191Enum.PrefabPath.CollectionItem
		}
	}
	module_views.Act191EnhanceView = {
		destroy = 0,
		container = "Act191EnhanceViewContainer",
		maskAlpha = 0,
		bgBlur = 0,
		mainRes = "ui/viewres/versionactivity_2_7/act191/act191enhanceview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Modal
	}
	module_views.Act191WheelView = {
		destroy = 0,
		container = "Act191WheelViewContainer",
		mainRes = "ui/viewres/versionactivity_2_7/act191/v4a2/act191wheelview.prefab",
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
			Activity191Enum.PrefabPath.TeamComp
		}
	}
	module_views.Act191BallEquipView = {
		destroy = 0,
		container = "Act191BallEquipViewContainer",
		bgBlur = 0,
		mainRes = "ui/viewres/versionactivity_2_7/act191/v4a2/act191ballequipview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Modal,
		anim = ViewAnim.Internal
	}
	module_views.Act191WheelRecordsView = {
		destroy = 0,
		container = "Act191WheelRecordsViewContainer",
		bgBlur = 0,
		mainRes = "ui/viewres/versionactivity_2_7/act191/v4a2/act191wheelrecordsview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Modal,
		anim = ViewAnim.Internal
	}
	module_views.Act191WheelTipView = {
		destroy = 0,
		container = "Act191WheelTipViewContainer",
		bgBlur = 0,
		mainRes = "ui/viewres/versionactivity_2_7/act191/v4a2/act191wheeltipview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Modal,
		anim = ViewAnim.Internal
	}
	module_views.Act191WheelGetView = {
		destroy = 0,
		container = "Act191WheelGetViewContainer",
		bgBlur = 1,
		mainRes = "ui/viewres/versionactivity_2_7/act191/v4a2/act191wheelgetview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Modal,
		anim = ViewAnim.Internal,
		otherRes = {
			Activity191Enum.PrefabPath.HeroHeadItem
		}
	}
	module_views.Act191WheelCheckView = {
		destroy = 0,
		container = "Act191WheelCheckViewContainer",
		bgBlur = 0,
		mainRes = "ui/viewres/versionactivity_2_7/act191/v4a2/act191wheelcheckview.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Modal,
		anim = ViewAnim.Internal
	}
end

return Activity191ViewDefine
