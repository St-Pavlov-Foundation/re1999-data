-- chunkname: @modules/logic/tac/battle/view/TacBattlePvpInfoComp.lua

module("modules.logic.tac.battle.view.TacBattlePvpInfoComp", package.seeall)

local TacBattlePvpInfoComp = class("TacBattlePvpInfoComp", LuaCompBase)

function TacBattlePvpInfoComp:init(viewGO)
	self._btnCheck = gohelper.findChildButtonWithAudio(viewGO, "head/#btn_Check")
	self._goPlayer = gohelper.findChild(viewGO, "#go_player")
	self._goHp = gohelper.findChild(viewGO, "#go_Hp")
	self._txtName = gohelper.findChildTextMesh(viewGO, "#go_player/#txt_playername")
	self._txtWins = gohelper.findChildTextMesh(viewGO, "#go_player/go_winCount/#txt_winCount")
	self._simagePlayerIcon = gohelper.findChildSingleImage(viewGO, "#go_player/#simage_playericon")
	self._txtHp = gohelper.findChildTextMesh(viewGO, "#go_Hp/#txt_Hp")
	self._imageLeader = gohelper.findChildImage(viewGO, "head/#image_headicon")
	self._leaderSkillTipComp = MonoHelper.addNoUpdateLuaComOnceToGo(gohelper.findChild(viewGO, "head"), TacLeaderSkillTipComp)
	self._headIcon = IconMgr.instance:getCommonLiveHeadIcon(self._simagePlayerIcon)
end

function TacBattlePvpInfoComp:addEventListeners()
	self:addClickCb(self._btnCheck, self._onClickCheck, self)
end

function TacBattlePvpInfoComp:removeEventListeners()
	self:removeClickCb(self._btnCheck)
end

function TacBattlePvpInfoComp:_onClickCheck()
	TacController.instance:openFightLineUpInfo(self._campId == TacBattleAssetEnum.CampId.Enemy)
end

function TacBattlePvpInfoComp:onOpen(campId)
	self._campId = campId

	local world = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPvp)
	local camp = world.battleWorld:getCamp(campId)
	local leaderConfig = camp.leader and camp.leader.config

	gohelper.setActive(self._imageLeader.gameObject, leaderConfig ~= nil)

	if leaderConfig then
		UISpriteSetMgr.instance:setTacIconSprite(self._imageLeader, leaderConfig.headIcon)
	end

	self._leaderSkillTipComp:setLeaderConfig(leaderConfig)

	local duelMo = world.pvpHandler.duelMo

	gohelper.setActive(self._goPlayer, true)
	gohelper.setActive(self._goHp, true)

	local portrait

	if campId == TacBattleAssetEnum.CampId.Player then
		local playerInfo = PlayerModel.instance:getPlayinfo()
		local pvpInfo = TacOuterModel.instance:getCurPvpInfo()

		self._txtName.text = playerInfo.name
		self._txtWins.text = pvpInfo and pvpInfo.maxWins or 0
		portrait = playerInfo.portrait
		self._hp = world.pvpHandler.hp
	else
		local playerData = duelMo.playerData

		self._txtName.text = playerData.playerName
		self._txtWins.text = duelMo.enemyLineUpMo.tacPreviewMo.recordData.wins or 0
		portrait = playerData.portrait
		self._hp = TacOuterConfig.instance:getConstValue(TacEnum.ConstId.PvpEnemyHp, true)
	end

	self._txtHp.text = self._hp

	gohelper.setActive(self._simagePlayerIcon.gameObject, portrait > 0)

	if portrait > 0 then
		self._headIcon:setLiveHead(portrait)
	end
end

function TacBattlePvpInfoComp:onClose()
	self._leaderSkillTipComp:close()
end

return TacBattlePvpInfoComp
