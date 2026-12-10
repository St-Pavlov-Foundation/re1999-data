-- chunkname: @modules/logic/tac/battle/define/TacBattleEvent.lua

module("modules.logic.tac.battle.define.TacBattleEvent", package.seeall)

local TacBattleEvent = _M
local _get = GameUtil.getUniqueTb()

TacBattleEvent.OnBattlePrepare_TacBattle = _get()
TacBattleEvent.OnBattleStart_TacBattle = _get()
TacBattleEvent.OnFeverStart_TacBattle = _get()
TacBattleEvent.OnKphhInspire_TacBattle = _get()
TacBattleEvent.OnBattleEnd_TacBattle = _get()
TacBattleEvent.OnResultAttackHit_TacBattle = _get()
TacBattleEvent.OnBattleEndAnimFinish_TacBattle = _get()
TacBattleEvent.OnChessCreate_TacBattle = _get()
TacBattleEvent.OnActorHpChange_TacBattle = _get()
TacBattleEvent.OnDamageIncoming_TacBattle = _get()
TacBattleEvent.OnOutOfHealth_TacBattle = _get()
TacBattleEvent.OnDamageApplied_TacBattle = _get()
TacBattleEvent.OnDamageDealt_TacBattle = _get()
TacBattleEvent.OnDamageBlocked_TacBattle = _get()
TacBattleEvent.OnActorDefeated_TacBattle = _get()
TacBattleEvent.OnRecordDamage_TacBattle = _get()
TacBattleEvent.OnHealingApplied_TacBattle = _get()
TacBattleEvent.OnAbilityActivated_TacBattle = _get()
TacBattleEvent.OnActorScaleChange_TacBattle = _get()
TacBattleEvent.OnActorPositionChange_TacBattle = _get()
TacBattleEvent.OnCampHpChange_TacBattle = _get()
TacBattleEvent.OnNegativeActorDead_TacBattle = _get()
TacBattleEvent.OnActorDead_TacBattle = _get()
TacBattleEvent.OnAliveChessRemove_TacBattle = _get()
TacBattleEvent.OnActorDestroy_TacBattle = _get()
TacBattleEvent.OnMapCameraChange_TacBattle = _get()
TacBattleEvent.OnSpeedLevelChange_TacBattle = _get()
TacBattleEvent.OnChessMaxHpChange_TacBattle = _get()
TacBattleEvent.OnEngineerCoinProduced_TacBattle = _get()
TacBattleEvent._gameplayTagEvents = {}
TacBattleEvent._attributeChangeEvents = {}

function TacBattleEvent.getOnGameplayTagEvent(tag, eventType)
	local events = TacBattleEvent._gameplayTagEvents[eventType]

	if not events then
		events = {}
		TacBattleEvent._gameplayTagEvents[eventType] = events
	end

	local eventName = events[tag]

	if not eventName then
		eventName = "OnGameplayTag_" .. eventType .. "_" .. tag .. "_TacBattle"
		events[tag] = eventName
	end

	return eventName
end

function TacBattleEvent.getAttributeChangeEvent(attribute)
	local events = TacBattleEvent._attributeChangeEvents
	local eventName = events[attribute]

	if not eventName then
		eventName = "OnAttributeChange_" .. attribute .. "_TacBattle"
		events[attribute] = eventName
	end

	return eventName
end

return TacBattleEvent
