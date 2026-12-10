-- chunkname: @modules/logic/tac/battle/define/TacBattleEnum.lua

module("modules.logic.tac.battle.define.TacBattleEnum", package.seeall)

local TacBattleEnum = _M

TacBattleEnum.AbilityEventSource = {
	ActorMgr = 3,
	Caster = 1,
	Target = 4,
	World = 2
}
TacBattleEnum.BridgeApplyType = {
	LeaderAbility = 4,
	Effect = 1,
	MaxHpShield = 3,
	EffectByTargetCount = 2
}
TacBattleEnum.BattlePhase = {
	Settling = 3,
	Running = 2,
	Idle = 1
}
TacBattleEnum.SpeedLevelTimeScales = {
	1,
	1.35,
	1.7
}
TacBattleEnum.ActorScale = 0.8
TacBattleEnum.CampHpTolerance = 1e-06
TacBattleEnum.AttrDisplayTolerance = 1e-09
TacBattleEnum.HpHitTweenDuration = 0.5
TacBattleEnum.HpHitColor = {
	Player = "#FF0000",
	Enemy = "#FFFF00"
}
TacBattleEnum.ShieldHitColor = "#B5F2FF"
TacBattleEnum.ActorOutline = {
	Player = {
		color = "#FFFFFF",
		width = 0.9
	},
	Enemy = {
		color = "#FF6262",
		width = 0.9
	}
}
TacBattleEnum.ActorStarVfxMinLevel = 5
TacBattleEnum.ProjectileTargetHeightOffset = 0.5
TacBattleEnum.SpriteSortingLayer = {
	Scene = "Scene"
}
TacBattleEnum.SpriteSortingOrder = {
	Default = 0
}
TacBattleEnum.CameraDepthOffset = {
	Foreground = 20,
	Projectile = 10
}
TacBattleEnum.BlackboardKey = {
	AbilityTargetUid = "abilityTargetUid",
	NeedsMove = "needsMove",
	AbilitySpec = "abilitySpec",
	TargetUid = "targetUid",
	CombatAIEnabled = "combatAIEnabled"
}
TacBattleEnum.PhysicsLayer = {
	PlayerCharge = 17,
	Player = 16,
	Enemy = 29,
	EnemyCharge = 1
}
TacBattleEnum.GameplayTagEventType = {
	AnyCountChange = 3,
	Added = 1,
	Removed = 2
}
TacBattleEnum.ProjectileMoveType = {
	Parabolic = 2,
	Linear = 1
}
TacBattleEnum.ProjectileTargetType = {
	Actor = 2,
	Position = 1
}
TacBattleEnum.AreaActorType = {
	Intimidation = 2,
	Barrier = 1,
	MultiHit = 3
}

return TacBattleEnum
