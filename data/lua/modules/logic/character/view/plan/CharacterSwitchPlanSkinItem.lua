-- chunkname: @modules/logic/character/view/plan/CharacterSwitchPlanSkinItem.lua

module("modules.logic.character.view.plan.CharacterSwitchPlanSkinItem", package.seeall)

local CharacterSwitchPlanSkinItem = class("CharacterSwitchPlanSkinItem", CharacterSwitchSkinItem)

function CharacterSwitchPlanSkinItem:addEventListeners()
	CharacterSwitchPlanSkinItem.super.addEventListeners(self)

	self._click = gohelper.getClickWithAudio(self.viewGO, AudioEnum.UI.play_ui_character_switch)

	if self._click then
		self._click:AddClickListener(self._onClick, self)
	end

	CharacterController.instance:registerCallback(CharacterEvent.onSwitchPlanHeroSkin, self._switchHeroSkin, self)
end

function CharacterSwitchPlanSkinItem:removeEventListeners()
	CharacterSwitchPlanSkinItem.super.removeEventListeners(self)
	CharacterController.instance:unregisterCallback(CharacterEvent.onSwitchPlanHeroSkin, self._switchHeroSkin, self)

	if self._click then
		self._click:RemoveClickListener()
	end
end

function CharacterSwitchPlanSkinItem:init(go)
	CharacterSwitchPlanSkinItem.super.init(self, go)

	self._goplanhashero = gohelper.findChild(self.viewGO, "heroskin/#go_hasSelected")
	self._goselect = gohelper.findChild(self.viewGO, "heroskin/#go_selected")

	gohelper.setActive(self._unselectGo, false)
end

function CharacterSwitchPlanSkinItem:setPlanGroupMo()
	local groupId = CharacterSwitchPlanHeroListModel.instance:getGroupId()

	if groupId then
		self._planGroupMo = CharacterModel.instance:getShowHeroPlanMo(groupId)
	end
end

function CharacterSwitchPlanSkinItem:_onClick()
	self._planGroupMo:changeEditorHeroSkin(self._heroId, self._skinId)
	CharacterController.instance:dispatchEvent(CharacterEvent.onSwitchPlanHeroSkin, self._heroId, self._skinId)
	CharacterController.instance:dispatchEvent(CharacterEvent.onRefreshEditHeroSkin)
end

function CharacterSwitchPlanSkinItem:setSelected(value)
	if not self.viewGO then
		return
	end

	self._selected = value

	gohelper.setActive(self._selectGo, value)
	gohelper.setActive(self._goselect, value)

	self._canvas.alpha = 1

	self:refreshPlanHeroSkin()
end

function CharacterSwitchPlanSkinItem:refreshPlanHeroSkin()
	if self._planGroupMo then
		local hasSkin = self._planGroupMo:hasHeroSkin(self._heroId, self._skinId) ~= nil

		gohelper.setActive(self._goplanhashero, hasSkin)
	end
end

return CharacterSwitchPlanSkinItem
