-- chunkname: @modules/logic/versionactivity4_2/aisling/define/AislingEnum.lua

module("modules.logic.versionactivity4_2.aisling.define.AislingEnum", package.seeall)

local AislingEnum = _M

AislingEnum.MapNodeType = {
	PowerBean = 3,
	Bean = 2,
	Passage = 5,
	Exit = 4,
	Wall = 1,
	Enter = 0
}
AislingEnum.MapNodeTypeValid = {}

for _, nodeType in pairs(AislingEnum.MapNodeType) do
	AislingEnum.MapNodeTypeValid[nodeType] = true
end

AislingEnum.MapNodeTypeFallback = AislingEnum.MapNodeType.Passage
AislingEnum.MapSizeSplit = "#"
AislingEnum.MapDataEntitySplit = "|"
AislingEnum.MapDataFieldSplit = "#"
AislingEnum.MapDataField = {
	NodeType = 3,
	X = 1,
	Y = 2
}
AislingEnum.ConfigCellIndexOffset = 1
AislingEnum.EnemyDataEntitySplit = "|"
AislingEnum.EnemyDataFieldSplit = "#"
AislingEnum.EnemyDataField = {
	GhostId = 3,
	X = 1,
	Y = 2
}
AislingEnum.Direction = {
	Down = 3,
	Up = 1,
	Right = 2,
	Left = 4
}
AislingEnum.DirectionOrder = {
	AislingEnum.Direction.Up,
	AislingEnum.Direction.Right,
	AislingEnum.Direction.Down,
	AislingEnum.Direction.Left
}
AislingEnum.DirectionOffset = {
	[AislingEnum.Direction.Up] = {
		x = 0,
		y = -1
	},
	[AislingEnum.Direction.Right] = {
		x = 1,
		y = 0
	},
	[AislingEnum.Direction.Down] = {
		x = 0,
		y = 1
	},
	[AislingEnum.Direction.Left] = {
		x = -1,
		y = 0
	}
}
AislingEnum.OppositeDirection = {
	[AislingEnum.Direction.Up] = AislingEnum.Direction.Down,
	[AislingEnum.Direction.Right] = AislingEnum.Direction.Left,
	[AislingEnum.Direction.Down] = AislingEnum.Direction.Up,
	[AislingEnum.Direction.Left] = AislingEnum.Direction.Right
}
AislingEnum.DefaultFacingDirection = AislingEnum.Direction.Right
AislingEnum.DirectionIconScaleX = {
	[AislingEnum.Direction.Right] = 1,
	[AislingEnum.Direction.Left] = -1
}
AislingEnum.StepSecondsUnit = 0.001
AislingEnum.GhostBehavior = {
	Ambusher = 3,
	Blocker = 5,
	Chaser = 2,
	Patroller = 4,
	Wanderer = 1
}
AislingEnum.FrightenedMode = {
	Farthest = 1
}
AislingEnum.DefaultFrightenedMode = AislingEnum.FrightenedMode.Farthest
AislingEnum.DefaultBlockPointRate = 0.5
AislingEnum.GhostBlockWaitTicks = 3
AislingEnum.PatrolCornerRateList = {
	{
		x = 0,
		y = 0
	},
	{
		x = 1,
		y = 0
	},
	{
		x = 0,
		y = 1
	},
	{
		x = 1,
		y = 1
	}
}
AislingEnum.TextColor = {
	NoFinish = "#EB9B56",
	Finish = "#77EEC5"
}
AislingEnum.GameState = {
	Ready = 1,
	Won = 4,
	Caught = 3,
	Playing = 2
}
AislingEnum.GhostAlpha = {
	Idle = 0.5,
	Frightened = 0.8,
	Normal = 1
}
AislingEnum.RoleAlpha = {
	PowerAlarm = 0.4,
	Normal = 1
}
AislingEnum.PowerAlarmBlinkInterval = 150
AislingEnum.GhostRebornBlinkInterval = 120
AislingEnum.GhostIconNameFormat = "v4a2_aisilin_ghost_%02d"
AislingEnum.GhostItemIconPath = "#txt_Descr/#txt_Enemy/Image_v4a2_aisilin_game_dou2"
AislingEnum.PlayerState = {
	Devour = 3,
	Energized = 2,
	Normal = 1
}
AislingEnum.DevourRange = 2
AislingEnum.DefaultReadyFlowSeconds = 0.1
AislingEnum.ArrowButtonPath = {
	[AislingEnum.Direction.Up] = "#go_joyPoint/#go_joystick/#go_background/btn_up",
	[AislingEnum.Direction.Right] = "#go_joyPoint/#go_joystick/#go_background/btn_right",
	[AislingEnum.Direction.Down] = "#go_joyPoint/#go_joystick/#go_background/btn_down",
	[AislingEnum.Direction.Left] = "#go_joyPoint/#go_joystick/#go_background/btn_left"
}
AislingEnum.KeyboardDirectionList = {
	{
		direction = AislingEnum.Direction.Up,
		keyCodeList = {
			UnityEngine.KeyCode.W,
			UnityEngine.KeyCode.UpArrow
		}
	},
	{
		direction = AislingEnum.Direction.Right,
		keyCodeList = {
			UnityEngine.KeyCode.D,
			UnityEngine.KeyCode.RightArrow
		}
	},
	{
		direction = AislingEnum.Direction.Down,
		keyCodeList = {
			UnityEngine.KeyCode.S,
			UnityEngine.KeyCode.DownArrow
		}
	},
	{
		direction = AislingEnum.Direction.Left,
		keyCodeList = {
			UnityEngine.KeyCode.A,
			UnityEngine.KeyCode.LeftArrow
		}
	}
}
AislingEnum.DefaultEntryCell = {
	x = 0,
	y = 0
}
AislingEnum.UnitTemplateName = {
	Role = "#go_RoleItem",
	End = "#go_End",
	Eat = "#go_EatItem"
}
AislingEnum.NodeTypeToUnitTemplate = {
	[AislingEnum.MapNodeType.Exit] = "End",
	[AislingEnum.MapNodeType.Bean] = "Eat",
	[AislingEnum.MapNodeType.PowerBean] = "Eat"
}
AislingEnum.BeanIconNameFormat = "v4a2_aisilin_game_dou%d"
AislingEnum.MapNodeTypeToBeanType = {
	[AislingEnum.MapNodeType.Bean] = 1,
	[AislingEnum.MapNodeType.PowerBean] = 2
}
AislingEnum.EatTypeNodeName = {
	[AislingEnum.MapNodeType.Bean] = "#type1",
	[AislingEnum.MapNodeType.PowerBean] = "#type2"
}
AislingEnum.EatItemAnim = {
	Close = "close",
	Open = "open"
}
AislingEnum.EntityType = {
	Player = 1,
	Ghost = 2
}
AislingEnum.EntityTemplateKey = {
	[AislingEnum.EntityType.Player] = "Role",
	[AislingEnum.EntityType.Ghost] = "Role"
}
AislingEnum.EntityNodeNameFormat = {
	[AislingEnum.EntityType.Player] = "entity_player",
	[AislingEnum.EntityType.Ghost] = "entity_ghost_%d"
}
AislingEnum.IconNodeName = "#image_Icon"
AislingEnum.RoleStepNodeName = {
	[AislingEnum.PlayerState.Normal] = "#Step1",
	[AislingEnum.PlayerState.Energized] = "#Step2"
}
AislingEnum.RoleDieNodeName = "die"
AislingEnum.RoleAnim = {
	Born = "born",
	Die = "die",
	Step2 = "step2",
	Step1 = "step1",
	Eat = "eat"
}
AislingEnum.RoleEatDuration = 0.667
AislingEnum.RoleBornDuration = 0.5
AislingEnum.GhostAnim = {
	Idle = "ghost_idle",
	Reset = "ghost_reset",
	Die = "ghost_die"
}
AislingEnum.GhostDieDuration = 0.333
AislingEnum.GhostResetDuration = 0.333
AislingEnum.RoleEffectNodeName = {
	[AislingEnum.MapNodeType.Bean] = "#get",
	[AislingEnum.MapNodeType.PowerBean] = "#switch"
}
AislingEnum.RoleEffectDuration = 2
AislingEnum.RoleSwitchBackNodeName = "#switchback"
AislingEnum.RoleSwitchBackDuration = 1
AislingEnum.CellWallNodeName = "#image_wall"
AislingEnum.WallMaskResPath = "singlebg/v4a2_aisilin_singlebg/v4a2_aisilin_game_mask.png"
AislingEnum.WallMaskMaterialResPath = "ui/materials/dynamic/v4a2_aisilin_wallmask.mat"
AislingEnum.WallMaskCropAnchorX = 0
AislingEnum.WallMaskCropAnchorY = 0
AislingEnum.WallDirectionAngle = {
	[AislingEnum.Direction.Up] = 90,
	[AislingEnum.Direction.Right] = 0,
	[AislingEnum.Direction.Down] = 270,
	[AislingEnum.Direction.Left] = 180
}
AislingEnum.WallDirectionRandomList = {
	AislingEnum.Direction.Up,
	AislingEnum.Direction.Right,
	AislingEnum.Direction.Down,
	AislingEnum.Direction.Left
}
AislingEnum.DefaultWallDirection = AislingEnum.Direction.Right
AislingEnum.WallImageAlphaScale = 0.8
AislingEnum.MapUnitSizeRate = 1
AislingEnum.EntitySizeRate = 1
AislingEnum.GhostScale = 1
AislingEnum.ExitFinishNodeName = "#finish"
AislingEnum.ExitFinishDuration = 1
AislingEnum.LifeItemNodeNameFormat = "life_item_%d"
AislingEnum.LifeItemBgNodeName = "Image_v4a2_aisilin_game_lifebg"
AislingEnum.LifeItemIconNodeName = "Image_v4a2_aisilin_game_life"
AislingEnum.LifeAnim = {
	Idle = "idle",
	Die = "die"
}
AislingEnum.LifeDieDuration = 1
AislingEnum.ScreenBlockKey = "AislingScreenBlock"
AislingEnum.GuideId = {
	GamePlay = 42301
}
AislingEnum.GuidePauseKey = {
	Exit = "OnAislingExitPause",
	Power = "OnAislingPowerPause"
}
AislingEnum.GuidePauseTimeout = 30
AislingEnum.DefaultInitialLives = 3
AislingEnum.BlackCurtainTimeout = 5
AislingEnum.ReadyAnim = {
	Close = "close",
	Open = "open"
}
AislingEnum.ReadyStage = {
	Ready = 2,
	Waiting = 1,
	Close = 3,
	Finish = 5,
	Go = 4
}
AislingEnum.GoAnimDuration = 2.5
AislingEnum.ConstId = {
	StarTime = 2,
	ReadyTime = 1
}
AislingEnum.ResetConfirmMsgId = MessageBoxIdDefine.Activity130GameRestart
AislingEnum.RestartConfirmMsgId = MessageBoxIdDefine.PushBoxReset
AislingEnum.ExitConfirmMsgId = MessageBoxIdDefine.Activity130PuzzleExit

return AislingEnum
