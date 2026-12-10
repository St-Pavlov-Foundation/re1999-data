-- chunkname: @modules/logic/tac/battle/view/TacBattlePvpComp.lua

module("modules.logic.tac.battle.view.TacBattlePvpComp", package.seeall)

local TacBattlePvpComp = class("TacBattlePvpComp", LuaCompBase)

function TacBattlePvpComp:ctor(param)
	self._viewContainer = param.viewContainer
end

function TacBattlePvpComp:init(viewGO)
	self._viewGO = viewGO
	self._animatorPlayer = SLFramework.AnimatorPlayer.Get(viewGO)
	self._playerInfoComp = GameFacade.createLuaCompByGo(gohelper.findChild(viewGO, "Top/#go_playerinfo"), TacBattlePvpInfoComp, nil, self._viewContainer)
	self._enemyInfoComp = GameFacade.createLuaCompByGo(gohelper.findChild(viewGO, "Top/#go_enemyinfo"), TacBattlePvpInfoComp, nil, self._viewContainer)
end

function TacBattlePvpComp:onOpen()
	gohelper.setActive(self._viewGO, true)
	self._playerInfoComp:onOpen(TacBattleAssetEnum.CampId.Player)
	self._enemyInfoComp:onOpen(TacBattleAssetEnum.CampId.Enemy)
end

function TacBattlePvpComp:onClose()
	self._animatorPlayer:Stop()
	self._playerInfoComp:onClose()
	self._enemyInfoComp:onClose()
end

return TacBattlePvpComp
