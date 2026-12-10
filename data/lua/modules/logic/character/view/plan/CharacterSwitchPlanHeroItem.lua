-- chunkname: @modules/logic/character/view/plan/CharacterSwitchPlanHeroItem.lua

module("modules.logic.character.view.plan.CharacterSwitchPlanHeroItem", package.seeall)

local CharacterSwitchPlanHeroItem = class("CharacterSwitchPlanHeroItem", CharacterSwitchItem)

function CharacterSwitchPlanHeroItem:addEvents()
	CharacterController.instance:registerCallback(CharacterEvent.onRefreshEditHeroSkin, self._refreshNum, self)
	CharacterController.instance:registerCallback(CharacterEvent.onReceiveSaveRandomShowboardGroupReply, self._refreshNum, self)
end

function CharacterSwitchPlanHeroItem:removeEvents()
	CharacterController.instance:unregisterCallback(CharacterEvent.onRefreshEditHeroSkin, self._refreshNum, self)
	CharacterController.instance:unregisterCallback(CharacterEvent.onReceiveSaveRandomShowboardGroupReply, self._refreshNum, self)
end

function CharacterSwitchPlanHeroItem:_onClick()
	if self._isSelect then
		return
	end

	AudioMgr.instance:trigger(AudioEnum.UI.Store_Good_Click)
	self._view:selectCell(self._index, true)
	CharacterSwitchPlanHeroListModel.instance:setSelectIndex(self._index)

	local skinId

	if self._planGrouMo then
		skinId = self._planGrouMo:getFirstEditorHeroSkin(self._heroId)
	end

	CharacterController.instance:dispatchEvent(CharacterEvent.onSwitchPlanHero, self._heroId, skinId)
end

function CharacterSwitchPlanHeroItem:_editableInitView()
	CharacterSwitchPlanHeroItem.super._editableInitView(self)

	self._goplanhashero = gohelper.findChild(self.viewGO, "#go_hasSelected")
	self._goplanhasskinCount = gohelper.findChild(self.viewGO, "#go_num")
	self._txtplanhasskinCount = gohelper.findChildText(self.viewGO, "#go_num/txt")
end

function CharacterSwitchPlanHeroItem:onUpdateMO(mo)
	CharacterSwitchPlanHeroItem.super.onUpdateMO(self, mo)

	local groupId = CharacterSwitchPlanHeroListModel.instance:getGroupId()

	if groupId then
		self._planGrouMo = CharacterModel.instance:getShowHeroPlanMo(groupId)
	end

	self:_refreshNum()
end

function CharacterSwitchPlanHeroItem:_refreshNum()
	if self._planGrouMo then
		local skinCount = self._planGrouMo:getHeroSkinCount(self._heroId)

		self._txtplanhasskinCount.text = skinCount

		gohelper.setActive(self._goplanhashero, skinCount > 0)
		gohelper.setActive(self._goplanhasskinCount, skinCount > 0)
	end
end

return CharacterSwitchPlanHeroItem
