-- chunkname: @modules/logic/tac/battle/view/TacBattlePveComp.lua

module("modules.logic.tac.battle.view.TacBattlePveComp", package.seeall)

local TacBattlePveComp = class("TacBattlePveComp", LuaCompBase)

function TacBattlePveComp:ctor(param)
	self._viewContainer = param.viewContainer
end

function TacBattlePveComp:init(viewGO)
	self._animatorPlayer = SLFramework.AnimatorPlayer.Get(viewGO)

	local playerInfoGo = gohelper.findChild(viewGO, "top/#go_playerinfo")
	local enemyInfoGo = gohelper.findChild(viewGO, "top/#go_enemyinfo")

	self._playerInfoComp = GameFacade.createLuaCompByGo(playerInfoGo, TacBattleInfoComp, nil, self._viewContainer)
	self._enemyInfoComp = GameFacade.createLuaCompByGo(enemyInfoGo, TacBattleInfoComp, nil, self._viewContainer)
end

function TacBattlePveComp:onOpen()
	self._world = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacBattle)
	self._pveWorld = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)
	self._pvpWorld = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPvp)

	self._playerInfoComp:onOpen(TacBattleAssetEnum.CampId.Player)
	self._enemyInfoComp:onOpen(TacBattleAssetEnum.CampId.Enemy)

	local enemyHp

	if self._pveWorld then
		local enemyCamp = self._world:getCamp(TacBattleAssetEnum.CampId.Enemy)

		if enemyCamp.leader then
			local hpRange = string.splitToNumber(TacOuterConfig.instance:getConstValue(TacEnum.ConstId.PveEnemyPlayerHp), "#")

			enemyHp = math.random(hpRange[1], hpRange[2])
		else
			enemyHp = TacOuterConfig.instance:getConstValue(TacEnum.ConstId.PveEnemyMonsterHp, true)
		end
	end

	local playerHp = self._pveWorld and self._pveWorld.playerMgr.hp

	if self._pvpWorld then
		playerHp = self._pvpWorld.pvpHandler.hp
		enemyHp = TacOuterConfig.instance:getConstValue(TacEnum.ConstId.PvpEnemyHp, true)
	end

	self._playerInfoComp:setLifeHp(playerHp)
	self._enemyInfoComp:setLifeHp(enemyHp)
end

function TacBattlePveComp:onClose()
	self._animatorPlayer:Stop()
	self._playerInfoComp:onClose()
	self._enemyInfoComp:onClose()

	self._world = nil
	self._pveWorld = nil
	self._pvpWorld = nil
end

function TacBattlePveComp:playCloseAnimation(callback, callbackObj)
	self._animatorPlayer:Play("close", callback, callbackObj)
end

function TacBattlePveComp:refreshResultHp(winnerCampId)
	local playerWin = winnerCampId == TacBattleAssetEnum.CampId.Player

	if self._pvpWorld then
		local loseHp = TacOuterConfig.instance:getConstValue(TacEnum.ConstId.PvpLoseHp, true)
		local target = playerWin and self._enemyInfoComp or self._playerInfoComp

		target:setLifeHp(math.max(0, target.lifeHp - loseHp), true)

		return
	end

	if not self._pveWorld then
		return
	end

	self._playerInfoComp:setLifeHp(self._pveWorld.playerMgr.hp, not playerWin)

	if playerWin then
		self._enemyInfoComp:setLifeHp(0, true)
	end
end

return TacBattlePveComp
