-- chunkname: @modules/logic/tac/battle/asset/assetenum/TacGasAssetEnum.lua

module("modules.logic.tac.battle.asset.assetenum.TacGasAssetEnum", package.seeall)

local TacGasAssetEnum = _M

TacGasAssetEnum.Attribute = {
	Shield = 20016,
	MoveSpeed = 20008,
	Hp = 20000,
	MaxHp = 20001,
	Defense = 20003,
	Size = 20011,
	CollisionVolume = 20010,
	Mass = 20009,
	GeneralDamageMultiplier = 20012,
	Attack = 20002,
	DamageReduction = 20019,
	AttackRange = 20007,
	CooldownReduction = 20018,
	BaseAttackInterval = 20004,
	ExtraDamageMultiplier = 20013,
	AttackSpeed = 20005,
	BlockValue = 20014,
	HealingReceivedMultiplier = 20017
}
TacGasAssetEnum.EffectId = {
	Fever = 41007,
	BattleEndInvincible = 41008,
	MaxHpShield = 40004
}
TacGasAssetEnum.Tag = {
	WarlockIntimidationTraining = "Tech.Warlock.IntimidationTraining",
	FormationBlockTraining = "Tech.Infantry.FormationBlock",
	EngineerCoinTraining = "Tech.Engineer.CoinTraining",
	CavalryChargeTraining = "Tech.Cavalry.ChargeTraining",
	WarlockNightmareRoot = "Tech.Warlock.NightmareRoot",
	HeroSlamFinale = "Tech.Hero.SlamFinale",
	Inspired = "State.Inspired",
	BasicAttack = "BasicAttack",
	MageIceAreaTraining = "Tech.Mage.IceAreaTraining",
	CavalryChargeArmorBreak = "Tech.Cavalry.ChargeArmorBreak",
	ArcherDistanceTraining = "Tech.Archer.DistanceTraining",
	UndeadMirrorAbility = "Ability.Passive.Leader.UndeadMirror",
	CounterDamage = "Damage.Counter",
	Negative = "State.Negative",
	CombatAIBlocked = "State.CombatAIBlocked",
	MovementBlocked = "State.MovementBlocked",
	EngineerCoinAbility = "Ability.Engineer.Coin",
	BlockHeal = "State.BlockHeal",
	EngineerNormalFormAbility = "Ability.Engineer.Form.Normal",
	DeathProtection = "State.DeathProtection",
	HeroBasicKnockback = "Tech.Hero.BasicKnockback",
	MageFireballTraining = "Tech.Mage.FireballTraining",
	EngineerNormalForm = "State.Engineer.Form.Normal",
	ArcherPiercingTraining = "Tech.Archer.PiercingTraining",
	BasicAttackSilenceReady = "State.BasicAttackSilenceReady",
	EngineerCoinProtection = "Tech.Engineer.CoinProtection",
	PriestMedicalAidTraining = "Tech.Priest.MedicalAidTraining",
	Debuff = "State.Negative.Debuff",
	Knockback = "State.Negative.Control.Knockback",
	EngineerCoinGrowthAbility = "Ability.Passive.Engineer.CoinGrowth",
	ArcherSplitArrowAbility = "Ability.Passive.Archer.SplitArrow",
	Root = "State.Negative.Control.Root",
	AssassinPursuitLandingDamage = "Damage.Assassin.PursuitLanding",
	AssassinLandingDamage = "Tech.Assassin.LandingDamage",
	EngineerCombatFormAbility = "Ability.Engineer.Form.Combat",
	DeathProtectionReady = "State.DeathProtectionReady",
	CavalryMoveSpeedDamageAbility = "Ability.Passive.Cavalry.MoveSpeedDamage",
	Stun = "State.Negative.Control.Stun",
	PriestInspiredSharing = "Tech.Priest.InspiredSharing",
	DefenseReduction = "State.Negative.Debuff.DefenseReduction",
	EngineerShieldTraining = "Tech.Engineer.ShieldTraining",
	Burn = "State.Negative.Debuff.Burn",
	Control = "State.Negative.Control",
	Cold = "State.Negative.Debuff.Cold",
	WarlockNegativeDamageAbility = "Ability.Passive.Warlock.NegativeDamage",
	LifeSteal = "State.LifeSteal",
	Nightmare = "State.Negative.Debuff.Nightmare",
	Dead = "Dead",
	Invincible = "State.Invincible",
	ArcherSplitTraining = "Tech.Archer.SplitTraining",
	AttackReduction = "State.Negative.Debuff.AttackReduction",
	HeroSlamHeal = "Tech.Hero.SlamHeal",
	Silence = "State.Negative.Control.Silence",
	HealingReduction = "State.Negative.Debuff.HealingReduction",
	Undead = "State.Undead",
	Intimidation = "State.Negative.Debuff.Intimidation",
	InterruptibleByStun = "Ability.InterruptibleByStun",
	CavalryChargeGrowth = "Tech.Cavalry.ChargeGrowth",
	PriestTwinHeal = "Tech.Priest.TwinHeal",
	AssassinTeleportTraining = "Tech.Assassin.TeleportTraining"
}
TacGasAssetEnum.TargetRelation = {
	Enemy = 1,
	Ally = 2
}
TacGasAssetEnum.TargetOrder = {
	HighestAttack = 3,
	Nearest = 1,
	LowestHpRatio = 2
}
TacGasAssetEnum.SetByCallerTag = {
	NightmareSourceValue = "Data.NightmareSourceValue",
	Heal = "Data.Heal",
	DeathProtectionDuration = "Data.DeathProtectionDuration",
	HealMultiplier = "Data.HealMultiplier",
	DamagePower = "Data.DamagePower",
	DamageTargetMaxHpRate = "Data.DamageTargetMaxHpRate",
	MoveSpeedBonus = "Data.MoveSpeedBonus",
	HealLowHpThreshold = "Data.HealLowHpThreshold",
	HealLowHpBonus = "Data.HealLowHpBonus",
	DamageSourceValue = "Data.DamageSourceValue",
	DamageFlatBonus = "Data.DamageFlatBonus",
	ReductionRate = "Data.ReductionRate",
	HealPower = "Data.HealPower",
	DamageBonusPerNegativeState = "Data.DamageBonusPerNegativeState",
	IntimidationMaxHpRate = "Data.IntimidationMaxHpRate",
	AttributeBonus = "Data.AttributeBonus",
	AttackBonus = "Data.AttackBonus",
	AttackReductionRate = "Data.AttackReductionRate",
	Damage = "Data.Damage",
	HealingReductionRate = "Data.HealingReductionRate",
	LifeStealRate = "Data.LifeStealRate",
	HealSourceValue = "Data.HealSourceValue",
	DamageMultiplier = "Data.DamageMultiplier",
	BlockValue = "Data.BlockValue",
	ShieldValue = "Data.ShieldValue",
	NightmarePower = "Data.NightmarePower",
	DamageBonus = "Data.DamageBonus",
	MaxHpBonus = "Data.MaxHpBonus",
	DefenseBonus = "Data.DefenseBonus"
}
TacGasAssetEnum.AttributeModifierType = {
	BaseFixed = 4,
	Fixed = 2,
	Percent = 1,
	BasePercent = 3
}
TacGasAssetEnum.ModifierMagnitudeType = {
	SetByCaller = 2,
	Calculation = 3,
	Constant = 1
}
TacGasAssetEnum.GameplayEffectOperationType = {
	Heal = 2,
	Nightmare = 4,
	Damage = 1,
	ModifyAttribute = 3
}
TacGasAssetEnum.GameplayEffectDurationPolicy = {
	Duration = 2,
	Infinite = 3,
	Instant = 1
}
TacGasAssetEnum.GameplayEffectStackingType = {
	AggregateBySource = 2,
	AggregateByTarget = 3,
	None = 1
}

return TacGasAssetEnum
