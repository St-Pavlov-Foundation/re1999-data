-- chunkname: @modules/logic/character/view/plan/CharacterSwitchPlanItem.lua

module("modules.logic.character.view.plan.CharacterSwitchPlanItem", package.seeall)

local CharacterSwitchPlanItem = class("CharacterSwitchPlanItem", ListScrollCellExtend)

function CharacterSwitchPlanItem:onInitView()
	self._goselect = gohelper.findChild(self.viewGO, "go_select")
	self._goIcon = gohelper.findChild(self.viewGO, "icon")
	self._btnclick = gohelper.findChildButtonWithAudio(self.viewGO, "btn_click")
	self._gohas = gohelper.findChild(self.viewGO, "go_has")
	self._txtname = gohelper.findChildText(self.viewGO, "#txt_name")
	self._goempty = gohelper.findChild(self.viewGO, "empty")
	self._goherogrid = gohelper.findChild(self.viewGO, "has/#go_herogrid")
	self._goheroItem = gohelper.findChild(self.viewGO, "has/#go_herogrid/item")
	self._gonum = gohelper.findChild(self.viewGO, "has/#go_num")
	self._txtnum = gohelper.findChildText(self.viewGO, "has/#go_num/txt")
	self._btndelete = gohelper.findChildButtonWithAudio(self.viewGO, "has/#btn_delete")
	self._btnedit = gohelper.findChildButtonWithAudio(self.viewGO, "has/#btn_edit")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function CharacterSwitchPlanItem:addEvents()
	self._btnclick:AddClickListener(self._btnclickOnClick, self)
	self._btndelete:AddClickListener(self._btndeleteOnClick, self)
	self._btnedit:AddClickListener(self._btneditOnClick, self)
end

function CharacterSwitchPlanItem:removeEvents()
	self._btnclick:RemoveClickListener()
	self._btndelete:RemoveClickListener()
	self._btnedit:RemoveClickListener()
end

function CharacterSwitchPlanItem:_btnclickOnClick()
	local heroCount = self:_getHeroSkinCount()

	if heroCount > 0 then
		CharacterController.instance:dispatchEvent(CharacterEvent.onSelectCharacterPlane, self._groupId)
	else
		self:_btneditOnClick()
	end
end

function CharacterSwitchPlanItem:_btndeleteOnClick()
	if not self._heroSkins or #self._heroSkins == 0 then
		return
	end

	GameFacade.showMessageBox(MessageBoxIdDefine.MainHeroSkinDeletePlan, MsgBoxEnum.BoxType.Yes_No, self._onDeletePlan, nil, nil, self)
end

function CharacterSwitchPlanItem:_onDeletePlan()
	self._mo:clearHeroSkin()

	local heroId, skinId, isRandom, selectGroupId = CharacterSwitchListModel.instance:getMainHero()

	if isRandom and selectGroupId == self._groupId then
		CharacterSwitchListModel.instance:changeMainHero(heroId, skinId, true)
	end

	CharacterController.instance:dispatchEvent(CharacterEvent.onDeletePlan, self._groupId)
	PlayerRpc.instance:sendSaveRandomShowboardGroupRequest(self._groupId, self.startPlayHero, self)
end

function CharacterSwitchPlanItem:_btneditOnClick()
	CharacterController.instance:dispatchEvent(CharacterEvent.onEditCharacterPlane, self._groupId)
end

function CharacterSwitchPlanItem:_editableInitView()
	self._heroItems = self:getUserDataTb_()

	gohelper.setActive(self._goheroItem, false)

	local go = gohelper.findChild(self.viewGO, "has")

	self._animator = go:GetComponent(typeof(UnityEngine.Animator))
end

function CharacterSwitchPlanItem:_editableAddEvents()
	return
end

function CharacterSwitchPlanItem:_editableRemoveEvents()
	return
end

function CharacterSwitchPlanItem:onUpdateMO(mo)
	self._mo = mo
	self._groupId = self._mo:getGroupId()
	self._txtname.text = mo:getName()

	self:refreshUI()
end

function CharacterSwitchPlanItem:refreshUI()
	local heroCount = self:_getHeroSkinCount()

	self._txtnum.text = heroCount

	local isEmpty = heroCount == 0

	gohelper.setActive(self._gohas, not isEmpty)
	gohelper.setActive(self._btnedit.gameObject, not isEmpty)
	gohelper.setActive(self._btndelete.gameObject, not isEmpty)
	gohelper.setActive(self._gonum.gameObject, not isEmpty)
	gohelper.setActive(self._goempty, isEmpty)

	self._switchIndex = 0

	self:_refreshHero()
end

function CharacterSwitchPlanItem:_getHeroSkinCount()
	self._heroSkins = self._mo:getHeroSkinList()

	local heroCount = self._heroSkins and #self._heroSkins or 0

	return heroCount
end

function CharacterSwitchPlanItem:refreshUse(isUse)
	local color = isallrandom and "#DF6931" or "#E7DCCF"

	self._txtname.color = GameUtil.parseColor(color)

	gohelper.setActive(self._goIcon, isUse)
end

function CharacterSwitchPlanItem:startPlayHero()
	self._switchIndex = 0

	self:refreshUI()
	TaskDispatcher.cancelTask(self._switchHeroGroup, self)
	TaskDispatcher.cancelTask(self._refreshHero, self)

	self._heroSkins = self._mo:getHeroSkinList()

	local heroCount = self._heroSkins and #self._heroSkins or 0

	if heroCount <= CharacterSwitchEnum.PlanItemHeroCount then
		self:_refreshHero()
	else
		TaskDispatcher.runRepeat(self._switchHeroGroup, self, CharacterSwitchEnum.PlanItemHeroSwitchTime)
	end
end

function CharacterSwitchPlanItem:pausePlayHero()
	TaskDispatcher.cancelTask(self._switchHeroGroup, self)
	TaskDispatcher.cancelTask(self._refreshHero, self)
end

function CharacterSwitchPlanItem:_switchHeroGroup()
	self._animator:Play("switch", 0, 0)
	TaskDispatcher.cancelTask(self._refreshHero, self)
	TaskDispatcher.runDelay(self._refreshHero, self, 0.333)
end

function CharacterSwitchPlanItem:_refreshHero()
	if self._heroSkins then
		local initIndex = self._switchIndex * CharacterSwitchEnum.PlanItemHeroCount
		local count = 0

		for i = 1, CharacterSwitchEnum.PlanItemHeroCount do
			local item = self:_getHeroItem(i)
			local mo = self._heroSkins[initIndex + i]

			if mo and item then
				count = count + 1

				item.simgIcon:LoadImage(ResUrl.getHeadIconSmall(mo.skin))
			end
		end

		for i, item in ipairs(self._heroItems) do
			gohelper.setActive(item.go, i <= count)
		end

		if #self._heroSkins <= CharacterSwitchEnum.PlanItemHeroCount then
			TaskDispatcher.cancelTask(self._switchHeroGroup, self)

			return
		end

		if (self._switchIndex + 1) * CharacterSwitchEnum.PlanItemHeroCount >= #self._heroSkins then
			self._switchIndex = 0
		else
			self._switchIndex = self._switchIndex + 1
		end
	end
end

function CharacterSwitchPlanItem:onSelect(isSelect)
	gohelper.setActive(self._goselect, isSelect)
end

function CharacterSwitchPlanItem:_getHeroItem(index)
	local item = self._heroItems[index]

	if not item then
		item = self:getUserDataTb_()
		item.go = gohelper.cloneInPlace(self._goheroItem)
		item.simgIcon = gohelper.findChildSingleImage(item.go, "#simage_icon")

		gohelper.setActive(item.simgIcon.gameObject, true)

		self._heroItems[index] = item
	end

	return item
end

function CharacterSwitchPlanItem:onDestroyView()
	TaskDispatcher.cancelTask(self._switchHeroGroup, self)
	TaskDispatcher.cancelTask(self._refreshHero, self)

	for i, item in ipairs(self._heroItems) do
		item.simgIcon:UnLoadImage()
	end
end

return CharacterSwitchPlanItem
