-- chunkname: @modules/logic/tac/battle/asset/TacProjectileAsset.lua

module("modules.logic.tac.battle.asset.TacProjectileAsset", package.seeall)

local c = {
	[TacBattleAssetEnum.ProjectileType.JjmjAttack] = {
		speed = 30,
		actorStartPointY = 0,
		actorStartPointX = 0,
		resPath = "modules/tac/effects/prefabs/battle/jjmj_attack.prefab",
		collision = TacCircleShape.New(0.6),
		moveType = TacBattleEnum.ProjectileMoveType.Linear,
		launchAudioId = AudioEnum4_2.TacBattle.Projectile
	},
	[TacBattleAssetEnum.ProjectileType.JjmjHeal] = {
		gravity = 0,
		extraHeight = 2,
		xSpeed = 26,
		resPath = "modules/tac/effects/prefabs/battle/jjmj_skill1_1.prefab",
		moveType = TacBattleEnum.ProjectileMoveType.Parabolic
	},
	[TacBattleAssetEnum.ProjectileType.FbmjAttack] = {
		speed = 40,
		isFlipYWhenLeft = true,
		resPath = "modules/tac/effects/prefabs/battle/fbmj_skill2.prefab",
		collision = TacCircleShape.New(0.6),
		moveType = TacBattleEnum.ProjectileMoveType.Linear,
		launchAudioId = AudioEnum4_2.TacBattle.BoneRotate
	},
	[TacBattleAssetEnum.ProjectileType.FbmjPiercing] = {
		speed = 45,
		actorStartPointY = 0,
		actorStartPointX = 0,
		resPath = "modules/tac/effects/prefabs/battle/fbmj_skill1.prefab",
		collision = TacRectangleShape.New(4, 1),
		moveType = TacBattleEnum.ProjectileMoveType.Linear,
		launchAudioId = AudioEnum4_2.TacBattle.BoneStraight
	},
	[TacBattleAssetEnum.ProjectileType.TxmjAttack] = {
		speed = 20,
		resPath = "modules/tac/effects/prefabs/battle/txmj_attack.prefab",
		collision = TacCircleShape.New(0.6),
		moveType = TacBattleEnum.ProjectileMoveType.Linear,
		launchAudioId = AudioEnum4_2.TacBattle.Projectile
	},
	[TacBattleAssetEnum.ProjectileType.JhmjAttack] = {
		speed = 20,
		resPath = "modules/tac/effects/prefabs/battle/jhmj_attack.prefab",
		collision = TacCircleShape.New(0.6),
		moveType = TacBattleEnum.ProjectileMoveType.Linear,
		launchAudioId = AudioEnum4_2.TacBattle.Projectile
	},
	[TacBattleAssetEnum.ProjectileType.JhmjPiercing] = {
		speed = 30,
		resPath = "modules/tac/effects/prefabs/battle/jhmj_skill2_1.prefab",
		collision = TacCircleShape.New(0.6),
		moveType = TacBattleEnum.ProjectileMoveType.Linear,
		launchAudioId = AudioEnum4_2.TacBattle.MushroomLaunch
	},
	[TacBattleAssetEnum.ProjectileType.TpdsAttack] = {
		speed = 35,
		actorStartPointY = 0,
		actorStartPointX = 0,
		resPath = "modules/tac/effects/prefabs/battle/tpds_attack.prefab",
		collision = TacCircleShape.New(0.6),
		moveType = TacBattleEnum.ProjectileMoveType.Linear,
		launchAudioId = AudioEnum4_2.TacBattle.Projectile
	}
}

return c
