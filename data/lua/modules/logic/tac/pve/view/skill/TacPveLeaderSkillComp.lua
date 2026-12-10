-- chunkname: @modules/logic/tac/pve/view/skill/TacPveLeaderSkillComp.lua

module("modules.logic.tac.pve.view.skill.TacPveLeaderSkillComp", package.seeall)

local TacPveLeaderSkillComp = class("TacPveLeaderSkillComp", LuaCompBase)

function TacPveLeaderSkillComp:ctor(param)
	self._viewContainer = param.viewContainer
	self._goMask = param.mask
end

function TacPveLeaderSkillComp:init(viewGO)
	self._skillRoot = viewGO.transform
	self._tipRoot = gohelper.findChild(self._viewContainer.viewGO, "#go_LeaderTips").transform
	self._goSkill = gohelper.findChild(viewGO, "skill")
	self._goSkill40005 = gohelper.findChild(viewGO, "skill_40005")
	self._btnSkill = gohelper.findChildButtonWithAudio(viewGO, "#btn_skill")
	self._btnMask = gohelper.findButtonWithAudio(self._goMask)
	self._clickLeader = gohelper.getClickWithDefaultAudio(gohelper.findChild(self._viewContainer.viewGO, "main/Role/#go_RoleContainer/Leader/Mesh/role"))

	self:_initSkillTip()
	self:_initSelectTip()
	gohelper.setActive(self._goMask, false)
end

function TacPveLeaderSkillComp:onOpen()
	self._world = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)

	self:addClickCb(self._btnSkill, self._onClickSkill, self)
	self:addClickCb(self._btnMask, self.closeTips, self)
	self:addClickCb(self._clickLeader, self.showSkillTip, self)

	local leaderId = self._world.playerMgr.leaderId
	local leaderConfig = TacOuterConfig.instance:getLeaderConfig(leaderId)
	local skillConfig = TacBattleConfig.instance:getAbilityConfig(tonumber(leaderConfig.abilityId))

	self._txtSkillName.text = skillConfig.name
	self._txtSkillTip.text = TacController.instance:changeDescColor(skillConfig.skill_desc, TacEnum.LightColorList, TacEnum.DarkColorList)
	self._scrollSkillTip.verticalNormalizedPosition = 1

	self._fixSkillTipBreakLine:refreshTmpContent(self._txtSkillTip)

	self._isTacticalSkill = leaderId == 20005

	gohelper.setActive(self._goSkill, not self._isTacticalSkill)
	gohelper.setActive(self._goSkill40005, self._isTacticalSkill)

	if self._isTacticalSkill then
		self:_refreshSoldierList()
		self:_refreshSoldier()
	else
		UISpriteSetMgr.instance:setTacIconSprite(self._imageSkill, skillConfig.skillIcon)
	end
end

function TacPveLeaderSkillComp:onDisable()
	self:_hideTips()
end

function TacPveLeaderSkillComp:onClose()
	self:_hideTips()
	self:removeClickCb(self._btnSkill)
	self:removeClickCb(self._btnMask)
	self:removeClickCb(self._clickLeader)

	self._world = nil
end

function TacPveLeaderSkillComp:updateTipPosition()
	local x, y = recthelper.rectToRelativeAnchorPos2(self._skillRoot.position, self._tipRoot.parent)

	recthelper.setAnchor(self._tipRoot, x, y)
end

function TacPveLeaderSkillComp:_initSkillTip()
	self._imageSkill = gohelper.findChildImage(self._goSkill, "#image_skill")
	self._goSkillTip = gohelper.findChild(self._tipRoot.gameObject, "#go_SkillTip")
	self._skillTipAnimatorPlayer = SLFramework.AnimatorPlayer.Get(self._goSkillTip)
	self._scrollSkillTip = gohelper.findChildScrollRect(self._goSkillTip, "#scroll_skillTip")
	self._txtSkillName = gohelper.findChildTextMesh(self._goSkillTip, "#scroll_skillTip/Viewport/SkillTip/#txt_SkillName")
	self._txtSkillTip = gohelper.findChildTextMesh(self._goSkillTip, "#scroll_skillTip/Viewport/SkillTip/#txt_SkillTip")
	self._fixSkillTipBreakLine = MonoHelper.addNoUpdateLuaComOnceToGo(self._txtSkillTip.gameObject, FixTmpBreakLine)

	gohelper.setActive(self._goSkillTip, false)
end

function TacPveLeaderSkillComp:_initSelectTip()
	self._goEmpty = gohelper.findChild(self._goSkill40005, "soldier/empty")
	self._goHas = gohelper.findChild(self._goSkill40005, "soldier/has")
	self._soldierComp = MonoHelper.addNoUpdateLuaComOnceToGo(gohelper.findChild(self._goHas, "tac_actorgroupitem"), TacOuterActorGroupItemComp)
	self._goSelectTip = gohelper.findChild(self._tipRoot.gameObject, "#go_SelectTip")
	self._selectTipAnimatorPlayer = SLFramework.AnimatorPlayer.Get(self._goSelectTip)

	local scroll = gohelper.findChild(self._goSelectTip, "#scroll_card")
	local item = gohelper.findChild(scroll, "viewport/content/#go_soldieritem")
	local listParam = GameFacade.createSimpleListParam(TacPveSkill40005Item, true)

	self._soldierList = GameFacade.createSimpleListComp(scroll, listParam, item, self._viewContainer)

	self._soldierList:setOnClickItem(self._onClickSoldier, self)
	gohelper.setActive(self._goSelectTip, false)
end

function TacPveLeaderSkillComp:_onClickSkill()
	if self._goMask.activeSelf then
		self:closeTips()

		return
	end

	self:_hideTips()
	gohelper.setActive(self._tipRoot.gameObject, true)
	gohelper.setActive(self._goMask, true)
	gohelper.setActive(self._goSkillTip, not self._isTacticalSkill)
	gohelper.setActive(self._goSelectTip, self._isTacticalSkill)

	local animatorPlayer = self._isTacticalSkill and self._selectTipAnimatorPlayer or self._skillTipAnimatorPlayer

	animatorPlayer:Play("open", nil, nil)
end

function TacPveLeaderSkillComp:showSkillTip()
	self:_hideTips()
	gohelper.setActive(self._tipRoot.gameObject, true)
	gohelper.setActive(self._goMask, true)
	gohelper.setActive(self._goSkillTip, true)
	self._skillTipAnimatorPlayer:Play("open", nil, nil)
end

function TacPveLeaderSkillComp:closeTips()
	if not self._goMask.activeSelf then
		return
	end

	gohelper.setActive(self._goMask, false)

	local animatorPlayer = self._goSkillTip.activeSelf and self._skillTipAnimatorPlayer or self._selectTipAnimatorPlayer

	animatorPlayer:Play("close", self._hideTips, self)
end

function TacPveLeaderSkillComp:_hideTips()
	self._skillTipAnimatorPlayer:Stop()
	self._selectTipAnimatorPlayer:Stop()
	gohelper.setActive(self._goSkillTip, false)
	gohelper.setActive(self._goSelectTip, false)
	gohelper.setActive(self._tipRoot.gameObject, false)
	gohelper.setActive(self._goMask, false)
end

function TacPveLeaderSkillComp:_onClickSoldier(item)
	self._world.leaderSkill20005:selectChess(item.data)
	self:_refreshSoldier()
	self:closeTips()
end

function TacPveLeaderSkillComp:_refreshSoldierList()
	local chessIds = {
		0
	}
	local selectIndex = 1
	local selectedChessId = self._world.leaderSkill20005.chessId

	for _, chessId in ipairs(self._world.formation.chessIds) do
		table.insert(chessIds, chessId)

		if chessId == selectedChessId then
			selectIndex = #chessIds
		end
	end

	self._soldierList:setData(chessIds)
	self._soldierList:setSelect(selectIndex)
end

function TacPveLeaderSkillComp:_refreshSoldier()
	local chessId = self._world.leaderSkill20005.chessId
	local hasChess = chessId ~= 0

	gohelper.setActive(self._goEmpty, not hasChess)
	gohelper.setActive(self._goHas, hasChess)

	if not hasChess then
		return
	end

	self._soldierComp:initItem({
		level = 1,
		id = chessId
	}, false, self._world.resMgr.resLoader)
	self._soldierComp:setLimitHeight(TacEnum.ActorHeight.LeaderSkill)
end

return TacPveLeaderSkillComp
