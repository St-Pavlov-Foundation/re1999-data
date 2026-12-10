-- chunkname: @modules/logic/summon/view/luckybag/SummonLuckyBagSelectView.lua

module("modules.logic.summon.view.luckybag.SummonLuckyBagSelectView", package.seeall)

local SummonLuckyBagSelectView = class("SummonLuckyBagSelectView", BaseView)
local MaxSlotScanCount = 20
local ExSkillFillAmount = {
	0.2,
	0.4,
	0.6,
	0.79,
	1
}
local SlotAnimName = {
	Select = "select",
	Selected = "selected",
	Confirm = "confirm",
	Unselected = "unselected",
	Unselect = "unselect"
}
local ListAnimName = {
	Switch = "switch",
	Select = "select",
	Open = "open"
}
local ViewOpenAnimName = "open"
local ViewCloseAnimName = "close"
local DefaultConfirmAnimDuration = 0.0333

function SummonLuckyBagSelectView:onInitView()
	self._scrollgroup = gohelper.findChildScrollRect(self.viewGO, "#scroll_group")
	self._gogroupItem = gohelper.findChild(self.viewGO, "#scroll_group/Viewport/Content/#go_groupItem")
	self._btnconfirm = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_confirm")
	self._btncancel = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_cancel")
	self._btnnext = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_next")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function SummonLuckyBagSelectView:addEvents()
	self._btnconfirm:AddClickListener(self._btnconfirmOnClick, self)
	self._btncancel:AddClickListener(self._btncancelOnClick, self)
	self._btnnext:AddClickListener(self._btnnextOnClick, self)
end

function SummonLuckyBagSelectView:removeEvents()
	self._btnconfirm:RemoveClickListener()
	self._btncancel:RemoveClickListener()
	self._btnnext:RemoveClickListener()
end

function SummonLuckyBagSelectView:_editableInitView()
	self._slots = self:getUserDataTb_()
	self._items = self:getUserDataTb_()
	self._roleItems = self:getUserDataTb_()
	self._roleItemSeq = 0
	self._isConfirming = false
	self._isWaitingNextSlot = false
	self._gocontent = self._gogroupItem.transform.parent.gameObject
	self._tfcontent = self._gogroupItem.transform.parent
	self._txttitle = gohelper.findChildText(self.viewGO, "Top/#txt_Title")

	if not self._txttitle then
		logError("SummonLuckyBagSelectView 预制体缺少标题节点(Top/#txt_Title), 标题文案不会刷新")
	end

	self._viewanimator = self.viewGO:GetComponent(typeof(UnityEngine.Animator))

	if not self._viewanimator then
		logError("SummonLuckyBagSelectView 预制体根节点缺少 Animator, 打开动画不会播放")
	end

	gohelper.setActive(self._gogroupItem, false)
	self:_initSlots()
end

function SummonLuckyBagSelectView:_initSlots()
	for i = 1, MaxSlotScanCount do
		local path = string.format("Top/#btn_detail%s", i)
		local goslot = gohelper.findChild(self.viewGO, path)

		if not goslot then
			break
		end

		local slot = self:getUserDataTb_()

		slot.go = goslot
		slot.btn = gohelper.findChildButtonWithAudio(self.viewGO, path)
		slot.simageicon = SLFramework.UGUI.SingleImage.GetWithPath(goslot, "node_btn/icon")

		if not slot.simageicon then
			logError(string.format("SummonLuckyBagSelectView 预制体自选位缺少图标节点(node_btn/icon): index=%s", i))
		end

		slot.imagetypeicon = gohelper.findChildImage(goslot, "node_btn/go_icon/#image_icon")
		slot.gounfill = gohelper.findChild(goslot, "node_btn/go_unfill")
		slot.imageiconbg = gohelper.findChildImage(goslot, "node_btn/go_icon")
		slot.animator = goslot:GetComponent(typeof(UnityEngine.Animator))

		if not slot.animator then
			logError(string.format("SummonLuckyBagSelectView 预制体自选位缺少 Animator, 选中动效不会播放: index=%s", i))
		end

		slot.lastSelected = nil
		slot.luckyBagId = false

		slot.btn:AddClickListener(self._btndetailOnClick, self, i)
		table.insert(self._slots, slot)
	end

	self._slotCount = #self._slots
end

function SummonLuckyBagSelectView:_checkSlotCount()
	local listModel = SummonLuckyBagSelectListModel.instance
	local poolId = listModel:getPoolId()
	local bagCount = #(SummonConfig.instance:getSummonLuckyBag(poolId) or {})
	local chooseCount = listModel:getChooseCount()
	local groupCount = #SummonConfig.instance:getLuckyBagGroupIds(poolId)

	if groupCount < chooseCount then
		logError(string.format("SummonLuckyBagSelectView choose count exceeds lucky_bag_heroes group count, extra slots reuse group 1: poolId=%s, chooseCount=%s, groupCount=%s", poolId, chooseCount, groupCount))
	end

	if bagCount < chooseCount then
		logError(string.format("SummonLuckyBagSelectView choose count exceeds lucky bag count in pool, check summon_pool.param: poolId=%s, chooseCount=%s, bagCount=%s", poolId, chooseCount, bagCount))
	end

	if chooseCount > self._slotCount then
		logError(string.format("SummonLuckyBagSelectView prefab slot count not enough, check Top/#btn_detail nodes: poolId=%s, slotCount=%s, chooseCount=%s", poolId, self._slotCount, chooseCount))
	elseif chooseCount < self._slotCount then
		logWarn(string.format("SummonLuckyBagSelectView prefab slot count exceeds choose count, extra slots will not be shown: poolId=%s, slotCount=%s, chooseCount=%s", poolId, self._slotCount, chooseCount))
	end
end

function SummonLuckyBagSelectView:onOpen()
	logNormal("SummonLuckyBagSelectView:onOpen()")

	if not self.viewParam or not self.viewParam.poolId then
		logError("SummonLuckyBagSelectView onOpen error, poolId is nil")
		self:closeThis()

		return
	end

	self:addEventCb(SummonLuckyBagSelectController.instance, SummonEvent.onLuckyBagSelectChanged, self.refreshUI, self)
	self:addEventCb(SummonController.instance, SummonEvent.onLuckyBagChosen, self.onLuckyBagChosen, self)
	NavigateMgr.instance:addEscape(self.viewName, self._btncancelOnClick, self)
	SummonLuckyBagSelectController.instance:onOpenView(self.viewParam.poolId)

	self._isConfirming = false

	self:_cancelDelayNextSlot()
	self:_checkSlotCount()
	self:_resetSlotAnimState()
	self:_resetListAnimState()
	self:refreshUI()
	self:_playOpenAnim()
end

function SummonLuckyBagSelectView:onClose()
	NavigateMgr.instance:removeEscape(self.viewName)
	self:_cancelDelayNextSlot()
	self:_playCloseAnim()
	SummonLuckyBagSelectController.instance:onCloseView()
end

function SummonLuckyBagSelectView:onDestroyView()
	self:_cancelDelayNextSlot()

	for _, slot in ipairs(self._slots or {}) do
		if slot.btn then
			slot.btn:RemoveClickListener()
		end

		if slot.simageicon then
			slot.simageicon:UnLoadImage()
		end
	end

	for _, item in ipairs(self._items or {}) do
		if item.btnclick then
			item.btnclick:RemoveClickListener()
		end

		for _, roleItem in ipairs(item.roleitems) do
			roleItem.simageicon:UnLoadImage()

			if roleItem.longpress then
				roleItem.longpress:RemoveClickListener()
				roleItem.longpress:RemoveLongPressListener()

				roleItem.longpress = nil
			end
		end
	end
end

function SummonLuckyBagSelectView:onLuckyBagChosen()
	self:closeThis()
end

function SummonLuckyBagSelectView:refreshUI()
	self:refreshTitle()
	self:refreshSlots()
	self:refreshList()
	self:refreshButtons()
end

function SummonLuckyBagSelectView:refreshTitle()
	if not self._txttitle then
		return
	end

	local index = SummonLuckyBagSelectListModel.instance:getCurIndex() or 1
	local key = string.format("v4a2_versionsummonfudaichoiceview_txt_title_%s", index)
	local content = luaLang(key)

	if string.nilorempty(content) or content == key then
		content = luaLang("v4a2_versionsummonfudaichoiceview_txt_title_1")
	end

	self._txttitle.text = content
end

function SummonLuckyBagSelectView:_resetSlotAnimState()
	for _, slot in ipairs(self._slots or {}) do
		slot.lastSelected = nil
		slot.confirmed = nil
	end
end

function SummonLuckyBagSelectView:_resetListAnimState()
	self._lastCurIndex = nil

	for _, item in ipairs(self._items or {}) do
		item.lastChosen = nil
	end
end

function SummonLuckyBagSelectView:refreshSlots()
	local listModel = SummonLuckyBagSelectListModel.instance
	local chooseCount = listModel:getChooseCount()
	local curIndex = listModel:getCurIndex()
	local showCount = math.min(chooseCount, self._slotCount or 0)

	for i, slot in ipairs(self._slots) do
		local isShow = i <= showCount

		gohelper.setActive(slot.go, isShow)

		if isShow then
			local isSelected = i == curIndex

			self:_refreshSlotAnim(slot, isSelected)
			self:_refreshSlotIcon(slot, listModel:getChooseId(i))
		else
			slot.lastSelected = nil
			slot.confirmed = nil
		end
	end
end

function SummonLuckyBagSelectView:_refreshSlotAnim(slot, isSelected)
	if slot.confirmed then
		if isSelected then
			return
		end

		slot.confirmed = nil
		slot.lastSelected = false

		self:_playSlotAnim(slot, SlotAnimName.Unselect)

		return
	end

	local lastSelected = slot.lastSelected

	slot.lastSelected = isSelected

	if lastSelected == nil then
		self:_playSlotAnim(slot, isSelected and SlotAnimName.Selected or SlotAnimName.Unselected)

		return
	end

	if lastSelected == isSelected then
		return
	end

	self:_playSlotAnim(slot, isSelected and SlotAnimName.Select or SlotAnimName.Unselect)
end

function SummonLuckyBagSelectView:_playSlotAnim(slot, animName)
	if not slot.animator then
		return
	end

	slot.animator:Play(animName, 0, 0)
end

function SummonLuckyBagSelectView:_playOpenAnim()
	if not self._viewanimator then
		return
	end

	self._viewanimator:Play(ViewOpenAnimName, 0, 0)
end

function SummonLuckyBagSelectView:_playCloseAnim()
	if not self._viewanimator then
		return
	end

	if self._hasCloseAnim == nil then
		self._hasCloseAnim = self._viewanimator:HasState(0, UnityEngine.Animator.StringToHash(ViewCloseAnimName))

		if not self._hasCloseAnim then
			logWarn("SummonLuckyBagSelectView 预制体的 AnimatorController 缺少 close 状态, 关闭动画不会播放")
		end
	end

	if not self._hasCloseAnim then
		return
	end

	self._viewanimator:Play(ViewCloseAnimName, 0, 0)
end

function SummonLuckyBagSelectView:_playConfirmAnim()
	local slot = self._slots[SummonLuckyBagSelectListModel.instance:getCurIndex() or 1]

	if not slot or not slot.go.activeSelf then
		return
	end

	slot.confirmed = true

	self:_playSlotAnim(slot, SlotAnimName.Confirm)
end

function SummonLuckyBagSelectView:_getConfirmAnimDuration()
	if self._confirmAnimDuration then
		return self._confirmAnimDuration
	end

	local duration = DefaultConfirmAnimDuration
	local slot = (self._slots or {})[SummonLuckyBagSelectListModel.instance:getCurIndex() or 1]
	local animator = slot and slot.animator
	local controller = animator and animator.runtimeAnimatorController
	local clips = controller and controller.animationClips

	if clips then
		for i = 0, clips.Length - 1 do
			local clip = clips[i]

			if clip and clip.length > 0 and string.find(clip.name, SlotAnimName.Confirm, 1, true) then
				duration = clip.length

				break
			end
		end
	end

	self._confirmAnimDuration = duration

	return duration
end

function SummonLuckyBagSelectView:_cancelDelayNextSlot()
	TaskDispatcher.cancelTask(self._delayNextSlot, self)

	self._isWaitingNextSlot = false
end

function SummonLuckyBagSelectView:_delayNextSlot()
	self._isWaitingNextSlot = false

	SummonLuckyBagSelectController.instance:nextSlot()
end

function SummonLuckyBagSelectView:_refreshSlotIcon(slot, luckyBagId)
	if slot.luckyBagId == luckyBagId then
		return
	end

	slot.luckyBagId = luckyBagId

	local isUnfilled = not luckyBagId

	gohelper.setActive(slot.gounfill, isUnfilled)

	if slot.imageiconbg then
		slot.imageiconbg.enabled = not isUnfilled
	end

	local luckyBagCo = luckyBagId and SummonConfig.instance:getLuckyBag(SummonLuckyBagSelectListModel.instance:getPoolId(), luckyBagId)

	self:_refreshSlotTypeIcon(slot, luckyBagCo)

	if not slot.simageicon then
		return
	end

	local iconPath = luckyBagCo and ResUrl.getSummonCoverBg(luckyBagCo.icon)

	if not iconPath then
		slot.simageicon:UnLoadImage()

		return
	end

	slot.simageicon:LoadImage(iconPath)
end

function SummonLuckyBagSelectView:_refreshSlotTypeIcon(slot, luckyBagCo)
	self:_setTypeIcon(slot.imagetypeicon, slot, "typeiconName", luckyBagCo and luckyBagCo.survivalIcon)
end

function SummonLuckyBagSelectView:_setTypeIcon(image, owner, cacheField, survivalIcon)
	if not image then
		return
	end

	if string.nilorempty(survivalIcon) then
		gohelper.setActive(image.gameObject, false)

		return
	end

	gohelper.setActive(image.gameObject, true)

	if owner[cacheField] == survivalIcon then
		return
	end

	owner[cacheField] = survivalIcon

	SLFramework.UGUI.SingleImage.Get(image.gameObject):LoadImage(ResUrl.getSummonSurvivalIcon(survivalIcon))
end

function SummonLuckyBagSelectView:refreshList()
	local listModel = SummonLuckyBagSelectListModel.instance
	local curIndex = listModel:getCurIndex()
	local isSwitch = self._lastCurIndex ~= nil and self._lastCurIndex ~= curIndex

	self._lastCurIndex = curIndex

	local moList = listModel:getList()

	for index, mo in ipairs(moList) do
		local item = self._items[index]

		if not item then
			item = self:_createItem(index)
			self._items[index] = item
		end

		self:_refreshItem(item, mo)
		self:_refreshItemAnim(item, isSwitch)
	end

	for index = #moList + 1, #self._items do
		local item = self._items[index]

		gohelper.setActive(item.go, false)

		item.lastChosen = nil
	end

	ZProj.UGUIHelper.RebuildLayout(self._tfcontent)
end

function SummonLuckyBagSelectView:_createItem(index)
	local item = self:getUserDataTb_()

	item.index = index
	item.go = gohelper.clone(self._gogroupItem, self._gocontent, "groupitem" .. tostring(index))

	gohelper.setActive(item.go, true)

	item.btnclick = gohelper.findChildButtonWithAudio(item.go, "#btn_click")
	item.txttype = gohelper.findChildText(item.go, "title/#txt_type")
	item.imagetypeicon = gohelper.findChildImage(item.go, "title/#txt_type/icon")

	if not item.imagetypeicon then
		logError(string.format("SummonLuckyBagSelectView 预制体列表项缺少体系图标节点(title/#txt_type/icon), 流派图标不会显示: itemIndex=%s", index))
	end

	item.typeiconName = nil
	item.animator = item.go:GetComponent(typeof(UnityEngine.Animator))

	if not item.animator then
		logError(string.format("SummonLuckyBagSelectView 预制体列表项缺少 Animator, 列表动画不会播放: itemIndex=%s", index))
	end

	item.lastChosen = nil
	item.gogrid = gohelper.findChild(item.go, "go_grid")
	item.goroleitem = gohelper.findChild(item.go, "go_grid/go_roleitem")
	item.gridlayout = item.gogrid and item.gogrid:GetComponent(typeof(UnityEngine.UI.GridLayoutGroup))

	if not item.gogrid or not item.goroleitem then
		logError(string.format("SummonLuckyBagSelectView 预制体缺少福袋角色节点(go_grid/go_roleitem), 无法显示可选角色范围: itemIndex=%s", index))
	else
		gohelper.setActive(item.goroleitem, false)
	end

	item.roleitems = self:getUserDataTb_()

	if item.btnclick then
		item.btnclick:AddClickListener(self._btnclickOnClick, self, index)
	else
		logError(string.format("SummonLuckyBagSelectView 预制体缺少点击节点(#btn_click), 无法选择金纺团: itemIndex=%s", index))
	end

	return item
end

function SummonLuckyBagSelectView:_refreshItem(item, mo)
	gohelper.setActive(item.go, true)

	item.luckyBagId = mo.id
	item.txttype.text = mo.name

	self:_refreshItemTypeIcon(item, mo)

	item.isChosen = SummonLuckyBagSelectListModel.instance:isChosenInCurSlot(mo.id)

	local heroIds = mo.heroIds or {}

	gohelper.setActive(item.gogrid, #heroIds > 0)
	self:_refreshRoles(item, heroIds)
end

function SummonLuckyBagSelectView:_refreshItemTypeIcon(item, mo)
	self:_setTypeIcon(item.imagetypeicon, item, "typeiconName", mo.survivalIcon)
end

function SummonLuckyBagSelectView:_refreshItemAnim(item, isSwitch)
	local isChosen = item.isChosen
	local lastChosen = item.lastChosen

	item.lastChosen = isChosen

	if lastChosen == nil then
		self:_playItemAnim(item, isChosen and ListAnimName.Select or ListAnimName.Open, isChosen and 1 or 0)

		return
	end

	if isSwitch then
		self:_playItemAnim(item, isChosen and ListAnimName.Select or ListAnimName.Switch, 0)

		return
	end

	if lastChosen == isChosen then
		return
	end

	if isChosen then
		self:_playItemAnim(item, ListAnimName.Select, 0)
	else
		self:_playItemAnim(item, ListAnimName.Open, 1)
	end
end

function SummonLuckyBagSelectView:_playItemAnim(item, animName, normalizedTime)
	if not item.animator then
		return
	end

	item.animator:Play(animName, 0, normalizedTime)
end

function SummonLuckyBagSelectView:_refreshRoles(item, heroIds)
	heroIds = heroIds or {}

	if not item.goroleitem then
		return
	end

	for index, heroId in ipairs(heroIds) do
		local roleItem = item.roleitems[index]

		if not roleItem then
			roleItem = self:_createRoleItem(item, index)
			item.roleitems[index] = roleItem
		end

		self:_refreshRole(roleItem, heroId)
	end

	for index = #heroIds + 1, #item.roleitems do
		gohelper.setActive(item.roleitems[index].go, false)
	end

	self:_checkRoleCapacity(item, #heroIds)
end

function SummonLuckyBagSelectView:_checkRoleCapacity(item, roleCount)
	if roleCount <= 0 or not item.gridlayout then
		return
	end

	if not item.capacity then
		local cellSize = item.gridlayout.cellSize
		local spacing = item.gridlayout.spacing
		local width = recthelper.getWidth(item.gogrid.transform)
		local height = recthelper.getHeight(item.gogrid.transform)
		local columnCount = math.floor((width + spacing.x) / (cellSize.x + spacing.x))
		local rowCount = math.floor((height + spacing.y) / (cellSize.y + spacing.y))

		item.capacity = columnCount * rowCount
	end

	if roleCount > item.capacity then
		logError(string.format("SummonLuckyBagSelectView 福袋可选角色数量超过预制体可显示数量, 请检查 lucky_bag_heroes.heroChoices 配置或 go_grid 尺寸: itemIndex=%s, 角色数=%s, 可显示=%s", tostring(item.index), roleCount, item.capacity))
	end
end

function SummonLuckyBagSelectView:_createRoleItem(item, index)
	local roleItem = self:getUserDataTb_()

	self._roleItemSeq = self._roleItemSeq + 1
	roleItem.seq = self._roleItemSeq
	roleItem.itemIndex = item.index
	self._roleItems[roleItem.seq] = roleItem
	roleItem.go = gohelper.clone(item.goroleitem, item.gogrid, "roleitem" .. tostring(index))

	gohelper.setActive(roleItem.go, true)

	roleItem.simageicon = gohelper.findChildSingleImage(roleItem.go, "heroicon")
	roleItem.imagerare = gohelper.findChildImage(roleItem.go, "rare")
	roleItem.imagecareer = gohelper.findChildImage(roleItem.go, "career")
	roleItem.txtname = gohelper.findChildText(roleItem.go, "name")
	roleItem.goexskill = gohelper.findChild(roleItem.go, "#go_exskill")
	roleItem.imageexskill = gohelper.findChildImage(roleItem.go, "#go_exskill/#image_exskill")

	if not roleItem.goexskill or not roleItem.imageexskill then
		logError(string.format("SummonLuckyBagSelectView 预制体角色卡缺少塑造节点(#go_exskill/#image_exskill), 塑造进度不会显示: itemIndex=%s", tostring(item.index)))
	end

	roleItem.golack = gohelper.findChild(roleItem.go, "#go_lack")
	roleItem.goclick = gohelper.findChild(roleItem.go, "#btn_click")

	local graphics = roleItem.go:GetComponentsInChildren(typeof(UnityEngine.UI.Graphic), true)

	if graphics then
		local iter = graphics:GetEnumerator()

		while iter:MoveNext() do
			iter.Current.raycastTarget = false
		end
	end

	self:_initRoleClick(roleItem)

	return roleItem
end

function SummonLuckyBagSelectView:_initRoleClick(roleItem)
	local goclick = roleItem.goclick

	if not goclick then
		logError(string.format("SummonLuckyBagSelectView 预制体角色卡缺少点击节点(#btn_click), 无法点击/长按角色卡: itemIndex=%s", tostring(roleItem.itemIndex)))

		return
	end

	local graphic = goclick:GetComponent(typeof(UnityEngine.UI.Graphic))

	if graphic then
		graphic.raycastTarget = true
	end

	roleItem.longpress = SLFramework.UGUI.UILongPressListener.Get(goclick)

	roleItem.longpress:SetLongPressTime({
		0.5,
		99999
	})
	roleItem.longpress:AddClickListener(self._btnRoleOnClick, self, roleItem.seq)
	roleItem.longpress:AddLongPressListener(self._btnRoleOnLongPress, self, roleItem.seq)
end

function SummonLuckyBagSelectView:_refreshRole(roleItem, heroId)
	local heroCo = HeroConfig.instance:getHeroCO(heroId)

	if not heroCo then
		logError("SummonLuckyBagSelectView role config not found, heroId = " .. tostring(heroId))
		gohelper.setActive(roleItem.go, false)

		return
	end

	gohelper.setActive(roleItem.go, true)

	roleItem.heroId = heroId

	local skinCo = SkinConfig.instance:getSkinCo(heroCo.skinId)
	local iconPath = skinCo and ResUrl.getRoomHeadIcon(skinCo.headIcon)

	if iconPath and roleItem.loadedIcon ~= iconPath then
		roleItem.loadedIcon = iconPath

		roleItem.simageicon:LoadImage(iconPath)
	end

	UISpriteSetMgr.instance:setCommonSprite(roleItem.imagecareer, "lssx_" .. heroCo.career)
	UISpriteSetMgr.instance:setCommonSprite(roleItem.imagerare, "bgequip" .. tostring(CharacterEnum.Color[heroCo.rare]))

	roleItem.txtname.text = heroCo.name

	local heroMo = HeroModel.instance:getByHeroId(heroId)

	self:_refreshRoleExSkill(roleItem, heroMo)
	gohelper.setActive(roleItem.golack, heroMo == nil)
end

function SummonLuckyBagSelectView:_refreshRoleExSkill(roleItem, heroMo)
	local isShow = heroMo ~= nil and not heroMo:isNoShowExSkill()
	local exSkillLevel = HeroModel.instance:getHeroSkillCount(roleItem.heroId, true) or 0

	if not roleItem.goexskill or not roleItem.imageexskill then
		return
	end

	gohelper.setActive(roleItem.goexskill, isShow)

	if not isShow then
		return
	end

	if exSkillLevel <= 0 then
		roleItem.imageexskill.fillAmount = 0
	else
		roleItem.imageexskill.fillAmount = ExSkillFillAmount[exSkillLevel] or 1
	end
end

function SummonLuckyBagSelectView:refreshButtons()
	local listModel = SummonLuckyBagSelectListModel.instance
	local curChosen = listModel:getChooseId() ~= nil
	local otherEmptyCount = listModel:getOtherEmptyCount()
	local isShowNext = otherEmptyCount > 0

	gohelper.setActive(self._btnnext.gameObject, isShowNext)
	ZProj.UGUIHelper.SetGrayscale(self._btnnext.gameObject, not curChosen)
	gohelper.setActive(self._btnconfirm.gameObject, not isShowNext)
	ZProj.UGUIHelper.SetGrayscale(self._btnconfirm.gameObject, not curChosen)
end

function SummonLuckyBagSelectView:_btnclickOnClick(index)
	local item = self._items[index]

	if not item or not item.luckyBagId then
		return
	end

	SummonLuckyBagSelectController.instance:chooseLuckyBag(item.luckyBagId)
	self:_playConfirmAnim()
end

function SummonLuckyBagSelectView:_btnRoleOnClick(seq)
	local roleItem = self._roleItems[seq]

	if not roleItem then
		return
	end

	self:_btnclickOnClick(roleItem.itemIndex)
end

function SummonLuckyBagSelectView:_btnRoleOnLongPress(seq)
	local roleItem = self._roleItems[seq]

	if not roleItem or not roleItem.heroId then
		return
	end

	ViewMgr.instance:openView(ViewName.SummonHeroDetailView, {
		heroId = roleItem.heroId
	})
end

function SummonLuckyBagSelectView:_btnconfirmOnClick()
	local listModel = SummonLuckyBagSelectListModel.instance

	if not listModel:isFull() then
		GameFacade.showToast(ToastEnum.SummonLuckyBagNotAllChosen)

		return
	end

	if self._isConfirming then
		return
	end

	self._isConfirming = true

	self:_playConfirmAnim()

	local poolId = listModel:getPoolId()
	local firstName = SummonConfig.instance:getLuckyBagDisplayName(poolId, listModel:getChooseId(1))
	local secondName = SummonConfig.instance:getLuckyBagDisplayName(poolId, listModel:getChooseId(2))

	GameFacade.showMessageBox(MessageBoxIdDefine.SummonLuckyBagSelectConfirm, MsgBoxEnum.BoxType.Yes_No, self._onConfirmYes, self._onConfirmNo, nil, self, self, nil, firstName, secondName)
end

function SummonLuckyBagSelectView:_onConfirmYes()
	self._isConfirming = false

	self:_playConfirmAnim()
	SummonLuckyBagSelectController.instance:trySendChoose()
end

function SummonLuckyBagSelectView:_onConfirmNo()
	self._isConfirming = false
end

function SummonLuckyBagSelectView:_btncancelOnClick()
	self:closeThis()
end

function SummonLuckyBagSelectView:_btnnextOnClick()
	local listModel = SummonLuckyBagSelectListModel.instance

	if not listModel:getChooseId() then
		GameFacade.showToast(ToastEnum.SummonLuckyBagNotAllChosen)

		return
	end

	if self._isWaitingNextSlot then
		return
	end

	self:_playConfirmAnim()

	self._isWaitingNextSlot = true

	TaskDispatcher.runDelay(self._delayNextSlot, self, self:_getConfirmAnimDuration())
end

function SummonLuckyBagSelectView:_btndetailOnClick(index)
	SummonLuckyBagSelectController.instance:selectSlot(index)
end

return SummonLuckyBagSelectView
