-- chunkname: @modules/logic/tac/battle/asset/assetenum/TacBattleAssetEnum.lua

module("modules.logic.tac.battle.asset.assetenum.TacBattleAssetEnum", package.seeall)

local TacBattleAssetEnum = _M

TacBattleAssetEnum.ChessType = {
	Priest = 10003,
	Engineer = 10004,
	MeleeBoss = 10009,
	Infantry = 10000,
	Cavalry = 10001,
	HeroCommander = 10008,
	RangedBoss = 10010,
	Archer = 10005,
	Assassin = 10002,
	Warlock = 10007,
	Mage = 10006
}
TacBattleAssetEnum.CampId = {
	Player = 1,
	Enemy = 2
}
TacBattleAssetEnum.BridgeTarget = {
	Leader = 4,
	FirstColumn = 2,
	ChessType = 1,
	LastColumn = 3
}
TacBattleAssetEnum.AnimState = {
	Skill2 = "skill2",
	Attack = "attack",
	Idle = "idle",
	Death = "die",
	Skill1 = "skill1",
	Run = "run"
}
TacBattleAssetEnum.CueType = {
	JjmjHeal = 9,
	TxmjCold = 19,
	TjmjSkill1 = 3,
	ChargingUp = 30,
	Resurrection = 31,
	TxmjBurn = 17,
	StatusDebuff = 36,
	ZcahzSkill2 = 23,
	ChessMerge = 35,
	PwmjSkill1 = 11,
	TpdsSkill2 = 15,
	MwmjSkill1 = 2,
	Inspired = 37,
	ResurrectionChannel = 38,
	TechUpgrade = 34,
	TpdsRoot = 14,
	TxmjFireHit = 26,
	WpyySlamHit = 28,
	HitEffect = 1,
	WpyyBorn = 29,
	ChessUpgrade = 33,
	TpdsSkill1 = 13,
	GsqsHit = 6,
	TjmjSkill2 = 4,
	TpdsRun = 12,
	JjmjSkill2 = 10,
	ZcahzSkill1 = 22,
	WpyyAttack = 20,
	JhmjSkill1 = 7,
	GsqsSkill1 = 5,
	TxmjSkill1 = 16,
	WpyySkill1 = 21,
	TxmjSkill2 = 18,
	JhmjNightmareHit = 24,
	ZcahzSkill1Ground = 25,
	Stun = 32,
	JhmjSkill2Hit = 8,
	TxmjIceHit = 27
}
TacBattleAssetEnum.ProjectileType = {
	JjmjHeal = 2,
	JhmjAttack = 5,
	FbmjAttack = 3,
	TxmjAttack = 4,
	JhmjPiercing = 6,
	TpdsAttack = 7,
	FbmjPiercing = 8,
	JjmjAttack = 1
}
TacBattleAssetEnum.CueAttachType = {
	Root = 1,
	Center = 2
}
TacBattleAssetEnum.CueFlipMode = {
	MirrorX = 2,
	RotateY = 1
}
TacBattleAssetEnum.CueDurationPolicy = {
	Infinite = 1,
	Duration = 2
}
TacBattleAssetEnum.EffectCueType = {
	Executed = 1,
	OnActive = 3,
	WhileActive = 2
}
TacBattleAssetEnum.TimelineNotify = {
	PlayCue = "playCue",
	Teleport = "teleport",
	Hit = "hit",
	Main = "main",
	Projectile = "projectile"
}

return TacBattleAssetEnum
