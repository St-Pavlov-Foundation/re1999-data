-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterRecordPreviewView.lua

module("modules.logic.tac.tac.view.outer.TacOuterRecordPreviewView", package.seeall)

local TacOuterRecordPreviewView = class("TacOuterRecordPreviewView", BaseView)

function TacOuterRecordPreviewView:onInitView()
	self._goplane = gohelper.findChild(self.viewGO, "root/#go_plane")
	self._gogrid = gohelper.findChild(self.viewGO, "root/#go_plane/#go_grid")
	self._goactorList = gohelper.findChild(self.viewGO, "root/#go_plane/#go_actorList")
	self._gopopulation = gohelper.findChild(self.viewGO, "root/#go_population")
	self._txtpopulation = gohelper.findChildText(self.viewGO, "root/#go_population/#txt_population")
	self._goplayerinfo = gohelper.findChild(self.viewGO, "root/#go_playerinfo")
	self._simageheadicon = gohelper.findChildSingleImage(self.viewGO, "root/#go_playerinfo/head/#simage_headicon")
	self._txtplayerName = gohelper.findChildText(self.viewGO, "root/#go_playerinfo/#txt_playerName")
	self._btntechnology = gohelper.findChildButtonWithAudio(self.viewGO, "root/bottombg/actions/#btn_technology")
	self._btntalent = gohelper.findChildButtonWithAudio(self.viewGO, "root/bottombg/actions/#btn_talent")
	self._gotopleft = gohelper.findChild(self.viewGO, "#go_topleft")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function TacOuterRecordPreviewView:addEvents()
	self._btntechnology:AddClickListener(self._btntechnologyOnClick, self)
	self._btntalent:AddClickListener(self._btntalentOnClick, self)
end

function TacOuterRecordPreviewView:removeEvents()
	self._btntechnology:RemoveClickListener()
	self._btntalent:RemoveClickListener()
end

function TacOuterRecordPreviewView:_btncloseTipOnClick()
	gohelper.setActive(self._goSkillTip, false)
	gohelper.setActive(self._goselected, false)
end

function TacOuterRecordPreviewView:_btncloseOnClick()
	gohelper.setActive(self._goSelectTip, false)
	gohelper.setActive(self._goselected, false)
end

function TacOuterRecordPreviewView:_btnskillOnClick()
	gohelper.setActive(self._goSkillTip, true)
	gohelper.setActive(self._goselected, not self.isActorUpType)
end

function TacOuterRecordPreviewView:_btntechnologyOnClick()
	TacController.instance:openTacTechView()
end

function TacOuterRecordPreviewView:_btntalentOnClick()
	local actorIdList = {}

	for _, actorData in ipairs(self.actorDataList) do
		table.insert(actorIdList, actorData.id)
	end

	local param = {
		displayOnly = true,
		actorIdList = actorIdList,
		isFlip = self.viewParam.isFlip,
		userLineUpMo = self.userLineUpMo
	}

	TacController.instance:openTacOuterTalentView(param)
end

function TacOuterRecordPreviewView:_editableInitView()
	local actorGroupItemUrl = self.viewContainer:getSetting().otherRes[1]

	self._goactorGroupItem = self.viewContainer:getResInst(actorGroupItemUrl, self._goactorList, "actorGroupItemUrl")
	self.actorMaxNum = TacOuterConfig.instance:getConstValue(TacEnum.ConstId.ActorMaxNum, true)

	gohelper.setActive(self._goactorGroupItem, false)

	self.actorUpItemMap = self:getUserDataTb_()
end

function TacOuterRecordPreviewView:onUpdateParam()
	return
end

function TacOuterRecordPreviewView:onOpen()
	self.actorDataList = self.viewParam.actorDataList or {}
	self.leaderId = self.viewParam.leaderId
	self.viewAbLoader = self.viewContainer._abLoader
	self.isPlayIdle = self.viewParam.isPlayIdle
	self.playerData = self.viewParam.playerData
	self.specialtyTroopId = self.viewParam.specialtyTroopId
	self.userLineUpMo = self.viewParam.userLineUpMo

	self:initRoleNode()
	self:refreshActorGrid()
	self:refreshUI()
end

function TacOuterRecordPreviewView:initRoleNode()
	self._goRole = gohelper.findChild(self.viewGO, "root/Role")
	self._goRoleFlip = gohelper.findChild(self.viewGO, "root/RoleFlip")
	self._goRoleRoot = self.viewParam.isFlip and self._goRoleFlip or self._goRole
	self._simageleader = gohelper.findChildSingleImage(self._goRoleRoot, "Leader/Mesh/#simage_leader")
	self._goactorUp = gohelper.findChild(self._goRoleRoot, "Skill/#go_actorUp")
	self._imageactorUp = gohelper.findChildImage(self._goRoleRoot, "Skill/#go_actorUp/actor/icon")
	self._goactorUpEmpty = gohelper.findChild(self._goRoleRoot, "Skill/#go_actorUp/actor/emptyIcon")
	self._goSelectTip = gohelper.findChild(self._goRoleRoot, "Skill/#go_actorUp/actor/#go_SelectTip")
	self._btnclose = gohelper.findChildButtonWithAudio(self._goRoleRoot, "Skill/#go_actorUp/actor/#go_SelectTip/#btn_close")
	self._scrollcard = gohelper.findChildScrollRect(self._goRoleRoot, "Skill/#go_actorUp/actor/#go_SelectTip/#scroll_card")
	self._gocontent = gohelper.findChild(self._goRoleRoot, "Skill/#go_actorUp/actor/#go_SelectTip/#scroll_card/viewport/#go_content")
	self._goskillActorItem = gohelper.findChild(self._goRoleRoot, "Skill/#go_actorUp/actor/#go_SelectTip/#scroll_card/viewport/#go_content/#go_skillActorItem")
	self._goskill = gohelper.findChild(self._goRoleRoot, "Skill/#go_skill")
	self._imageskill = gohelper.findChildImage(self._goRoleRoot, "Skill/#go_skill/#image_skill")
	self._goSkillTip = gohelper.findChild(self._goRoleRoot, "Skill/#go_skill/#go_SkillTip")
	self._btncloseTip = gohelper.findChildButtonWithAudio(self._goRoleRoot, "Skill/#go_skill/#go_SkillTip/#btn_closeTip")
	self._scrollSkillTip = gohelper.findChildScrollRect(self._goRoleRoot, "Skill/#go_skill/#go_SkillTip/#scroll_skillTip")
	self._txtSkillName = gohelper.findChildText(self._goRoleRoot, "Skill/#go_skill/#go_SkillTip/#scroll_skillTip/Viewport/SkillTip/#txt_SkillName")
	self._txtSkillTip = gohelper.findChildText(self._goRoleRoot, "Skill/#go_skill/#go_SkillTip/#scroll_skillTip/Viewport/SkillTip/#txt_SkillTip")
	self._fixSkillTipBreakLine = MonoHelper.addNoUpdateLuaComOnceToGo(self._txtSkillTip.gameObject, FixTmpBreakLine)
	self._goselected = gohelper.findChild(self._goRoleRoot, "Skill/#go_selected")
	self._btnskill = gohelper.findChildButtonWithAudio(self._goRoleRoot, "Skill/#btn_skill")

	transformhelper.setLocalScale(self._goplane.transform, self.viewParam.isFlip and -1 or 1, 1, 1)
	gohelper.setActive(self._goRole, not self.viewParam.isFlip)
	gohelper.setActive(self._goRoleFlip, self.viewParam.isFlip)
	gohelper.setActive(self._goSelectTip, false)
	gohelper.setActive(self._goSkillTip, false)
	gohelper.setActive(self._goskillActorItem, false)
	gohelper.setActive(self._goselected, false)
	self._btnclose:AddClickListener(self._btncloseOnClick, self)
	self._btncloseTip:AddClickListener(self._btncloseTipOnClick, self)
	self._btnskill:AddClickListener(self._btnskillOnClick, self)
end

function TacOuterRecordPreviewView:refreshActorGrid()
	local gridData = {
		gridRoot = self._gogrid,
		actorRoot = self._goactorList,
		actorGroupItem = self._goactorGroupItem,
		viewAbLoader = self.viewAbLoader,
		isPlayIdle = self.isPlayIdle
	}

	self.actorGridComp = MonoHelper.addNoUpdateLuaComOnceToGo(self._goplane, TacOuterActorGridComp, gridData)

	self.actorGridComp:refreshUI(self.actorDataList)
end

function TacOuterRecordPreviewView:refreshUI()
	self.leaderCo = TacOuterConfig.instance:getLeaderConfig(self.leaderId)

	self._simageleader:LoadImage(self.leaderCo.icon, self.setRoleImageSize, self)

	self.isActorUpType = self.leaderCo.skillshowType == "1"

	local skillId = tonumber(self.leaderCo.abilityId)
	local skillConfig = TacBattleConfig.instance:getAbilityConfig(skillId)

	UISpriteSetMgr.instance:setTacIconSprite(self._imageskill, skillConfig.skillIcon)

	self._txtSkillTip.text = TacController.instance:changeDescColor(skillConfig.skill_desc, TacEnum.LightColorList, TacEnum.DarkColorList)
	self._txtSkillName.text = skillConfig.name
	self._scrollSkillTip.verticalNormalizedPosition = 1

	self._fixSkillTipBreakLine:refreshTmpContent(self._txtSkillTip)
	gohelper.setActive(self._gopopulation, false)

	self._txtpopulation.text = string.format("%d/%d", #self.actorDataList, self.actorMaxNum)

	local playerId = self.playerData and not string.nilorempty(self.playerData.userId) and tonumber(self.playerData.userId) or 0

	gohelper.setActive(self._goplayerinfo, playerId > 0)

	if playerId and playerId > 0 then
		if not self.liveHeadIcon then
			local commonLiveIcon = IconMgr.instance:getCommonLiveHeadIcon(self._simageheadicon)

			self.liveHeadIcon = commonLiveIcon
		end

		self.liveHeadIcon:setLiveHead(self.playerData.portrait)

		self._txtplayerName.text = self.playerData.name
	end

	self:refreshSkillUI()

	if self.isActorUpType then
		if self.specialtyTroopId and self.specialtyTroopId > 0 then
			gohelper.setActive(self._goactorUpEmpty, false)

			local actorCo = TacBattleConfig.instance:getUnitConfig(self.specialtyTroopId)

			UISpriteSetMgr.instance:setTacIconSprite(self._imageactorUp, actorCo.icon)
			gohelper.setActive(self._imageactorUp.gameObject, true)
		else
			gohelper.setActive(self._goactorUpEmpty, true)
			gohelper.setActive(self._imageactorUp.gameObject, false)
		end
	end
end

function TacOuterRecordPreviewView:refreshSkillUI()
	gohelper.setActive(self._goactorUp, self.isActorUpType)
	gohelper.setActive(self._goskill, not self.isActorUpType)

	if self.isActorUpType then
		local actorUpDataList = {}

		table.insert(actorUpDataList, {
			id = 0,
			level = 1
		})

		for _, actorData in ipairs(self.actorDataList) do
			local actorUpData = {
				level = 1,
				id = actorData.id
			}

			table.insert(actorUpDataList, actorUpData)
		end

		for _, actorUpData in ipairs(actorUpDataList) do
			local actorUpItem = self.actorUpItemMap[actorUpData.id]

			if not actorUpItem then
				actorUpItem = {
					id = actorUpData.id,
					go = gohelper.clone(self._goskillActorItem, self._gocontent, "actorUpItem" .. actorUpData.id)
				}
				actorUpItem.goSelect = gohelper.findChild(actorUpItem.go, "go_selected")
				actorUpItem.goHas = gohelper.findChild(actorUpItem.go, "go_has")
				actorUpItem.actorGo = gohelper.clone(self._goactorGroupItem, actorUpItem.goHas, "actorGroupItem_" .. actorUpData.id)
				actorUpItem.actorComp = MonoHelper.addNoUpdateLuaComOnceToGo(actorUpItem.actorGo, TacOuterActorGroupItemComp)
				actorUpItem.goEmpty = gohelper.findChild(actorUpItem.go, "go_empty")
				self.actorUpItemMap[actorUpData.id] = actorUpItem
			end

			gohelper.setActive(actorUpItem.go, true)

			if actorUpData.id > 0 then
				gohelper.setActive(actorUpItem.goEmpty, false)
				gohelper.setActive(actorUpItem.goHas, true)
				gohelper.setActive(actorUpItem.goSelect, false)
				actorUpItem.actorComp:initItem(actorUpData, false, self.viewAbLoader)
			else
				gohelper.setActive(actorUpItem.goEmpty, true)
				gohelper.setActive(actorUpItem.goHas, false)
				gohelper.setActive(actorUpItem.goSelect, true)
			end
		end
	end
end

function TacOuterRecordPreviewView:actorUpShow(obj, data, index)
	gohelper.setActive(obj, index <= data)
end

function TacOuterRecordPreviewView:setRoleImageSize()
	ZProj.UGUIHelper.SetImageSize(self._simageleader.gameObject)
end

function TacOuterRecordPreviewView:onClose()
	self._btnclose:RemoveClickListener()
	self._btncloseTip:RemoveClickListener()
	self._btnskill:RemoveClickListener()
end

function TacOuterRecordPreviewView:onDestroyView()
	self._simageleader:UnLoadImage()
end

return TacOuterRecordPreviewView
