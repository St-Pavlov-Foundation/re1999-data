-- chunkname: @modules/logic/tac/pvp/TacPvpHandler.lua

module("modules.logic.tac.pvp.TacPvpHandler", package.seeall)

local TacPvpHandler = class("TacPvpHandler", QObject)

function TacPvpHandler:onInitData(param)
	self.slotId = param.slotId
	self.isContinue = param.isContinue or false
	self.hp = TacOuterConfig.instance:getConstValue(TacEnum.ConstId.PvpInitialHp, true)
	self.duelMo = nil
	self.lineups = {}
	self._pvpRuleAttackPower = nil
	self._pvpRuleDefensePower = nil
	self._pvpRuleBridgeData = nil
	self._pvpRuleSourceConfig = nil

	local pvpState = TacOuterModel.instance:getPvpState()

	if self.isContinue and (pvpState == TacEnum.PvpState.HeroGroup or pvpState == TacEnum.PvpState.Fight) then
		self:updateDuel()
	else
		local slotMo = TacOuterModel.instance:getRecordSlotMo(self.slotId)
		local playerLineup = slotMo.lineUpMo:makeBattleLineup(TacBattleAssetEnum.CampId.Player)

		self:_appendPvpRuleBonus(playerLineup)

		self.lineups[TacBattleAssetEnum.CampId.Player] = playerLineup
	end

	self._exitCallback = param.exitCallback
	self._exitCallbackObj = param.exitCallbackObj
end

function TacPvpHandler:onEnable()
	self:addEventCb(GameSceneMgr.instance, SceneEventName.ExitScene, self._onExitScene, self)
end

function TacPvpHandler:onRelease()
	self.duelMo = nil
	self.lineups = nil
	self._pvpRuleAttackPower = nil
	self._pvpRuleDefensePower = nil
	self._pvpRuleBridgeData = nil
	self._pvpRuleSourceConfig = nil
	self._exitCallback = nil
	self._exitCallbackObj = nil
end

function TacPvpHandler:updateDuel()
	self.duelMo = TacOuterModel.instance:getPvpDuelMo()

	if not self.duelMo then
		logError("[TAC PVP] 缺少对决数据 pvpDuelMo")

		return false
	end

	self.slotId = self.duelMo.slotId

	if self.duelMo.hp ~= nil then
		self.hp = self.duelMo.hp
	end

	local playerLineup = self.duelMo.curLineUpMo:makeBattleLineup(TacBattleAssetEnum.CampId.Player)

	self:_appendPvpRuleBonus(playerLineup)

	self.lineups[TacBattleAssetEnum.CampId.Player] = playerLineup
	self.lineups[TacBattleAssetEnum.CampId.Enemy] = self.duelMo.enemyLineUpMo:makeBattleLineup(TacBattleAssetEnum.CampId.Enemy)

	return true
end

function TacPvpHandler:_appendPvpRuleBonus(lineup)
	local pvpInfo = TacOuterModel.instance:getCurPvpInfo()
	local winNum = pvpInfo and pvpInfo.maxWins or 0
	local winStreak = pvpInfo and pvpInfo.winsStreak or 0
	local attackPower, defensePower = TacOuterConfig.instance:getPvpRulePower(winNum, winStreak)

	if attackPower == 0 and defensePower == 0 then
		return
	end

	if not self._pvpRuleSourceConfig then
		self._pvpRuleSourceConfig = {
			name = ""
		}
	end

	self._pvpRuleSourceConfig.name = string.format("胜场%d+连胜%d", winNum, winStreak)

	if not self._pvpRuleBridgeData or self._pvpRuleAttackPower ~= attackPower or self._pvpRuleDefensePower ~= defensePower then
		local modifiers = {}

		if attackPower ~= 0 then
			table.insert(modifiers, TacGameplayModifierInfo.New({
				attribute = TacGasAssetEnum.Attribute.ExtraDamageMultiplier,
				modifierType = TacGasAssetEnum.AttributeModifierType.Fixed,
				value = attackPower
			}))
		end

		if defensePower ~= 0 then
			table.insert(modifiers, TacGameplayModifierInfo.New({
				attribute = TacGasAssetEnum.Attribute.DamageReduction,
				modifierType = TacGasAssetEnum.AttributeModifierType.Fixed,
				value = defensePower
			}))
		end

		local effect = TacAttributeEffectAsset.New(modifiers)
		local bridgeData = TacBattleBridgeData.New()

		bridgeData:initEffect(TacBattleAssetEnum.CampId.Player, TacBattleAssetEnum.BridgeTarget.ChessType, nil, effect, TacBattleEnum.BridgeApplyType.Effect)
		bridgeData:setSource(TacEnum.AttributeSourceType.PvpRule, self._pvpRuleSourceConfig)

		self._pvpRuleAttackPower = attackPower
		self._pvpRuleDefensePower = defensePower
		self._pvpRuleBridgeData = bridgeData
	end

	table.insert(lineup.bridgeDataList, self._pvpRuleBridgeData)
end

function TacPvpHandler:enterPvp()
	self:enable()

	GameSceneMgr.instance:getScene(SceneType.TacPvp).pvpHandler = self

	GameSceneMgr.instance:dispatchEvent(SceneEventName.SetLoadingTypeOnce, GameLoadingState.TacPvpLoadingView)
	GameSceneMgr.instance:startScene(SceneType.TacPvp, 1, 1)
end

function TacPvpHandler:_onExitScene(sceneType)
	if sceneType ~= SceneType.TacPvp then
		return
	end

	self:removeEventCb(GameSceneMgr.instance, SceneEventName.ExitScene, self._onExitScene, self)

	local callback, callbackObj = self._exitCallback, self._exitCallbackObj

	self:release()

	if callback then
		callback(callbackObj)
	end
end

return TacPvpHandler
