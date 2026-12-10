-- chunkname: @modules/logic/tac/tac/view/outer/TacActorCardItem.lua

module("modules.logic.tac.tac.view.outer.TacActorCardItem", package.seeall)

local TacActorCardItem = class("TacActorCardItem", LuaCompBase)

function TacActorCardItem:ctor(param)
	self.param = param
	self.parentScrollGO = param.parentScrollGO
	self.actorCo = self.param.config
	self.rare = param.rare or 1
	self.actorAttrCo = TacBattleConfig.instance:getUnitAttributeConfig(self.actorCo.id, 1)
	self.actorGroupItem = param.actorGroupItem
	self.viewAbLoader = param.viewAbLoader
	self._displayOnly = param.displayOnly == true
	self._level = param.level or 1
	self._attrValueList = param.attrValueList or {}
end

function TacActorCardItem:init(go)
	self:__onInit()

	self.go = go
	self._gonormal = gohelper.findChild(self.go, "#go_normal")
	self._simagerare = gohelper.findChildSingleImage(self.go, "#go_normal/#simage_rare")
	self._txtName = gohelper.findChildText(self.go, "#go_normal/soldiers/#txt_Name")
	self._txtLevel = gohelper.findChildTextMesh(self.go, "#go_normal/soldiers/#txt_Level")
	self._goattrContent = gohelper.findChild(self.go, "#go_normal/soldiers/#go_attrContent")
	self._imageattr = gohelper.findChildImage(self.go, "#go_normal/soldiers/#go_attrContent/#image_attr")
	self._txtattrNum = gohelper.findChildText(self.go, "#go_normal/soldiers/#go_attrContent/#image_attr/#txt_attrNum")
	self._gotagContent = gohelper.findChild(self.go, "#go_normal/soldiers/#go_tagContent")
	self._gotagItem = gohelper.findChild(self.go, "#go_normal/soldiers/#go_tagContent/#go_tagItem")
	self._scrolldesc = gohelper.findChildScrollRect(self.go, "#go_normal/#scroll_desc"):GetComponent(typeof(ZProj.LimitedScrollRect))
	self._txtdesc = gohelper.findChildText(self.go, "#go_normal/#scroll_desc/viewport/#txt_desc")
	self._scrollDetaildesc = gohelper.findChild(self.go, "#go_normal/#scroll_Detaildesc"):GetComponent(typeof(ZProj.LimitedScrollRect))
	self._goskillContent = gohelper.findChild(self.go, "#go_normal/#scroll_Detaildesc/viewport/#go_skillContent")
	self._godescitem = gohelper.findChild(self.go, "#go_normal/#scroll_Detaildesc/viewport/#go_skillContent/#go_descitem")
	self._golocked = gohelper.findChild(self.go, "#go_locked")
	self._simageLockRare = gohelper.findChildSingleImage(self.go, "#go_locked/#simage_lockRare")
	self._txtlockedTips = gohelper.findChildText(self.go, "#go_locked/#txt_lockedTips")
	self._goselect = gohelper.findChild(self.go, "#go_select")
	self._btnclick = gohelper.findChildButtonWithAudio(self.go, "#go_normal/#btn_click")
	self._btnlockedClick = gohelper.findChildButtonWithAudio(self.go, "#go_locked/#btn_lockedClick")
	self._scrolldescClick = SLFramework.UGUI.UIClickListener.Get(gohelper.findChild(self._scrolldesc.gameObject, "viewport"))
	self._scrollDetaildescClick = SLFramework.UGUI.UIClickListener.Get(gohelper.findChild(self._scrollDetaildesc.gameObject, "viewport"))
	self._goroleMesh = gohelper.findChild(self.go, "#go_normal/soldiers/Mesh")
	self._golockRoleMesh = gohelper.findChild(self.go, "#go_locked/Mesh")
	self._gonew = gohelper.findChild(self.go, "#go_new")

	gohelper.setActive(self._btnclick.gameObject, not self._displayOnly)
	gohelper.setActive(self._btnlockedClick.gameObject, not self._displayOnly)
	gohelper.setActive(self._gonew, false)

	if self.parentScrollGO then
		self._scrollDetaildesc.parentGameObject = self.parentScrollGO
		self._scrolldesc.parentGameObject = self.parentScrollGO
	end

	self._goRole = gohelper.clone(self.actorGroupItem, self._goroleMesh, "actorGroupItem")
	self._goLockRole = gohelper.clone(self.actorGroupItem, self._golockRoleMesh, "actorGroupItem")
	self.rolecomp = MonoHelper.addNoUpdateLuaComOnceToGo(self._goRole, TacOuterActorGroupItemComp)
	self.lockRolecomp = MonoHelper.addNoUpdateLuaComOnceToGo(self._goLockRole, TacOuterActorGroupItemComp)
	self.selectActorMaxNum = TacOuterConfig.instance:getConstValue(TacEnum.ConstId.SelectActorMaxNum, true)
	self.skillDescClickList = {}
end

function TacActorCardItem:addEventListeners()
	if self._displayOnly then
		return
	end

	self._btnclick:AddClickListener(self._btnclickOnClick, self)
	self._btnlockedClick:AddClickListener(self._btnclickOnClick, self)
	self._scrolldescClick:AddClickListener(self._btnclickOnClick, self)
	self._scrollDetaildescClick:AddClickListener(self._btnclickOnClick, self)
	TacController.instance:registerCallback(TacOuterEvent.OnSelectActorCardItem, self.refreshSelectState, self)
end

function TacActorCardItem:removeEventListeners()
	if self._displayOnly then
		return
	end

	self._btnclick:RemoveClickListener()
	self._btnlockedClick:RemoveClickListener()
	self._scrolldescClick:RemoveClickListener()
	self._scrollDetaildescClick:RemoveClickListener()
	TacController.instance:unregisterCallback(TacOuterEvent.OnSelectActorCardItem, self.refreshSelectState, self)
end

function TacActorCardItem:_btnclickOnClick()
	self:setNewShowState(false)

	if not self.isUnlock then
		GameFacade.showToast(ToastEnum.TacActorLock)

		return
	end

	local curActorIdList = TacOuterModel.instance:getCurActorIdList()
	local curActorMap = TacOuterModel.instance:getCurActorMap()

	if #curActorIdList >= self.selectActorMaxNum and not curActorMap[self.actorCo.id] then
		GameFacade.showToast(ToastEnum.TacActorNumMax)

		return
	end

	TacOuterModel.instance:setCurActor(self.actorCo.id)
	TacController.instance:dispatchEvent(TacOuterEvent.OnSelectActorCardItem)
end

function TacActorCardItem:_onClickUrlLink(urlId, clickPosition)
	self:_btnclickOnClick()
	TacController.instance:openTacSkillTipView({
		urlId = urlId,
		clickPosition = clickPosition,
		tipPosition = self.param.tipPosition,
		pivot = self.param.pivot
	})
end

function TacActorCardItem:refreshUI(showActorSkill)
	self.isUnlock = self._displayOnly or tabletool.indexOf(TacOuterModel.instance:getUnlockActorList(), self.actorCo.id)

	local star = math.min(math.max(self._level or 1, 1), 6)

	self:refreshLevelText(star)
	self._simagerare:LoadImage(ResUrl.getTacSingleBg(string.format("tac_difficult_card_%d", star)))
	self._simageLockRare:LoadImage(ResUrl.getTacSingleBg(string.format("tac_difficult_card_%d", star)))

	self._txtName.text = self.isUnlock and self.actorCo.name or luaLang("tac_actor_lockName")

	if not self.nameMat then
		self.nameMat = UnityEngine.Object.Instantiate(self._txtName.fontSharedMaterial)
		self._txtName.fontSharedMaterial = self.nameMat
	end

	local rareColor = GameUtil.parseColor(TacEnum.RareOutlineColor[star])

	self.nameMat:SetColor("_FaceColor", GameUtil.parseColor("#FFFFFF"))
	self.nameMat:SetColor("_OutlineColor", rareColor)
	self.nameMat:SetColor("_UnderlayColor", rareColor)
	gohelper.setActive(self._gonormal, self.isUnlock)
	gohelper.setActive(self._golocked, not self.isUnlock)

	local actorData = {
		level = self._level,
		id = self.actorCo.id,
		flipX = self.param.flipX,
		outlineColor = self.param.outlineColor
	}

	if self.isUnlock then
		self.talentInfoMo = TacOuterModel.instance:getTalentInfo(self.actorCo.id)

		gohelper.CreateObjList(self, self.onAttrItemShow, TacEnum.ActorAttrList, self._goattrContent, self._imageattr.gameObject)
		self.rolecomp:initItem(actorData, true, self.viewAbLoader)
		self.rolecomp:setLimitHeight(TacEnum.ActorHeight.CardItem)
		self.rolecomp:setSpriteColor(TacEnum.NormalActorColor)

		local tagDataList = GameUtil.splitString2(self.actorCo.tag)

		gohelper.CreateObjList(self, self.onTagItemShow, tagDataList, self._gotagContent, self._gotagItem)

		self._txtdesc.text = self.actorCo.desc
		self._scrolldesc.verticalNormalizedPosition = 1
		self._scrollDetaildesc.verticalNormalizedPosition = 1

		local skillList = string.splitToNumber(self.actorCo.abilitys, "#")

		self.skillCoList = {}

		for _, skillId in ipairs(skillList) do
			local skillConfig = TacBattleConfig.instance:getAbilityConfig(skillId)

			if not skillConfig then
				logError(self.actorCo.id .. "兵种技能id为空，请检查:" .. skillId)
			end

			if skillConfig and skillConfig.showOnActorCard and not string.nilorempty(skillConfig.skill_desc) then
				table.insert(self.skillCoList, skillConfig)
			end
		end

		gohelper.CreateObjList(self, self.onSkillItemShow, self.skillCoList, self._goskillContent, self._godescitem)
	else
		local unlockType, unlockValue = TacOuterModel.instance:getTargetUnlockState(self.actorCo.id)

		if unlockType == TacEnum.UnlockType.Level then
			self._txtlockedTips.text = GameUtil.getSubPlaceholderLuaLangOneParam(luaLang("tac_unlock_level"), unlockValue)
		elseif unlockType == TacEnum.UnlockType.Difficulty then
			local diffCo = TacOuterConfig.instance:getDifficultyConfig(unlockValue)

			self._txtlockedTips.text = GameUtil.getSubPlaceholderLuaLangOneParam(luaLang("tac_unlock_difficulty"), diffCo.name)
		else
			self._txtlockedTips.text = luaLang("tac_actor_lockName")
		end

		self.lockRolecomp:initItem(actorData, false, self.viewAbLoader)
		self.lockRolecomp:setSpriteColor(TacEnum.LockActorColor)
	end

	gohelper.setActive(self._scrolldesc.gameObject, not showActorSkill)
	gohelper.setActive(self._scrollDetaildesc.gameObject, showActorSkill)
	self:refreshSelectState()
end

function TacActorCardItem:refreshLevelText(star)
	self._txtLevel.text = string.format("Lv.%d", star)

	self._txtLevel:ForceMeshUpdate()

	local width = math.max(200, self._txtLevel.preferredWidth + 10)

	self._txtLevel.rectTransform.sizeDelta = Vector2(width, 60)

	if not self.levelMat then
		self.levelMat = UnityEngine.Object.Instantiate(self._txtLevel.fontSharedMaterial)
		self._txtLevel.fontSharedMaterial = self.levelMat
	end

	local rareColor = GameUtil.parseColor(TacEnum.RareOutlineColor[star])

	self.levelMat:SetColor("_FaceColor", GameUtil.parseColor("#FFFFFF"))
	self.levelMat:SetColor("_OutlineColor", rareColor)
	self.levelMat:SetColor("_UnderlayColor", rareColor)
end

function TacActorCardItem:onAttrItemShow(obj, data, index)
	local image = obj:GetComponent(gohelper.Type_Image)
	local txtAttrNum = gohelper.findChildText(obj, "#txt_attrNum")
	local attrConfig = TacBattleConfig.instance:getAttributeConfig(data)

	if data == TacEnum.ActorAttr.Hp then
		local attrValue = TacAttributeComponent.truncDisplayValue(self._attrValueList[1] or TacOuterModel.instance:getTalentAttrValue(self.actorCo.id, TacEnum.ActorAttr.Hp, self.actorAttrCo.max_hp))

		txtAttrNum.text = attrConfig.isFixed and string.format("%d%%", attrValue) or attrValue
	elseif data == TacEnum.ActorAttr.Attack then
		local attrValue = TacAttributeComponent.truncDisplayValue(self._attrValueList[2] or TacOuterModel.instance:getTalentAttrValue(self.actorCo.id, TacEnum.ActorAttr.Attack, self.actorAttrCo.attack))

		txtAttrNum.text = attrConfig.isFixed and string.format("%d%%", attrValue) or attrValue
	elseif data == TacEnum.ActorAttr.Defense then
		local attrValue = TacAttributeComponent.truncDisplayValue(self._attrValueList[3] or TacOuterModel.instance:getTalentAttrValue(self.actorCo.id, TacEnum.ActorAttr.Defense, self.actorAttrCo.defense))

		txtAttrNum.text = attrConfig.isFixed and string.format("%d%%", attrValue) or attrValue
	elseif data == TacEnum.ActorAttr.MoveSpeed then
		local attrValue = TacAttributeComponent.truncDisplayValue(self._attrValueList[4] or TacOuterModel.instance:getTalentAttrValue(self.actorCo.id, TacEnum.ActorAttr.MoveSpeed, self.actorAttrCo.move_speed))

		txtAttrNum.text = attrConfig.isFixed and string.format("%d%%", attrValue) or attrValue
	elseif data == TacEnum.ActorAttr.AttackSpeed then
		local attrValue = TacAttributeComponent.truncDisplayValue(self._attrValueList[5] or TacOuterModel.instance:getTalentAttrValue(self.actorCo.id, TacEnum.ActorAttr.AttackSpeed, self.actorAttrCo.attack_speed))

		txtAttrNum.text = attrConfig.isFixed and string.format("%d%%", attrValue) or attrValue
	elseif data == TacEnum.ActorAttr.SkillCD then
		local attrValue = TacAttributeComponent.truncDisplayValue(self._attrValueList[6] or TacOuterModel.instance:getTalentAttrValue(self.actorCo.id, TacEnum.ActorAttr.SkillCD, self.actorAttrCo.cd))

		txtAttrNum.text = attrConfig.isFixed and string.format("%d%%", attrValue) or attrValue
	end

	UISpriteSetMgr.instance:setTacIconSprite(image, "tac_talent_icon_" .. index)
end

function TacActorCardItem:onTagItemShow(obj, data, index)
	local tagName = data[1]
	local tagIcon = data[2]
	local imagetag = gohelper.findChildImage(obj, "#image_tag")
	local txttag = gohelper.findChildText(obj, "#image_tag/#txt_tag")

	UISpriteSetMgr.instance:setTacIconSprite(imagetag, "tac_difficult_tag_" .. tagIcon)

	local outLineColor = TacEnum.TagOutlineColor[tonumber(tagIcon)]

	if outLineColor then
		self:setTagOutlineColor(txttag, index, outLineColor)
	end

	txttag.text = tagName
end

function TacActorCardItem:setTagOutlineColor(txttag, index, colorStr)
	self._tagMatMap = self._tagMatMap or {}

	local mat = self._tagMatMap[index]

	if not mat then
		mat = UnityEngine.Object.Instantiate(txttag.fontSharedMaterial)
		self._tagMatMap[index] = mat
	end

	txttag.fontSharedMaterial = mat

	mat:SetColor("_UnderlayColor", GameUtil.parseColor(colorStr))
end

function TacActorCardItem:onSkillItemShow(obj, data, index)
	local skillConfig = data
	local txtSkillName = gohelper.findChildText(obj, "#txt_SkillName")
	local txtSkillDesc = gohelper.findChildText(obj, "#txt_SkillDesc")
	local imageicon = gohelper.findChildImage(obj, "#txt_SkillName/#image_icon")
	local goline = gohelper.findChild(obj, "#txt_SkillDesc/line")
	local text, hasLink = TacOuterConfig.instance:formatUrlDesc(skillConfig.skill_desc)
	local txtSkillDescClick = SLFramework.UGUI.UIClickListener.Get(txtSkillDesc.gameObject)

	txtSkillDescClick:AddClickListener(self._btnclickOnClick, self)

	self.skillDescClickList[index] = txtSkillDescClick
	txtSkillDesc.text = text

	if hasLink then
		local hyperLinkClick = gohelper.onceAddComponent(txtSkillDesc.gameObject, typeof(ZProj.TMPHyperLinkClick))

		hyperLinkClick:SetClickListener(self._onClickUrlLink, self)
	end

	local skillType = string.nilorempty(skillConfig.type) and "" or GameUtil.getSubPlaceholderLuaLangOneParam(luaLang("tac_actor_skilltype"), skillConfig.type)

	txtSkillName.text = GameUtil.getSubPlaceholderLuaLangTwoParam(luaLang("tac_actor_skillname"), skillConfig.name, skillType)

	UISpriteSetMgr.instance:setTacIconSprite(imageicon, skillConfig.skillIcon)
	gohelper.setActive(goline, index < #self.skillCoList)
end

function TacActorCardItem:refreshSelectState()
	if self._displayOnly then
		gohelper.setActive(self._goselect, false)

		return
	end

	local curActorMap = TacOuterModel.instance:getCurActorMap()

	self.isSelected = curActorMap[self.actorCo.id]

	gohelper.setActive(self._goselect, self.isSelected)
end

function TacActorCardItem:setNewShowState(isNew)
	gohelper.setActive(self._gonew, isNew)
end

function TacActorCardItem:onDestroy()
	self._simagerare:UnLoadImage()
	self._simageLockRare:UnLoadImage()

	if self._tagMatMap then
		for _, mat in pairs(self._tagMatMap) do
			UnityEngine.Object.Destroy(mat)
		end

		self._tagMatMap = nil
	end

	if self.nameMat then
		UnityEngine.Object.Destroy(self.nameMat)

		self.nameMat = nil
	end

	if self.levelMat then
		UnityEngine.Object.Destroy(self.levelMat)

		self.levelMat = nil
	end

	for index, clickListener in pairs(self.skillDescClickList) do
		clickListener:RemoveClickListener()
	end

	self.skillDescClickList = {}
end

return TacActorCardItem
