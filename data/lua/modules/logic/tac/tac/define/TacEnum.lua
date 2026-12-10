-- chunkname: @modules/logic/tac/tac/define/TacEnum.lua

module("modules.logic.tac.tac.define.TacEnum", package.seeall)

local TacEnum = _M

TacEnum.ActivityId = 14204
TacEnum.ActorAnimatorPath = "modules/tac/ui/actor/units/%s/anim/animator.controller"
TacEnum.EnableActorStarVfx = false
TacEnum.ActorOutlineWidth = 1
TacEnum.MergeArrowOffset = {
	x = -30,
	y = 30
}
TacEnum.ActorHeight = {
	LeaderSkill = 100,
	Talent = 250,
	TalentEditSlot = 150,
	FightSlot = 140,
	FightDrag = 180,
	RecordPreview = 140,
	TechView = 250,
	CardItem = 220
}
TacEnum.NormalActorColor = "#FFFFFF"
TacEnum.LockActorColor = "#3A3A3A"
TacEnum.RankColor = {
	"#BF2E11",
	"#324BB6",
	"#AC5320",
	"#272525"
}
TacEnum.TagOutlineColor = {
	"#683c1c",
	"#683c1c",
	"#202e5a",
	"#443d5e",
	"#552927",
	"#354836"
}
TacEnum.RareOutlineColor = {
	"#000000",
	"#39584a",
	"#42566c",
	"#443d5e",
	"#866a16",
	"#834e3c"
}
TacEnum.TalentOutlineColor = {
	"#000000",
	"#102f48",
	"#37216f",
	"#683b00"
}
TacEnum.TalentMaxColor = "#DA5F4B"
TacEnum.TalentNormalColor = "#FFFFFF"
TacEnum.LightColorList = {
	"#273938",
	"#AA4101",
	"#78680B",
	"#A30000",
	"#27682E",
	"#324BB6"
}
TacEnum.DarkColorList = {
	"#F1F1F1",
	"#E99B56",
	"#D2C197",
	"#D97373",
	"#65B96F",
	"#6384E5"
}
TacEnum.FightSkillTipPos = Vector2(-240, 0)
TacEnum.ResultPopUpSkinGet = "TacPveResultPopUpSkinGet"
TacEnum.TalentAttrColor = {
	SelectOutline = "#442218",
	NormalOutline = "#353e4c",
	Select = "#ffb39d",
	Normal = "#ffffff"
}
TacEnum.LevelType = {
	Boss = 3,
	Encounter = 2,
	AsyncPvp = 4,
	Battle = 1
}
TacEnum.PveState = {
	Fighting = 1,
	EventPending = 2,
	Preparing = 0
}
TacEnum.PveNodeResult = {
	Lose = 2,
	EncounterComplete = 3,
	Win = 1
}
TacEnum.PrepareOperationType = {
	UpgradeBattlefield = 5,
	Formation = 6,
	RoundStart = 9,
	Recruit = 1,
	Merge = 7,
	SelectTech = 4,
	DrawTech = 3,
	Sell = 2,
	SelectSpecialty = 8
}
TacEnum.FreeTrainingSource = {
	Expedition = 2,
	Leader20004 = 1,
	Encounter60142 = 3,
	None = 0
}
TacEnum.BeginPageIndex = {
	Leader = 2,
	Actor = 3,
	Difficulty = 1
}
TacEnum.UnlockType = {
	Difficulty = 2,
	Level = 1,
	None = 0
}
TacEnum.ActorType = {
	Actor = 1
}
TacEnum.TechnologyType = {
	Attribute = 1
}
TacEnum.ActorAttr = {
	Attack = 20002,
	MoveSpeed = 20008,
	Hp = 20001,
	AttackSpeed = 20005,
	SkillCD = 20018,
	Defense = 20003
}
TacEnum.ActorAttrList = {
	TacEnum.ActorAttr.Hp,
	TacEnum.ActorAttr.Attack,
	TacEnum.ActorAttr.Defense,
	TacEnum.ActorAttr.MoveSpeed,
	TacEnum.ActorAttr.AttackSpeed,
	TacEnum.ActorAttr.SkillCD
}
TacEnum.AttributeSourceType = {
	Technology = 3,
	Talent = 2,
	PvpRule = 6,
	Base = 1,
	Leader = 5,
	Encounter = 4
}
TacEnum.LeaderId = {
	Argus = 20002,
	Voyager = 20006
}
TacEnum.TechPropShowType = {
	Tech = 1,
	Encounter = 2
}
TacEnum.PvpState = {
	HeroGroup = 1,
	Fight = 2,
	Match = 3,
	None = 0
}
TacEnum.FightResult = {
	Lose = 2,
	Win = 1
}
TacEnum.SaveResult = {
	Auto = 1,
	NotPass = 3,
	NoSave = 4,
	ManualSave = 2
}
TacEnum.PlayMode = {
	Pvp = 1,
	Pve = 2,
	None = 0
}
TacEnum.ButtonName = {
	TalentEdit = "洗词条",
	Task = "任务",
	Rank = "排行榜",
	Pve = "PVE",
	Pvp = "PVP",
	Level = "玩家等级奖励",
	RecordStart = "开始PVP"
}
TacEnum.FightSettleState = {
	Quit = "主动返回退出",
	Lose = "失败",
	Reset = "重置",
	Win = "成功"
}
TacEnum.ConstId = {
	PveSellPrice = 401,
	PvpLoseHp = 103,
	SelectActorMaxNum = 2,
	PveRecruitSlotCount = 4,
	TalentUnlockDiff = 28,
	PvpWinAddExp = 16,
	ActorMaxNum = 3,
	PveEnemyPlayerHp = 105,
	TalentLockCostRate = 8,
	BattleFeverTimeScale = 205,
	PveTechnologyRefreshCount = 301,
	TalentCost = 13,
	PveTechnologyDrawCount = 302,
	PveEncounterDrawCount = 303,
	PveRecruitCost = 12,
	PvpInitialHp = 102,
	PveSpecialtyChessMaxLevel = 203,
	PveEnemyMonsterHp = 104,
	BattleFeverDuration = 206,
	PvpUnlockDiff = 19,
	PveChessMaxLevel = 202,
	BattleFeverTime = 201,
	PvpEnemyHp = 106,
	BoardUnitCheckAttrIds = 107,
	PveInitialHp = 101,
	PvpWinAddCoin = 18
}
TacEnum.LocalPrefsKey = {
	UnlockActorIdList = "TacUnlockActorIdList"
}

return TacEnum
