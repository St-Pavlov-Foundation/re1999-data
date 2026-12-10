-- chunkname: @modules/logic/tac/battle/asset/TacCueAsset.lua

module("modules.logic.tac.battle.asset.TacCueAsset", package.seeall)

local HIT_EFFECT_MAX_COUNT = 2
local c = {
	[TacBattleAssetEnum.CueType.StatusDebuff] = {
		maxCount = 1,
		isApplyHangScale = true,
		resPath = "modules/tac/effects/prefabs/battle/debuff.prefab",
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		effectCueType = TacBattleAssetEnum.EffectCueType.WhileActive,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Infinite
	},
	[TacBattleAssetEnum.CueType.Inspired] = {
		maxCount = 1,
		isApplyHangScale = true,
		resPath = "modules/tac/effects/prefabs/battle/jjmj_skill2_1.prefab",
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		effectCueType = TacBattleAssetEnum.EffectCueType.WhileActive,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Infinite
	},
	[TacBattleAssetEnum.CueType.Resurrection] = {
		maxCount = 1,
		isApplyHangScale = true,
		resPath = "modules/tac/effects/prefabs/battle/resurrection.prefab",
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		effectCueType = TacBattleAssetEnum.EffectCueType.WhileActive,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Infinite
	},
	[TacBattleAssetEnum.CueType.ResurrectionChannel] = {
		duration = 1.5,
		maxCount = 1,
		isApplyHangScale = true,
		resPath = "modules/tac/effects/prefabs/battle/resurrection_1.prefab",
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Duration
	},
	[TacBattleAssetEnum.CueType.ChargingUp] = {
		maxCount = 1,
		resPath = "modules/tac/effects/prefabs/battle/charging_up.prefab",
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		effectCueType = TacBattleAssetEnum.EffectCueType.WhileActive,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Infinite,
		audioId = AudioEnum4_2.TacBattle.ChargeUp
	},
	[TacBattleAssetEnum.CueType.WpyyBorn] = {
		resPath = "modules/tac/effects/prefabs/battle/wpyy_birth.prefab",
		duration = 1,
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Duration
	},
	[TacBattleAssetEnum.CueType.ChessUpgrade] = {
		resPath = "modules/tac/effects/prefabs/battle/wpyy_leveup.prefab",
		duration = 1,
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Duration
	},
	[TacBattleAssetEnum.CueType.TechUpgrade] = {
		resPath = "modules/tac/effects/prefabs/battle/birth.prefab",
		duration = 1,
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Duration
	},
	[TacBattleAssetEnum.CueType.ChessMerge] = {
		resPath = "modules/tac/effects/prefabs/battle/merge.prefab",
		duration = 1,
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Duration
	},
	[TacBattleAssetEnum.CueType.HitEffect] = {
		duration = 1,
		isApplyHangScale = true,
		resPath = "modules/tac/effects/prefabs/battle/attack.prefab",
		maxCount = HIT_EFFECT_MAX_COUNT,
		attachType = TacBattleAssetEnum.CueAttachType.Center,
		effectCueType = TacBattleAssetEnum.EffectCueType.Executed,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Duration
	},
	[TacBattleAssetEnum.CueType.MwmjSkill1] = {
		maxCount = 1,
		duration = 0.35,
		resPath = "modules/tac/effects/prefabs/battle/mwmj_skill1.prefab",
		attachType = TacBattleAssetEnum.CueAttachType.Center,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Duration
	},
	[TacBattleAssetEnum.CueType.TjmjSkill1] = {
		duration = 2,
		resPath = "modules/tac/effects/prefabs/battle/tjmj_skill1.prefab",
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Duration,
		audioId = AudioEnum4_2.TacBattle.Teleport
	},
	[TacBattleAssetEnum.CueType.TjmjSkill2] = {
		maxCount = 1,
		resPath = "modules/tac/effects/prefabs/battle/tjmj_skill2.prefab",
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		effectCueType = TacBattleAssetEnum.EffectCueType.WhileActive,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Infinite
	},
	[TacBattleAssetEnum.CueType.GsqsSkill1] = {
		defaultForwardX = -1,
		maxCount = 1,
		isFollowFacing = true,
		resPath = "modules/tac/effects/prefabs/battle/gsqs_skill1_1.prefab",
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		flipMode = TacBattleAssetEnum.CueFlipMode.RotateY,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Infinite,
		audioId = AudioEnum4_2.TacBattle.RiderSprint
	},
	[TacBattleAssetEnum.CueType.GsqsHit] = {
		duration = 1,
		isApplyHangScale = true,
		resPath = "modules/tac/effects/prefabs/battle/gsqs_skill1_2.prefab",
		maxCount = HIT_EFFECT_MAX_COUNT,
		attachType = TacBattleAssetEnum.CueAttachType.Center,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Duration
	},
	[TacBattleAssetEnum.CueType.JhmjSkill1] = {
		maxCount = 1,
		resPath = "modules/tac/effects/prefabs/battle/jhmj_skill1.prefab",
		baseRadius = 8,
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Infinite,
		audioId = AudioEnum4_2.TacBattle.Swamp
	},
	[TacBattleAssetEnum.CueType.JhmjSkill2Hit] = {
		duration = 1,
		isApplyHangScale = true,
		resPath = "modules/tac/effects/prefabs/battle/jhmj_skill2_2.prefab",
		maxCount = HIT_EFFECT_MAX_COUNT,
		attachType = TacBattleAssetEnum.CueAttachType.Center,
		effectCueType = TacBattleAssetEnum.EffectCueType.Executed,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Duration
	},
	[TacBattleAssetEnum.CueType.JhmjNightmareHit] = {
		duration = 1,
		isApplyHangScale = true,
		resPath = "modules/tac/effects/prefabs/battle/jhmj_skill2_2.prefab",
		maxCount = HIT_EFFECT_MAX_COUNT,
		attachType = TacBattleAssetEnum.CueAttachType.Center,
		effectCueType = TacBattleAssetEnum.EffectCueType.OnActive,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Duration
	},
	[TacBattleAssetEnum.CueType.JjmjHeal] = {
		duration = 1,
		isApplyHangScale = true,
		resPath = "modules/tac/effects/prefabs/battle/jjmj_skill1_2.prefab",
		maxCount = HIT_EFFECT_MAX_COUNT,
		attachType = TacBattleAssetEnum.CueAttachType.Center,
		effectCueType = TacBattleAssetEnum.EffectCueType.Executed,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Duration,
		audioId = AudioEnum4_2.TacBattle.Heal
	},
	[TacBattleAssetEnum.CueType.JjmjSkill2] = {
		duration = 1.5,
		resPath = "modules/tac/effects/prefabs/battle/jjmj_skill2.prefab",
		baseRadius = 7,
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Duration,
		audioId = AudioEnum4_2.TacBattle.Inspired
	},
	[TacBattleAssetEnum.CueType.PwmjSkill1] = {
		duration = 1.5,
		resPath = "modules/tac/effects/prefabs/battle/pwmj_skill1.prefab",
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Duration,
		audioId = AudioEnum4_2.TacBattle.CoinAppear
	},
	[TacBattleAssetEnum.CueType.TpdsRun] = {
		defaultForwardX = -1,
		maxCount = 1,
		resPath = "modules/tac/effects/prefabs/battle/tpds_run.prefab",
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		flipMode = TacBattleAssetEnum.CueFlipMode.MirrorX,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Infinite
	},
	[TacBattleAssetEnum.CueType.TpdsSkill1] = {
		duration = 2,
		resPath = "modules/tac/effects/prefabs/battle/tpds_skill1.prefab",
		baseRadius = 7,
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Duration,
		audioId = AudioEnum4_2.TacBattle.Root
	},
	[TacBattleAssetEnum.CueType.TpdsRoot] = {
		maxCount = 1,
		isApplyHangScale = true,
		resPath = "modules/tac/effects/prefabs/battle/tpds_skill1_2.prefab",
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		effectCueType = TacBattleAssetEnum.EffectCueType.WhileActive,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Infinite
	},
	[TacBattleAssetEnum.CueType.Stun] = {
		maxCount = 1,
		isApplyHangScale = true,
		resPath = "modules/tac/effects/prefabs/battle/tpds_skill1_2.prefab",
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		effectCueType = TacBattleAssetEnum.EffectCueType.WhileActive,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Infinite
	},
	[TacBattleAssetEnum.CueType.TpdsSkill2] = {
		duration = 1.5,
		resPath = "modules/tac/effects/prefabs/battle/tpds_skill2.prefab",
		baseRadius = 7,
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Duration,
		audioId = AudioEnum4_2.TacBattle.Caltrop
	},
	[TacBattleAssetEnum.CueType.TxmjSkill1] = {
		duration = 2.5,
		resPath = "modules/tac/effects/prefabs/battle/txmj_skill1.prefab",
		baseRadius = 7,
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Duration,
		audioId = AudioEnum4_2.TacBattle.FireRain
	},
	[TacBattleAssetEnum.CueType.TxmjBurn] = {
		maxCount = 1,
		isApplyHangScale = true,
		resPath = "modules/tac/effects/prefabs/battle/txmj_skill1_2.prefab",
		attachType = TacBattleAssetEnum.CueAttachType.Center,
		effectCueType = TacBattleAssetEnum.EffectCueType.WhileActive,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Infinite
	},
	[TacBattleAssetEnum.CueType.TxmjSkill2] = {
		duration = 2.5,
		resPath = "modules/tac/effects/prefabs/battle/txmj_skill2.prefab",
		baseRadius = 7,
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Duration,
		audioId = AudioEnum4_2.TacBattle.IceRain
	},
	[TacBattleAssetEnum.CueType.TxmjCold] = {
		maxCount = 1,
		isApplyHangScale = true,
		resPath = "modules/tac/effects/prefabs/battle/txmj_skill2_2.prefab",
		attachType = TacBattleAssetEnum.CueAttachType.Center,
		effectCueType = TacBattleAssetEnum.EffectCueType.WhileActive,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Infinite
	},
	[TacBattleAssetEnum.CueType.WpyyAttack] = {
		isFollowFacing = true,
		defaultForwardX = 1,
		maxCount = 1,
		duration = 1.2,
		resPath = "modules/tac/effects/prefabs/battle/wpyy_attack.prefab",
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		flipMode = TacBattleAssetEnum.CueFlipMode.MirrorX,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Duration,
		audioId = AudioEnum4_2.TacBattle.SpitFire
	},
	[TacBattleAssetEnum.CueType.WpyySkill1] = {
		resPath = "modules/tac/effects/prefabs/battle/wpyy_skill1.prefab",
		baseRadius = 7,
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Infinite
	},
	[TacBattleAssetEnum.CueType.ZcahzSkill1] = {
		maxCount = 1,
		resPath = "modules/tac/effects/prefabs/battle/zcahz_skill1.prefab",
		baseRadius = 12,
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		cameraDepthOffset = TacBattleEnum.CameraDepthOffset.Foreground,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Infinite,
		audioId = AudioEnum4_2.TacBattle.BarrierOpen
	},
	[TacBattleAssetEnum.CueType.ZcahzSkill1Ground] = {
		maxCount = 1,
		resPath = "modules/tac/effects/prefabs/battle/zcahz_skill1_2.prefab",
		baseRadius = 12,
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Infinite
	},
	[TacBattleAssetEnum.CueType.ZcahzSkill2] = {
		defaultForwardX = 1,
		baseRadius = 7,
		isFollowActorScale = false,
		isFollowFacing = true,
		duration = 1.5,
		resPath = "modules/tac/effects/prefabs/battle/zcahz_skill2.prefab",
		attachType = TacBattleAssetEnum.CueAttachType.Root,
		flipMode = TacBattleAssetEnum.CueFlipMode.RotateY,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Duration,
		audioId = AudioEnum4_2.TacBattle.Spike
	},
	[TacBattleAssetEnum.CueType.TxmjFireHit] = {
		cameraDepthOffset = 0.05,
		duration = 0.12,
		isApplyHangScale = true,
		resPath = "modules/tac/effects/prefabs/battle/attack.prefab",
		maxCount = HIT_EFFECT_MAX_COUNT,
		attachType = TacBattleAssetEnum.CueAttachType.Center,
		effectCueType = TacBattleAssetEnum.EffectCueType.Executed,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Duration
	},
	[TacBattleAssetEnum.CueType.TxmjIceHit] = {
		cameraDepthOffset = 0.05,
		duration = 0.12,
		isApplyHangScale = true,
		resPath = "modules/tac/effects/prefabs/battle/attack.prefab",
		maxCount = HIT_EFFECT_MAX_COUNT,
		attachType = TacBattleAssetEnum.CueAttachType.Center,
		effectCueType = TacBattleAssetEnum.EffectCueType.Executed,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Duration
	},
	[TacBattleAssetEnum.CueType.WpyySlamHit] = {
		cameraDepthOffset = 0.05,
		duration = 0.18,
		isApplyHangScale = true,
		resPath = "modules/tac/effects/prefabs/battle/attack.prefab",
		maxCount = HIT_EFFECT_MAX_COUNT,
		attachType = TacBattleAssetEnum.CueAttachType.Center,
		effectCueType = TacBattleAssetEnum.EffectCueType.Executed,
		durationPolicy = TacBattleAssetEnum.CueDurationPolicy.Duration
	}
}

return c
