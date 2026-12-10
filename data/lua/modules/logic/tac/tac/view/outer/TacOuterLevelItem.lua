-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterLevelItem.lua

module("modules.logic.tac.tac.view.outer.TacOuterLevelItem", package.seeall)

local TacOuterLevelItem = class("TacOuterLevelItem", LuaCompBase)

function TacOuterLevelItem:init(go)
	self.go = go
	self._goUnlock = gohelper.findChild(go, "root/#go_Unlock")
	self._goLock = gohelper.findChild(go, "root/#go_Lock")
	self._txtUnlock = gohelper.findChildText(go, "root/#go_Lock/#txt_Unlock")
	self._txtName = gohelper.findChildText(go, "root/Name/#txt_Name")
	self._simageBadgeU = gohelper.findChildSingleImage(go, "root/#go_Unlock/#simage_BadgeU")
	self._simageBadgeL = gohelper.findChildSingleImage(go, "root/#go_Lock/#simage_BadgeL")
	self._imagelevel = gohelper.findChildImage(go, "root/#go_Unlock/#image_level")
	self._imagelevelLock = gohelper.findChildImage(go, "root/#go_Lock/#image_levelLock")
	self._goReward = gohelper.findChild(go, "#go_Reward")
	self._goRewardItem = gohelper.findChild(go, "#go_Reward/Content/#go_RewardItem")
	self._btnClick = gohelper.findButtonWithAudio(go)
	self.rewardItems = {}

	gohelper.setActive(self._goRewardItem, false)
end

function TacOuterLevelItem:addEventListeners()
	self._btnClick:AddClickListener(self._onClick, self)
end

function TacOuterLevelItem:removeEventListeners()
	self._btnClick:RemoveClickListener()
end

function TacOuterLevelItem:_onClick()
	return
end

function TacOuterLevelItem:refreshUI(taskMo)
	self.taskMo = taskMo

	local listenerParamData = string.splitToNumber(self.taskMo.config.listenerParam, "#")

	self.level = listenerParamData[2]

	local levelInfo = TacOuterModel.instance:getLevelInfo()
	local curLevel = levelInfo.level or 1
	local levelConfigs = TacOuterConfig.instance:getPlayLevelCoList()
	local maxLevel = levelConfigs[#levelConfigs].id
	local levelConfig = TacOuterConfig.instance:getPlayLevelConfig(self.level)

	self.unlock = curLevel >= self.level

	gohelper.setActive(self._goUnlock, self.unlock)
	gohelper.setActive(self._goLock, not self.unlock)

	if self.level == levelInfo.level + 1 then
		local maxExp = TacOuterModel.instance:getCurFullExp(levelInfo.level)
		local curExp = Mathf.Min(TacOuterModel.instance:getCurExp(), maxExp)

		self._txtUnlock.text = GameUtil.getSubPlaceholderLuaLangTwoParam(luaLang("tac_levelitem_curlock"), curExp, maxExp)
	else
		self._txtUnlock.text = luaLang("tac_levelitem_lock")
	end

	self._txtName.text = levelConfig.name

	self._simageBadgeU:LoadImage(ResUrl.getTacSingleBg(self.taskMo.config.icon))
	self._simageBadgeL:LoadImage(ResUrl.getTacSingleBg(self.taskMo.config.icon))
	UISpriteSetMgr.instance:setTacIconSprite(self._imagelevel, "tac_result_level_" .. self.level)
	UISpriteSetMgr.instance:setTacIconSprite(self._imagelevelLock, "tac_result_level_" .. self.level)
	self:refreshRewards()
end

function TacOuterLevelItem:refreshRewards()
	local rewards = DungeonConfig.instance:getRewardItems(tonumber(self.taskMo.config.bonus)) or {}
	local isHasGet = TacOuterTaskModel.instance:isTaskFinished(self.taskMo)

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
		gohelper.setActive(rewardItem.goReceive, isHasGet)
	end

	for index = #rewards + 1, #self.rewardItems do
		gohelper.setActive(self.rewardItems[index].go, false)
	end

	gohelper.setActive(self._goReward, #rewards > 0)
end

function TacOuterLevelItem:onDestroy()
	self._simageBadgeU:UnLoadImage()
	self._simageBadgeL:UnLoadImage()
end

return TacOuterLevelItem
