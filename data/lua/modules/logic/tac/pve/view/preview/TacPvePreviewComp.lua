-- chunkname: @modules/logic/tac/pve/view/preview/TacPvePreviewComp.lua

module("modules.logic.tac.pve.view.preview.TacPvePreviewComp", package.seeall)

local TacPvePreviewComp = class("TacPvePreviewComp", LuaCompBase)

function TacPvePreviewComp:init(viewGO)
	self._imagePlayerHeadIcon = gohelper.findChildImage(viewGO, "#go_playerinfo/head/#image_headicon")
	self._leaderSkillTipComp = MonoHelper.addNoUpdateLuaComOnceToGo(gohelper.findChild(viewGO, "#go_playerinfo/head"), TacLeaderSkillTipComp)
	self._imageEnemyHeadIcon = gohelper.findChildImage(viewGO, "#go_enemyinfo/head/#image_headicon")
	self._txtHp = gohelper.findChildTextMesh(viewGO, "#go_playerinfo/#go_Hp/#txt_Hp")
end

function TacPvePreviewComp:onOpen()
	self._world = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)

	self:addEventCb(self._world, TacPveEvent.OnPlayerHpChange_TacPve, self._refreshHp, self)
	self:_refreshHp()

	local leaderConfig = TacOuterConfig.instance:getLeaderConfig(self._world.playerMgr.leaderId)

	gohelper.setActive(self._imagePlayerHeadIcon.gameObject, leaderConfig ~= nil)

	if leaderConfig then
		UISpriteSetMgr.instance:setTacIconSprite(self._imagePlayerHeadIcon, leaderConfig.headIcon)
	end

	self._leaderSkillTipComp:setLeaderConfig(leaderConfig)
end

function TacPvePreviewComp:onClose()
	self._leaderSkillTipComp:close()
	self:removeEventCb(self._world, TacPveEvent.OnPlayerHpChange_TacPve, self._refreshHp, self)

	self._world = nil
end

function TacPvePreviewComp:refreshEnemyHeadIcon()
	local camp = self._world.battleWorld:getCamp(TacBattleAssetEnum.CampId.Enemy)
	local leaderConfig = camp.leader and camp.leader.config
	local headIcon = leaderConfig and leaderConfig.headIcon or camp.displayUnitId and TacBattleConfig.instance:getUnitConfig(camp.displayUnitId).icon

	gohelper.setActive(self._imageEnemyHeadIcon.gameObject, headIcon ~= nil)

	if headIcon then
		UISpriteSetMgr.instance:setTacIconSprite(self._imageEnemyHeadIcon, headIcon)
	end
end

function TacPvePreviewComp:_refreshHp()
	self._txtHp.text = tostring(self._world.playerMgr.hp)
end

return TacPvePreviewComp
