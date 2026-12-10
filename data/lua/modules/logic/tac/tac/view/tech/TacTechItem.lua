-- chunkname: @modules/logic/tac/tac/view/tech/TacTechItem.lua

module("modules.logic.tac.tac.view.tech.TacTechItem", package.seeall)

local TacTechItem = class("TacTechItem", SimpleListItem)

function TacTechItem:onInit(viewGO)
	self._btnClickItem = gohelper.getClickWithDefaultAudio(viewGO)
	self._btnRefresh = gohelper.findChildButtonWithAudio(viewGO, "#btn_Refresh")
	self._simageBg = gohelper.findChildSingleImage(viewGO, "#simage_Bg")
	self._imageRare = gohelper.findChildImage(viewGO, "#image_rare")
	self._rareEffects = self:getUserDataTb_()

	for quality = 1, 4 do
		self._rareEffects[quality] = gohelper.findChild(self._imageRare.gameObject, "rare" .. quality)
	end

	self._goIcon = gohelper.findChild(viewGO, "#image_icon")
	self._txtArmName = gohelper.findChildTextMesh(viewGO, "#txt_ArmName")
	self._actorGroupGO = gohelper.findChild(viewGO, "tac_actorgroupitem")
	self._goScrollBase = gohelper.findChild(viewGO, "#scroll_base")
	self._goScrollDesc = gohelper.findChild(viewGO, "#scroll_desc")
	self._txtDesc = gohelper.findChildTextMesh(self._goScrollDesc, "viewport/content/#txt_Desc")
	self._scrollDesc = self._goScrollDesc:GetComponent(typeof(ZProj.LimitedScrollRect))
	self._scrollBase = self._goScrollBase:GetComponent(typeof(ZProj.LimitedScrollRect))
	self._actorGroupComp = MonoHelper.addNoUpdateLuaComOnceToGo(self._actorGroupGO, TacOuterActorGroupItemComp)

	local listParam = GameFacade.createSimpleListParam(TacTechAttrItem, false)
	local itemGO = gohelper.findChild(self._goScrollBase, "viewport/content/#go_baseitem")

	self._attrList = GameFacade.createSimpleListComp(self._goScrollBase, listParam, itemGO, self.viewContainer)
	self._anim = viewGO:GetComponent(typeof(UnityEngine.Animator))
	self.fixTmpBreakLine = MonoHelper.addNoUpdateLuaComOnceToGo(self._txtDesc.gameObject, FixTmpBreakLine)
end

function TacTechItem:onAddListeners()
	self:addClickCb(self._btnRefresh, self._onClickRefresh, self)
end

function TacTechItem:onItemShow(data)
	local config = TacOuterConfig.instance.technologyEffectConfig.configDict[data.techId]

	self:setRefreshVisible(data.showRefresh)

	local actorId = tonumber(config.armType)
	local hasActor = actorId ~= nil and actorId ~= 0

	self:refreshArmName(actorId, hasActor)
	gohelper.setActive(self._imageRare.gameObject, hasActor)
	gohelper.setActive(self._actorGroupGO, hasActor)
	gohelper.setActive(self._goIcon, not hasActor)

	for quality, effectGO in ipairs(self._rareEffects) do
		gohelper.setActive(effectGO, hasActor and quality == config.quality)
	end

	if hasActor then
		UISpriteSetMgr.instance:setAutoChessSprite(self._imageRare, "v2a5_autochess_quality2_" .. config.quality)
		self._actorGroupComp:initItem({
			level = 1,
			id = actorId
		}, false, data.resLoader)
	end

	self._actorGroupComp:setLimitHeight(TacEnum.ActorHeight.TechView, true)
	self._simageBg:LoadImage(ResUrl.getTacSingleBg("tac_talent_card_" .. config.quality))

	local isAttribute = tonumber(config.type) == TacEnum.TechnologyType.Attribute

	gohelper.setActive(self._goScrollBase, isAttribute)
	gohelper.setActive(self._goScrollDesc, not isAttribute)

	if isAttribute then
		self._attrList:setData(TacPveConfig.instance:getTechAttributes(config.id))
	else
		self:_refreshDesc(config.desc)
	end

	if data.parentScrollGO then
		self._scrollDesc.parentGameObject = data.parentScrollGO
		self._scrollBase.parentGameObject = data.parentScrollGO
	end
end

function TacTechItem:_refreshDesc(desc)
	local text, hasLink = TacOuterConfig.instance:formatUrlDesc(desc)

	self._txtDesc.text = text
	self._txtDesc.raycastTarget = hasLink

	if hasLink then
		local hyperLinkClick = gohelper.onceAddComponent(self._txtDesc.gameObject, typeof(ZProj.TMPHyperLinkClick))

		hyperLinkClick:SetClickListener(self._onClickUrlLink, self)
	end

	self.fixTmpBreakLine:refreshTmpContent(self._txtDesc)
end

function TacTechItem:_onClickUrlLink(urlId, clickPosition)
	TacController.instance:openTacSkillTipView({
		urlId = urlId,
		clickPosition = clickPosition
	})
end

function TacTechItem:refreshArmName(actorId, hasActor)
	local name

	if hasActor then
		local unitConfig = TacBattleConfig.instance:getUnitConfig(actorId)

		name = unitConfig and unitConfig.name
	end

	if not name or name == "" then
		name = luaLang("p_tactechitem_txt_armname")
	end

	self._txtArmName.text = name

	self._txtArmName:ForceMeshUpdate()

	local width = math.max(200, self._txtArmName.preferredWidth + 10)

	self._txtArmName.rectTransform.sizeDelta = Vector2(width, 60)
end

function TacTechItem:setRefreshVisible(visible)
	gohelper.setActive(self._btnRefresh.gameObject, visible)
end

function TacTechItem:playRefreshAnimation()
	local animator = self:getRootAnimator()

	animator.enabled = true

	animator:Play("refresh", 0, 0)
	AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_xianjing_event_choose)
end

function TacTechItem:_onClickRefresh()
	self.cellParam.onClickCallback(self.cellParam.onClickObj, self)
end

function TacTechItem:getAnimator()
	return self._anim
end

function TacTechItem:onDestroy()
	self._simageBg:UnLoadImage()
end

return TacTechItem
