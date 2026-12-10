-- chunkname: @modules/logic/college/defines/CollegeEnum.lua

module("modules.logic.college.defines.CollegeEnum", package.seeall)

local CollegeEnum = _M

CollegeEnum.CityPrefabPath = "modules/college/scene/scenes_prefab/v4a0_m_s08_college_p.prefab"
CollegeEnum.CityLowPrefabPath = "modules/college/scene/scenes_prefab/v4a0_m_s08_college_low_p.prefab"
CollegeEnum.MapPrefabPath = "modules/college/scene/scenes_prefab/v4a0_m_s08_map_p.prefab"
CollegeEnum.MapPrefabBgPath = "modules/college/scene/scenes_prefab/v4a0_m_s08_mapbg_p.prefab"
CollegeEnum.DungeonMapCameraSizeType = {
	High = 1,
	Middle = 2,
	Low = 3
}
CollegeEnum.DungeonMapCameraSize = {
	[CollegeEnum.DungeonMapCameraSizeType.High] = 12,
	[CollegeEnum.DungeonMapCameraSizeType.Middle] = 5,
	[CollegeEnum.DungeonMapCameraSizeType.Low] = 4
}
CollegeEnum.DungeonMapCameraSize2 = {
	[CollegeEnum.DungeonMapCameraSizeType.High] = 5,
	[CollegeEnum.DungeonMapCameraSizeType.Middle] = 4
}
CollegeEnum.SceneType = {
	Map = 2,
	City = 1
}
CollegeEnum.StoryParamType = {
	BuildingId = 2,
	Pos = 1,
	Custom = -1
}
CollegeEnum.DialogDir = {
	Left = 1,
	Right = 2
}
CollegeEnum.DialogEffectType = {
	Distress = 15,
	MemoryMask = 1,
	None = 0
}
CollegeEnum.MemoryMaskPath = "effects/prefabs/story/2_1_huiyimask_01.prefab"
CollegeEnum.ConstId = {
	ShowMaxTaskNum = 15,
	OutdoorChessDialogInterval = 20,
	CoinId = 13,
	BubbleEggInterval = 22,
	BubbleEggChessModel = 23,
	MapDefaultPos = 9,
	EndTurnCoinCost = 2,
	BubbleEggProbability = 21,
	ExtraBuildingPaths = 19,
	BubbleDialogIntervalTime = 10,
	CityDefaultPos = 8,
	CurrencyUpdateDuration = 14,
	ChessMoveRouteInterval = 18,
	MaxActorNum = 1
}
CollegeEnum.MsgPushType = {
	StatusDel = 13,
	BuildingUpdate = 11,
	PropUpdate = 8,
	CharacterDel = 4,
	CharacterUpdate = 3,
	OrderComplete = 10,
	ItemDel = 2,
	MilestoneUpdate = 9,
	AreaUpdate = 5,
	TaskUpdate = 6,
	CheckAndCompareScene = 1999,
	ItemUpdate = 1,
	EventBoxUpdate = 14,
	MilestoneInfoUpdate = 18,
	StatusUpdate = 12,
	CharacterChainUpdate = 7,
	PlayerInfoUpdate = 15
}
CollegeEnum.MsgPushTypeToName = GameUtil.listToDict(CollegeEnum.MsgPushType, nil, true)
CollegeEnum.Rare = {
	Bronze = 1,
	Silver = 2,
	Gold = 3
}
CollegeEnum.TaskState = {
	Finish = 2,
	Doing = 1,
	Reward = 3
}
CollegeEnum.TaskMixType = {
	Other = 2,
	First = 1
}
CollegeEnum.PrefabPath = {
	RolePanel = "modules/college/ui/viewres/college_rolepanelitem.prefab",
	RoleItem = "modules/college/ui/viewres/college_roleitem.prefab",
	MilestoneThemeItem = "modules/college/ui/viewres/college_milestonethemeitem.prefab",
	FlyEffect = "modules/college/ui/viewres/college_flyeffect.prefab",
	Currency = "modules/college/ui/viewres/college_currencybar.prefab"
}
CollegeEnum.ItemType = {
	Resource = 2,
	Story = 3,
	Power = 1
}
CollegeEnum.CurrencyItemTypeList = {
	CollegeEnum.ItemType.Resource
}
CollegeEnum.RecruitCurrencyItemIdList = {
	4002001,
	4002002
}
CollegeEnum.RefineCurrencyItemIdList = {
	4002001,
	4002003
}
CollegeEnum.BuildingType = {
	ProduceResource = "produceResource",
	Market = "market",
	RecruitCharacter = "recruitCharacter",
	TrainCharacter = "trainCharacter",
	OpenReward = "openReward"
}
CollegeEnum.StoryType = {
	ImageText2 = 2,
	ImageText1 = 1
}
CollegeEnum.BuildingViewType = {
	Upgrade = 2,
	Info = 1,
	Dispatch = 3
}
CollegeEnum.OrderState = {
	Done = 2,
	Doing = 1,
	None = 0
}
CollegeEnum.BuildingActorSlotState = {
	Use = 2,
	Lock = 0,
	Empty = 1
}
CollegeEnum.ItemCostColorType = {
	Light = 1,
	Order = 3,
	Dark = 2
}
CollegeEnum.ItemCostColor = {
	[CollegeEnum.ItemCostColorType.Order] = {
		Enough = "#F5F4E1",
		NotEnough = "#C8364E"
	},
	[CollegeEnum.ItemCostColorType.Light] = {
		Enough = "#DDD4BC",
		NotEnough = "#C8364E"
	},
	[CollegeEnum.ItemCostColorType.Dark] = {
		Enough = "#000000",
		NotEnough = "#C8364E"
	}
}
CollegeEnum.ItemIdToAttrSuffix = {
	[4002003] = 3,
	[4002002] = 2,
	[4002004] = 4,
	[4002001] = 1
}
CollegeEnum.AttrId = {
	AreaBaseItem3 = 3003,
	BuildingBaseItem3 = 1003,
	BuildingRecruitCostTotal = -7,
	BuildingItem2 = -12,
	AreaBaseItem4 = 3004,
	BuildingBaseItem1 = 1001,
	RoleRefineCostFix = 9012,
	BuildingBaseItem2 = 1002,
	PlayerBaseItem3 = 6003,
	BuildingRefineCostFix = 9002,
	RoleUpgradeCostRate = 5000,
	BuildingRecruitCostFix = 9001,
	PlayerBaseItem4 = 6004,
	PlayerBaseItem1 = 6001,
	AreaItem1 = -21,
	RoleRecruitCostFix = 9011,
	PlayerBaseItem2 = 6002,
	BuildingItem3 = -13,
	AreaBaseItem2 = 3002,
	BuildingBaseItem4 = 1004,
	AreaBaseItem1 = 3001,
	AreaItem4 = -24,
	PlayerRecruitCostFix = 9021,
	PlayerRefineCostFix = 9022,
	AreaItem2 = -22,
	AreaItem3 = -23,
	BuildingItem4 = -14,
	BuildingItem1 = -11,
	BuildingRefineCostTotal = -8
}
CollegeEnum.StoryNodeStatus = {
	Unlocked = 1,
	Locked = 0,
	Active = 2
}
CollegeEnum.AreaStatus = {
	Suspend = 3,
	Unexplore = 1,
	Explored = 4,
	Exploring = 2,
	None = 0
}
CollegeEnum.ServerMsgReason = {
	RecruitCharacter = 11,
	EventReward = 9,
	None = 0
}
CollegeEnum.CharacterRelationColor = {
	SLFramework.UGUI.GuiHelper.ParseColor("#FFFFFF"),
	SLFramework.UGUI.GuiHelper.ParseColor("#154c98"),
	(SLFramework.UGUI.GuiHelper.ParseColor("#981528"))
}
CollegeEnum.RelationShipBoardPage = {
	Dungeon = 2,
	College = 1
}
CollegeEnum.RelationShipBoardPageType = {
	[CollegeEnum.RelationShipBoardPage.College] = {
		1,
		3,
		5
	},
	[CollegeEnum.RelationShipBoardPage.Dungeon] = {
		2,
		4,
		6
	}
}
CollegeEnum.RelationShipBoardPageTypeAll = {}

for k, v in pairs(CollegeEnum.RelationShipBoardPageType) do
	for i, vv in ipairs(v) do
		table.insert(CollegeEnum.RelationShipBoardPageTypeAll, vv)
	end
end

CollegeEnum.PrefsKey = {
	RelationShipBoardFirstOpenCha = 2,
	RelationShipBoardFirstOpenLine = 3,
	RelationShipBoardFirstOpenTeam = 1,
	CampNewFlag = 4
}
CollegeEnum.ActorType = {
	Npc = "npc",
	Unique = "unique"
}
CollegeEnum.RewardStatus = {
	Canget = 2,
	Hasget = 3,
	None = 1
}
CollegeEnum.CharacterClickState = {
	Default = 0,
	NoClick = 1
}
CollegeEnum.StoryNodeType = {
	Milestone = 2,
	Instant = 3,
	MapElement = 1
}
CollegeEnum.MilestoneThemeUIPath = {
	"#go_Root/#go_Unselect/#simage_panebgmask",
	"#go_Root/Image_numbg",
	"#go_Root/titlebg"
}
CollegeEnum.ThemeScaleOffset = 200
CollegeEnum.ThemeCenterScale = 2

return CollegeEnum
