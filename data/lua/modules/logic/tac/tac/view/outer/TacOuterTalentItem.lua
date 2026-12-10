-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterTalentItem.lua

module("modules.logic.tac.tac.view.outer.TacOuterTalentItem", package.seeall)

local TacOuterTalentItem = class("TacOuterTalentItem", LuaCompBase)
local ATTR_STAR_LEVEL = 5

function TacOuterTalentItem:ctor(param)
	self.param = param
	self.actorId = self.param.actorId
	self.actorCo = TacBattleConfig.instance:getUnitConfig(self.actorId)
	self.actorAttrCo = nil
	self.rare = param.rare or 1
	self.actorGroupItem = param.actorGroupItem
	self.viewAbLoader = param.viewAbLoader
	self.displayOnly = param.displayOnly == true
	self.level = param.level or 1
	self.activityId = TacOuterModel.instance:getActivityId()
	self.isEdit = param.isEdit
	self._displayOnly = param.displayOnly
	self.isEnemy = param.isFlip
	self.playMode = param.playMode or TacEnum.PlayMode.None
	self.scrollList = param.scrollList
	self.userLineUpMo = param.userLineUpMo or nil
end

function TacOuterTalentItem:init(go)
	self:__onInit()

	self.go = go
	self._simagerare = gohelper.findChildSingleImage(self.go, "root/#simage_rare")
	self._txtName = gohelper.findChildText(self.go, "root/soldiers/#txt_Name")
	self._txtLevel = gohelper.findChildTextMesh(self.go, "root/soldiers/#txt_Level")
	self._goattrContent = gohelper.findChild(self.go, "root/soldiers/#go_attrContent")
	self._imageattr = gohelper.findChildImage(self.go, "root/soldiers/#go_attrContent/#image_attr")
	self._txtattrNum = gohelper.findChildText(self.go, "root/soldiers/#go_attrContent/#image_attr/#txt_attrNum")
	self._gotagContent = gohelper.findChild(self.go, "root/soldiers/#go_tagContent")
	self._gotagItem = gohelper.findChild(self.go, "root/soldiers/#go_tagContent/#go_tagItem")
	self._scrolltalent = gohelper.findChildScrollRect(self.go, "root/#scroll_talent")
	self._limitScroll = self._scrolltalent.gameObject:GetComponent(gohelper.Type_LimitedScrollRect)
	self._gotalentContent = gohelper.findChild(self.go, "root/#scroll_talent/viewport/#go_talentContent")
	self._gotalentItem = gohelper.findChild(self.go, "root/#scroll_talent/viewport/#go_talentContent/#go_talentItem")
	self._goempty = gohelper.findChild(self.go, "root/#go_empty")
	self._goroleMesh = gohelper.findChild(self.go, "root/soldiers/Mesh")

	gohelper.setActive(self._gotalentItem, false)

	self.talentItemList = {}
	self._attrNumMatMap = {}
	self._tagMatMap = {}

	if self.scrollList then
		self._limitScroll.parentGameObject = self.scrollList.gameObject
	end
end

function TacOuterTalentItem:addEventListeners()
	self:addEventCb(TacController.instance, TacOuterEvent.RefreshTalentInfo, self.attrRefresh, self)
end

function TacOuterTalentItem:removeEventListeners()
	self:removeEventCb(TacController.instance, TacOuterEvent.RefreshTalentInfo, self.attrRefresh, self)
end

function TacOuterTalentItem:_btnLockClick(talentItem)
	if not self.isEdit then
		return
	end

	talentItem.lockState = not talentItem.lockState

	local lockedSlotIndexes = {}

	for slotIndex, talentItem in ipairs(self.talentItemList) do
		if talentItem.lockState then
			table.insert(lockedSlotIndexes, slotIndex)
		end
	end

	talentItem.anim:Play(talentItem.lockState and "lock" or "unlock", 0, 0)
	talentItem.anim:Update(0)
	Activity249Rpc.instance:sendAct249SetTalentLocksRequest(self.activityId, self.actorId, lockedSlotIndexes)
end

function TacOuterTalentItem:refreshUI(actorId)
	local unlockIndex = tabletool.indexOf(TacOuterModel.instance:getUnlockActorList(), self.actorId)

	self.isUnlock = self._displayOnly or unlockIndex and unlockIndex > 0
	self.actorId = actorId or self.actorId
	self.actorCo = TacBattleConfig.instance:getUnitConfig(self.actorId)

	local attrLevel = ATTR_STAR_LEVEL

	self.actorAttrCo = TacBattleConfig.instance:getUnitAttributeConfig(self.actorId, attrLevel)

	self:refreshLevelText(attrLevel)

	self.talentInfoMo = TacOuterModel.instance:getTalentInfo(self.actorId)
	self.talentLevel = TacOuterModel.instance:getTalentLevel(self.playMode, self.isEnemy, actorId, self.userLineUpMo)

	if not self.rolecomp then
		self._goRole = gohelper.clone(self.actorGroupItem, self._goroleMesh, "actorGroupItem")
		self.rolecomp = MonoHelper.addNoUpdateLuaComOnceToGo(self._goRole, TacOuterActorGroupItemComp)
	end

	local actorData = {
		level = self.level,
		id = self.actorId
	}

	self.rolecomp:initItem(actorData, true, self.viewAbLoader)
	self.rolecomp:setLimitHeight(TacEnum.ActorHeight.Talent)
	self._simagerare:LoadImage(ResUrl.getTacSingleBg(string.format("tac_difficult_card_%d", self.rare)))

	self._txtName.text = self.actorCo.name

	if not self.nameMat then
		self.nameMat = UnityEngine.Object.Instantiate(self._txtName.fontSharedMaterial)
		self._txtName.fontSharedMaterial = self.nameMat
	end

	self:refreshSlotItem()

	local tagDataList = GameUtil.splitString2(self.actorCo.tag)

	gohelper.CreateObjList(self, self.onTagItemShow, tagDataList, self._gotagContent, self._gotagItem)
	self.rolecomp:setSpriteColor(self.isUnlock and TacEnum.NormalActorColor or TacEnum.LockActorColor)
end

function TacOuterTalentItem:refreshLevelText(level)
	self._txtLevel.text = string.format("Lv.%d", level)

	self._txtLevel:ForceMeshUpdate()

	local width = math.max(200, self._txtLevel.preferredWidth + 10)

	self._txtLevel.rectTransform.sizeDelta = Vector2(width, 60)
end

function TacOuterTalentItem:refreshSlotItem()
	local unlockIndex = tabletool.indexOf(TacOuterModel.instance:getUnlockActorList(), self.actorId)

	self.isUnlock = self._displayOnly or unlockIndex and unlockIndex > 0

	local actorData = {
		level = self.level,
		id = self.actorId
	}

	self.rolecomp:initItem(actorData, self.isUnlock, self.viewAbLoader)

	self.isSlotEmpty = not self.talentInfoMo or TacOuterModel.instance:isTalentSlotEmpty(self.playMode, self.isEnemy, self.actorId, self.userLineUpMo)

	gohelper.setActive(self._goempty, self.isSlotEmpty)
	gohelper.setActive(self._scrolltalent.gameObject, not self.isSlotEmpty)
	gohelper.setActive(self._goattrContent, true)
	gohelper.CreateObjList(self, self.onAttrItemShow, TacEnum.ActorAttrList, self._goattrContent, self._imageattr.gameObject)

	if self.isSlotEmpty then
		return
	end

	self.talentLevel = TacOuterModel.instance:getTalentLevel(self.playMode, self.isEnemy, self.actorId, self.userLineUpMo)

	local talentSlotDataMap = TacOuterModel.instance:getTalentDataMap(self.playMode, self.isEnemy, self.actorId, self.userLineUpMo)

	for slotIndex, slotData in ipairs(talentSlotDataMap) do
		local talentItem = self.talentItemList[slotIndex]

		if not talentItem then
			talentItem = {
				slotIndex = slotIndex,
				go = gohelper.clone(self._gotalentItem, self._gotalentContent, "talentItem" .. slotIndex)
			}
			talentItem.imageRare = gohelper.findChildImage(talentItem.go, "layout/attr/image_rare")
			talentItem.bgLock = gohelper.findChildImage(talentItem.go, "layout/attr/bg_lock")
			talentItem.imageIcon = gohelper.findChildImage(talentItem.go, "layout/attr/image_icon")
			talentItem.txtName = gohelper.findChildText(talentItem.go, "layout/attr/txt_name")
			talentItem.txtValue = gohelper.findChildText(talentItem.go, "layout/attr/txt_value")
			talentItem.goRecommend = gohelper.findChild(talentItem.go, "layout/go_recommend")
			talentItem.btnLock = gohelper.findChildButtonWithAudio(talentItem.go, "layout/btn_lock")

			talentItem.btnLock:AddClickListener(self._btnLockClick, self, talentItem)

			talentItem.goLocked = gohelper.findChild(talentItem.go, "layout/btn_lock/go_locked")
			talentItem.goUnlocked = gohelper.findChild(talentItem.go, "layout/btn_lock/go_unlocked")
			talentItem.outlineMat = UnityEngine.Object.Instantiate(talentItem.txtName.fontSharedMaterial)
			talentItem.txtName.fontSharedMaterial = talentItem.outlineMat
			talentItem.txtValue.fontSharedMaterial = talentItem.outlineMat
			talentItem.anim = talentItem.go:GetComponent(typeof(UnityEngine.Animator))
			self.talentItemList[slotIndex] = talentItem
		end

		gohelper.setActive(talentItem.go, true)

		talentItem.slotData = slotData
		talentItem.attrConfig = TacBattleConfig.instance:getAttributeConfig(slotData.talentType)
		talentItem.txtName.text = talentItem.attrConfig.name
		talentItem.txtValue.text = string.format("+%.1f%%", math.floor(slotData.value / 100) / 10)

		local maxTalentValue = TacOuterConfig.instance:getMaxTalentAttrValue(slotData.talentType)

		talentItem.bgLock.fillAmount = 1 - slotData.value / maxTalentValue

		SLFramework.UGUI.GuiHelper.SetColor(talentItem.txtValue, slotData.value == maxTalentValue and TacEnum.TalentMaxColor or TacEnum.TalentNormalColor)

		local talentAttrConfig = TacOuterConfig.instance:getTalentAttrConfig(talentItem.attrConfig.id, self.talentLevel)

		UISpriteSetMgr.instance:setTacIconSprite(talentItem.imageRare, "tac_talent_rare_" .. talentAttrConfig.rarity)
		UISpriteSetMgr.instance:setTacIconSprite(talentItem.bgLock, string.format("tac_talent_rare_%s_1", talentAttrConfig.rarity))

		local rareColor = TacEnum.TalentOutlineColor[talentAttrConfig.rarity]

		talentItem.outlineMat:SetColor("_UnderlayColor", GameUtil.parseColor(rareColor))

		if not string.nilorempty(talentItem.attrConfig.icon) then
			UISpriteSetMgr.instance:setTacIconSprite(talentItem.imageIcon, talentItem.attrConfig.icon)
		end

		talentItem.lockState = TacOuterModel.instance:getTalentSlotLockState(self.actorId, slotIndex)

		local recommendList = TacOuterConfig.instance:getTalentRecommendAttrList(self.actorId, slotIndex)
		local isRecommend = tabletool.indexOf(recommendList, talentItem.attrConfig.id)

		gohelper.setActive(talentItem.goRecommend, isRecommend)
		gohelper.setActive(talentItem.goLocked, talentItem.lockState and self.isEdit)
		gohelper.setActive(talentItem.goUnlocked, not talentItem.lockState and self.isEdit)
		gohelper.setActive(talentItem.btnLock.gameObject, self.isEdit)
	end
end

function TacOuterTalentItem:onAttrItemShow(obj, data, index)
	local image = obj:GetComponent(gohelper.Type_Image)
	local txtAttrNum = gohelper.findChildText(obj, "#txt_attrNum")
	local attrConfig = TacBattleConfig.instance:getAttributeConfig(data)

	if data == TacEnum.ActorAttr.Hp then
		local attrValue = TacAttributeComponent.truncDisplayValue(TacOuterModel.instance:getTalentAttrValue(self.actorId, TacEnum.ActorAttr.Hp, self.actorAttrCo.max_hp))

		txtAttrNum.text = self.isUnlock and (attrConfig.isFixed and string.format("%d%%", attrValue) or attrValue) or luaLang("tac_actor_lockAttr")
	elseif data == TacEnum.ActorAttr.Attack then
		local attrValue = TacAttributeComponent.truncDisplayValue(TacOuterModel.instance:getTalentAttrValue(self.actorId, TacEnum.ActorAttr.Attack, self.actorAttrCo.attack))

		txtAttrNum.text = self.isUnlock and (attrConfig.isFixed and string.format("%d%%", attrValue) or attrValue) or luaLang("tac_actor_lockAttr")
	elseif data == TacEnum.ActorAttr.Defense then
		local attrValue = TacAttributeComponent.truncDisplayValue(TacOuterModel.instance:getTalentAttrValue(self.actorId, TacEnum.ActorAttr.Defense, self.actorAttrCo.defense))

		txtAttrNum.text = self.isUnlock and (attrConfig.isFixed and string.format("%d%%", attrValue) or attrValue) or luaLang("tac_actor_lockAttr")
	elseif data == TacEnum.ActorAttr.MoveSpeed then
		local attrValue = TacAttributeComponent.truncDisplayValue(TacOuterModel.instance:getTalentAttrValue(self.actorId, TacEnum.ActorAttr.MoveSpeed, self.actorAttrCo.move_speed))

		txtAttrNum.text = self.isUnlock and (attrConfig.isFixed and string.format("%d%%", attrValue) or attrValue) or luaLang("tac_actor_lockAttr")
	elseif data == TacEnum.ActorAttr.AttackSpeed then
		local attrValue = TacAttributeComponent.truncDisplayValue(TacOuterModel.instance:getTalentAttrValue(self.actorId, TacEnum.ActorAttr.AttackSpeed, self.actorAttrCo.attack_speed))

		txtAttrNum.text = self.isUnlock and (attrConfig.isFixed and string.format("%d%%", attrValue) or attrValue) or luaLang("tac_actor_lockAttr")
	elseif data == TacEnum.ActorAttr.SkillCD then
		local attrValue = TacAttributeComponent.truncDisplayValue(TacOuterModel.instance:getTalentAttrValue(self.actorId, TacEnum.ActorAttr.SkillCD, self.actorAttrCo.cd))

		txtAttrNum.text = self.isUnlock and (attrConfig.isFixed and string.format("%d%%", attrValue) or attrValue) or luaLang("tac_actor_lockAttr")
	end

	local isSelectTalent = false
	local talentSlotDataMap = TacOuterModel.instance:getTalentDataMap(self.playMode, self.isEnemy, self.actorId, self.userLineUpMo)

	if not self.isSlotEmpty then
		for _, slotData in ipairs(talentSlotDataMap) do
			local attrConfig = TacBattleConfig.instance:getAttributeConfig(slotData.talentType)

			if attrConfig.id == data then
				isSelectTalent = true

				break
			end
		end
	end

	local iconName = isSelectTalent and string.format("tac_talent_icon_%d_1", index) or string.format("tac_talent_icon_%d", index)

	SLFramework.UGUI.GuiHelper.SetColor(txtAttrNum, isSelectTalent and TacEnum.TalentAttrColor.Select or TacEnum.TalentAttrColor.Normal)

	local outLineColor = isSelectTalent and TacEnum.TalentAttrColor.SelectOutline or TacEnum.TalentAttrColor.NormalOutline

	if outLineColor then
		self:setTxtOutlineColor(txtAttrNum, index, outLineColor, self._attrNumMatMap)
	end

	UISpriteSetMgr.instance:setTacIconSprite(image, iconName)
end

function TacOuterTalentItem:onTagItemShow(obj, data, index)
	local tagName = data[1]
	local tagIcon = data[2]
	local imagetag = gohelper.findChildImage(obj, "image_tag")
	local txttag = gohelper.findChildText(obj, "image_tag/txt_tag")

	UISpriteSetMgr.instance:setTacIconSprite(imagetag, "tac_difficult_tag_" .. tagIcon)

	local outLineColor = TacEnum.TagOutlineColor[tonumber(tagIcon)]

	if outLineColor then
		self:setTxtOutlineColor(txttag, index, outLineColor, self._tagMatMap)
	end

	txttag.text = tagName
end

function TacOuterTalentItem:setTxtOutlineColor(txt, index, colorStr, matMap)
	matMap = matMap or {}

	local mat = matMap[index]

	if not mat then
		mat = UnityEngine.Object.Instantiate(txt.fontSharedMaterial)
		matMap[index] = mat
	end

	txt.fontSharedMaterial = mat

	mat:SetColor("_UnderlayColor", GameUtil.parseColor(colorStr))
end

function TacOuterTalentItem:attrRefresh()
	for _, talentItem in ipairs(self.talentItemList) do
		talentItem.anim:Play("refresh", 0, 0)
		talentItem.anim:Update(0)
		AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_xianjing_deliver_shine)
	end

	TaskDispatcher.cancelTask(self.refreshSlotItem, self)
	TaskDispatcher.runDelay(self.refreshSlotItem, self, 0.16)
end

function TacOuterTalentItem:setIsEnemy(isEnemy)
	self.isEnemy = isEnemy
end

function TacOuterTalentItem:setPlayMode(playMode)
	self.playMode = playMode
end

function TacOuterTalentItem:setUserLineUpMo(userLineUpMo)
	self.userLineUpMo = userLineUpMo
end

function TacOuterTalentItem:onDestroy()
	for _, talentItem in ipairs(self.talentItemList) do
		talentItem.btnLock:RemoveClickListener()
		UnityEngine.Object.Destroy(talentItem.outlineMat)

		talentItem.outlineMat = nil
	end

	if self._tagMatMap then
		for _, mat in pairs(self._tagMatMap) do
			UnityEngine.Object.Destroy(mat)
		end

		self._tagMatMap = nil
	end

	if self._attrNumMatMap then
		for _, mat in pairs(self._attrNumMatMap) do
			UnityEngine.Object.Destroy(mat)
		end

		self._attrNumMatMap = nil
	end

	if self.nameMat then
		UnityEngine.Object.Destroy(self.nameMat)

		self.nameMat = nil
	end

	self._simagerare:UnLoadImage()
	TaskDispatcher.cancelTask(self.refreshSlotItem, self)
end

return TacOuterTalentItem
