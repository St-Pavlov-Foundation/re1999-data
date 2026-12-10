-- chunkname: @modules/logic/versionactivity4_2/aisling/view/AislingStartView.lua

module("modules.logic.versionactivity4_2.aisling.view.AislingStartView", package.seeall)

local AislingStartView = class("AislingStartView", BaseView)
local scrollEnableMin = 3

function AislingStartView:onInitView()
	self._btnclose = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_close")
	self._goItem = gohelper.findChild(self.viewGO, "Root/Scroll View/Viewport/Content/#go_Item")
	self._txtDescr = gohelper.findChildText(self.viewGO, "Root/Scroll View/Viewport/Content/#go_Item/#txt_Descr")
	self._txtEnemy = gohelper.findChildText(self.viewGO, "Root/Scroll View/Viewport/Content/#go_Item/#txt_Descr/#txt_Enemy")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function AislingStartView:addEvents()
	self._btnclose:AddClickListener(self._btncloseOnClick, self)
end

function AislingStartView:removeEvents()
	self._btnclose:RemoveClickListener()
end

function AislingStartView:_btncloseOnClick()
	self:closeThis()
end

function AislingStartView:_editableInitView()
	self._goContent = gohelper.findChild(self.viewGO, "Root/Scroll View/Viewport/Content")
	self._goViewport = gohelper.findChild(self.viewGO, "Root/Scroll View/Viewport")
	self._scrollRect = gohelper.findChildComponent(self.viewGO, "Root/Scroll View", gohelper.Type_ScrollRect)
	self._itemList = {}

	if self._goItem then
		gohelper.setActive(self._goItem, false)
	else
		logError("[AislingStartView] 幽灵item模板缺失, 请检查 Content/#go_Item")
	end
end

function AislingStartView:_getEpisodeId()
	local episodeId = self.viewParam and self.viewParam.episodeId

	if episodeId then
		return episodeId
	end

	local gameMo = AislingModel.instance:getGameMo()

	return gameMo and gameMo:getEpisodeId() or nil
end

function AislingStartView:_getGhostCos(episodeId)
	local ghostCoList = {}
	local levelCo = episodeId and AislingConfig.instance:getLevelCoByEpisodeId(episodeId) or nil
	local mapCo = levelCo and AislingConfig.instance:getMapCo(levelCo.mapId) or nil

	if not mapCo then
		return ghostCoList
	end

	local ghostIdDict = {}

	for _, spawn in ipairs(AislingHelper.parseEnemyData(mapCo.enemyData)) do
		local ghostId = spawn.ghostId

		if ghostId and not ghostIdDict[ghostId] then
			ghostIdDict[ghostId] = true

			local ghostCo = AislingConfig.instance:getGhostCo(ghostId)

			if ghostCo then
				table.insert(ghostCoList, ghostCo)
			else
				logError(string.format("[AislingStartView] 幽灵配置缺失, ghostId:%s", tostring(ghostId)))
			end
		end
	end

	return ghostCoList
end

function AislingStartView:_refreshGhostInfo()
	self:_clearItems()

	local episodeId = self:_getEpisodeId()

	if not episodeId then
		logError("[AislingStartView] 缺少episodeId, 无法显示本关幽灵信息")

		return
	end

	for _, ghostCo in ipairs(self:_getGhostCos(episodeId)) do
		self:_addGhostItem(ghostCo)
	end

	if self._scrollRect then
		self._scrollRect.vertical = #self._itemList > scrollEnableMin
		self._scrollRect.verticalNormalizedPosition = 1
	end

	self:_refreshContentAlign()
end

function AislingStartView:_refreshContentAlign()
	if not self._scrollRect or self._scrollRect.vertical then
		return
	end

	if not self._goContent or not self._goViewport then
		logError("[AislingStartView] 滑动框节点缺失, 无法调整内容居中")

		return
	end

	local offset = 0

	if #self._itemList < scrollEnableMin then
		ZProj.UGUIHelper.RebuildLayout(self._goContent.transform)

		local idleHeight = recthelper.getHeight(self._goViewport.transform) - recthelper.getHeight(self._goContent.transform)

		offset = idleHeight > 0 and idleHeight / 2 or 0
	end

	self._goContent.transform.anchoredPosition = Vector2(0, -offset)
end

function AislingStartView:_addGhostItem(ghostCo)
	if not self._goItem or not self._goContent then
		return
	end

	local go = gohelper.clone(self._goItem, self._goContent, string.format("ghostItem_%d", #self._itemList + 1))
	local txtDescr = gohelper.findChildText(go, "#txt_Descr")
	local txtEnemy = gohelper.findChildText(go, "#txt_Descr/#txt_Enemy")

	if txtEnemy then
		txtEnemy.text = ghostCo.name or ""
	end

	if txtDescr then
		txtDescr.text = ghostCo.desc or ""
	end

	self:_setGhostIcon(go, ghostCo)
	gohelper.setActive(go, true)
	table.insert(self._itemList, go)
end

function AislingStartView:_setGhostIcon(go, ghostCo)
	local imageIcon = gohelper.findChildImage(go, AislingEnum.GhostItemIconPath)

	if not imageIcon then
		logError("[AislingStartView] 幽灵图节点缺失, 请检查 " .. AislingEnum.GhostItemIconPath)

		return
	end

	local icon = ghostCo and tonumber(ghostCo.icon)

	if not icon then
		logError(string.format("[AislingStartView] 幽灵配置缺少icon, ghostId:%s", tostring(ghostCo and ghostCo.id)))

		return
	end

	UISpriteSetMgr.instance:setV4a2AislingSprite(imageIcon, string.format(AislingEnum.GhostIconNameFormat, icon))
end

function AislingStartView:_clearItems()
	for _, go in ipairs(self._itemList) do
		gohelper.destroy(go)
	end

	self._itemList = {}
end

function AislingStartView:onUpdateParam()
	self:_refreshGhostInfo()
end

function AislingStartView:onOpen()
	AudioMgr.instance:trigger(AudioEnum4_2.Aisling.play_ui_molu_jlbn_open)
	self:_refreshGhostInfo()
end

function AislingStartView:onOpenFinish()
	AislingController.instance:onStartViewPrepared()
end

function AislingStartView:onClose()
	return
end

function AislingStartView:onDestroyView()
	self:_clearItems()
end

return AislingStartView
