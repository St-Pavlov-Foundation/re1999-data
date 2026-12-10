-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterLevelUpgradeView.lua

module("modules.logic.tac.tac.view.outer.TacOuterLevelUpgradeView", package.seeall)

local TacOuterLevelUpgradeView = class("TacOuterLevelUpgradeView", BaseView)

function TacOuterLevelUpgradeView:onInitView()
	self._btnclose = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_close")
	self._simageBadge = gohelper.findChildSingleImage(self.viewGO, "badge/#simage_Badge")
	self._txtName = gohelper.findChildText(self.viewGO, "badge/Name/#txt_Name")
	self._goRewardContent = gohelper.findChild(self.viewGO, "reward/#go_RewardContent")
	self._goRewardItem = gohelper.findChild(self.viewGO, "reward/#go_RewardContent/#go_RewardItem")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function TacOuterLevelUpgradeView:addEvents()
	self._btnclose:AddClickListener(self._btncloseOnClick, self)
end

function TacOuterLevelUpgradeView:removeEvents()
	self._btnclose:RemoveClickListener()
end

function TacOuterLevelUpgradeView:_btncloseOnClick()
	local isLeaveGame = TacOuterModel.instance:getResultLevelUpLeaveGame()

	if isLeaveGame then
		TacController.instance:exitGame()
	else
		self:closeThis()
	end

	TacOuterModel.instance:setResultLevelUpLeaveGame(false)
end

function TacOuterLevelUpgradeView:_editableInitView()
	self.rewardItems = self:getUserDataTb_()

	gohelper.setActive(self._goRewardItem, false)
end

function TacOuterLevelUpgradeView:onUpdateParam()
	return
end

function TacOuterLevelUpgradeView:onOpen()
	local levelInfo = TacOuterModel.instance:getLevelInfo()

	self.level = self.viewParam and self.viewParam.level or levelInfo.level

	self:refreshUI()
end

function TacOuterLevelUpgradeView:refreshUI()
	self.levelTaskCo = TacOuterConfig.instance:getLevelTaskCoByLevel(self.level)

	local levelConfig = TacOuterConfig.instance:getPlayLevelConfig(self.level)

	self._simageBadge:LoadImage(ResUrl.getTacSingleBg(self.levelTaskCo.icon))

	self._txtName.text = levelConfig.name

	self:refreshRewards()
end

function TacOuterLevelUpgradeView:refreshRewards()
	local rewards = DungeonConfig.instance:getRewardItems(tonumber(self.levelTaskCo.bonus)) or {}

	for index, rewardData in ipairs(rewards) do
		local rewardItem = self.rewardItems[index]

		if not rewardItem then
			rewardItem = {
				go = gohelper.cloneInPlace(self._goRewardItem, "rewardItem_" .. index)
			}
			rewardItem.goReceive = gohelper.findChild(rewardItem.go, "go_receive")
			rewardItem.itemPos = gohelper.findChild(rewardItem.go, "go_itemPos")
			rewardItem.icon = IconMgr.instance:getCommonPropItemIcon(rewardItem.itemPos)
			self.rewardItems[index] = rewardItem
		end

		rewardItem.icon:setMOValue(rewardData[1], rewardData[2], rewardData[3], nil, true)
		rewardItem.icon:setHideLvAndBreakFlag(true)
		rewardItem.icon:hideEquipLvAndBreak(true)
		rewardItem.icon:setCountFontSize(51)
		gohelper.setActive(rewardItem.go, true)
		gohelper.setActive(rewardItem.goReceive, true)
	end

	for index = #rewards + 1, #self.rewardItems do
		gohelper.setActive(self.rewardItems[index].go, false)
	end
end

function TacOuterLevelUpgradeView:onClose()
	return
end

function TacOuterLevelUpgradeView:onDestroyView()
	self._simageBadge:UnLoadImage()
end

return TacOuterLevelUpgradeView
