-- chunkname: @modules/logic/versionactivity4_2/nationalgift/view/V4a2_NationalGiftFullBonusItem.lua

module("modules.logic.versionactivity4_2.nationalgift.view.V4a2_NationalGiftFullBonusItem", package.seeall)

local V4a2_NationalGiftFullBonusItem = class("V4a2_NationalGiftFullBonusItem", NationalGiftFullBonusItem)

function V4a2_NationalGiftFullBonusItem:_initItem()
	self._rewardItems = {}

	local rewards = string.split(self._config.bonus, "|")

	for index, reward in ipairs(rewards) do
		if not self._rewardItems[index] then
			local item = self:_createRewardItem(index)

			if not item then
				break
			end

			self._rewardItems[index] = item
		end

		self:_refreshRewardItem(self._rewardItems[index], string.splitToNumber(reward, "#"))
	end

	if self._btnClick then
		self._btnClick:AddClickListener(self._btnClickOnClick, self)
	end
end

function V4a2_NationalGiftFullBonusItem:_createRewardItem(index)
	local go = self["_goreward" .. index]

	if not go then
		return
	end

	local item = {}

	item.go = go
	item.imgquality = gohelper.findChildImage(go, "image_rewardbg")
	item.simageitem = gohelper.findChildSingleImage(go, "simage_reward")
	item.txtnum = gohelper.findChildText(go, "txt_num") or gohelper.findChildText(go, "namebg/txt_num")
	item.txtname = gohelper.findChildText(go, "namebg/txt_rewardname")
	item.btnclick = gohelper.findChildButtonWithAudio(go, "click")

	if item.btnclick then
		item.btnclick:AddClickListener(self._onItemClick, self, index)
	end

	return item
end

function V4a2_NationalGiftFullBonusItem:_refreshRewardItem(item, rewards)
	local co, icon = ItemModel.instance:getItemConfigAndIcon(rewards[1], rewards[2])

	if co then
		if item.imgquality then
			UISpriteSetMgr.instance:setNationalGiftSprite(item.imgquality, "bg_pinjidi_" .. tostring(co.rare), true)
		end

		if item.simageitem and not string.nilorempty(icon) then
			item.simageitem:LoadImage(icon)
		end

		if item.txtname then
			item.txtname.text = co.name
		end
	end

	if item.txtnum then
		item.txtnum.text = luaLang("multiple") .. rewards[3]
	end
end

function V4a2_NationalGiftFullBonusItem:destroy()
	if self._rewardItems then
		for _, item in pairs(self._rewardItems) do
			if item.btnclick then
				item.btnclick:RemoveClickListener()
			end

			if item.simageitem then
				item.simageitem:UnLoadImage()
			end
		end

		self._rewardItems = nil
	end

	if self._btnClick then
		self._btnClick:RemoveClickListener()
	end
end

return V4a2_NationalGiftFullBonusItem
