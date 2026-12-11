-- chunkname: @modules/logic/player/view/PlayerBgComp.lua

module("modules.logic.player.view.PlayerBgComp", package.seeall)

local PlayerBgComp = class("PlayerBgComp", LuaCompBase)

function PlayerBgComp:init(go)
	self.go = go
	self._gobg = gohelper.findChild(go, "#go_bg")
	self._gospine = gohelper.findChild(go, "#go_spine")
	self._gospine2 = gohelper.findChild(go, "dynamiccontainer/#go_spine")
	self._black = gohelper.findChild(go, "#go_black")
	self._uiSpine = GuiSpine.Create(self._gospine, true)
	self._uiSpine2 = GuiModelAgent.Create(self._gospine2, true)
	self._bgLoader = PrefabInstantiate.Create(self._gobg)
	self._bgLoadedCb = nil
	self._bgLoadedTarget = nil
end

function PlayerBgComp:showBg(bgCo)
	self._bgCo = bgCo

	self:_loadSpine()

	local prePath = self._bgLoader:getPath()
	local nowPath = string.format("ui/viewres/player/bg/%s.prefab", bgCo.bgEffect)

	if bgCo.item == 0 then
		local skinId = self:_getVertinSkinId()
		local skinCo = lua_playerinfo.configDict[skinId]

		if skinCo and not string.nilorempty(skinCo.splashRes) then
			nowPath = string.format("ui/viewres/player/bg/%s.prefab", skinCo.splashRes)
		end
	end

	if prePath ~= nowPath then
		self._bgLoader:dispose()
		self._bgLoader:startLoad(nowPath, self._onBgLoadFinish, self)
	else
		self:_notifyBgLoaded()
	end

	gohelper.setActive(self._black, bgCo.item ~= 0)
end

function PlayerBgComp:setPlayerInfo(otherPlayerInfo, heroCover)
	self._otherPlayerInfo = otherPlayerInfo
	self._otherPlayerHeroCover = heroCover
end

function PlayerBgComp:setPreviewVertinSkinId(skinId)
	self._previewSkinId = skinId
end

function PlayerBgComp:setBgLoadedCallback(cb, target)
	self._bgLoadedCb = cb
	self._bgLoadedTarget = target
end

function PlayerBgComp:_onBgLoadFinish()
	self:_notifyBgLoaded()
end

function PlayerBgComp:_notifyBgLoaded()
	if not self._bgLoadedCb or not self._bgLoader then
		return
	end

	local instGO = self._bgLoader:getInstGO()

	if gohelper.isNil(instGO) then
		return
	end

	self._bgLoadedCb(self._bgLoadedTarget, instGO, self)
end

function PlayerBgComp:_getVertinSkinId()
	local otherInfo = self._otherPlayerInfo

	if otherInfo then
		local itemId = otherInfo.vertinSkinId

		if itemId and itemId ~= 0 then
			local styleCo = PlayerModel.instance:getVertinSkinStyleCoByItemId(itemId)

			if styleCo then
				return styleCo.id
			end
		end

		return PlayerModel.instance:getDefaultVertinSkinId()
	end

	return self._previewSkinId or PlayerModel.instance:getVertinSkinId()
end

function PlayerBgComp:_loadSpine()
	gohelper.setActive(self._gospine, self._bgCo.item == 0)
	gohelper.setActive(self._gospine2, self._bgCo.item ~= 0)

	if self._bgCo.item == 0 then
		local skinId = self:_getVertinSkinId()
		local skinCo = lua_playerinfo.configDict[skinId]
		local resPath

		if skinCo and not string.nilorempty(skinCo.heroineRes) then
			local arr = string.split(skinCo.heroineRes, "/")

			if arr[1] and arr[2] then
				resPath = ResUrl.getRolesCgStory(arr[2], arr[1])
			end
		end

		if not resPath then
			local spineName = CommonConfig.instance:getConstStr(ConstEnum.PlayerViewSpine)

			resPath = ResUrl.getRolesCgStory(spineName)
		end

		if self._uiSpine:getResPath() ~= resPath then
			self._uiSpine:setResPath(resPath, self._onSpineLoaded, self)
		end

		self:_applyVertinSkinOffset()
	else
		local skinCo

		if self._otherPlayerHeroCover then
			local arr = string.splitToNumber(self._otherPlayerHeroCover, "#")
			local heroId, skinId = arr[1], arr[2]

			skinCo = lua_skin.configDict[skinId]

			if not skinCo then
				local heroCo = lua_character.configDict[heroId]

				heroCo = heroCo or lua_character.configDict[3028]
				skinCo = lua_skin[heroCo.skinId]
			end
		else
			local heroId, skinId = CharacterSwitchListModel.instance:getMainHero()
			local hero = HeroModel.instance:getByHeroId(heroId)

			skinCo = SkinConfig.instance:getSkinCo(skinId or hero and hero.skin)
		end

		if skinCo == self._nowSkinCo then
			return
		end

		self._nowSkinCo = skinCo

		self._uiSpine2:setResPath(skinCo, self._onSpineLoaded2, self)

		local offsets = SkinConfig.instance:getSkinOffset(skinCo.characterViewOffset)

		recthelper.setAnchor(self._gospine2.transform, tonumber(offsets[1]), tonumber(offsets[2]))
		transformhelper.setLocalScale(self._gospine2.transform, tonumber(offsets[3]), tonumber(offsets[3]), tonumber(offsets[3]))
	end
end

function PlayerBgComp:_onSpineLoaded()
	self._uiSpine:changeLookDir(SpineLookDir.Left)
	self:_applyVertinSkinOffset()

	local info = self._otherPlayerInfo or PlayerModel.instance:getPlayinfo()
	local eyeEpisodeId = CommonConfig.instance:getConstNum(ConstEnum.PlayerViewEyeEpisodeId)
	local openEye = eyeEpisodeId == info.lastEpisodeId or DungeonConfig.instance:isPreEpisodeList(eyeEpisodeId, info.lastEpisodeId)

	if openEye then
		self._uiSpine:SetAnimation(BaseSpine.FaceTrackIndex, "b_idle", true, 0)
	else
		self._uiSpine:SetAnimation(BaseSpine.FaceTrackIndex, "b_idle_1", true, 0)
	end
end

function PlayerBgComp:_applyVertinSkinOffset()
	local skinId = self:_getVertinSkinId()
	local skinCo = lua_playerinfo.configDict[skinId]

	if not skinCo then
		return
	end

	local pos = string.splitToNumber(skinCo.pos or "", "#")
	local size = string.splitToNumber(skinCo.size or "", "#")
	local spineTrans = self._gospine.transform

	for i = 0, spineTrans.childCount - 1 do
		local child = spineTrans:GetChild(i)

		if pos[1] and pos[2] and pos[3] then
			transformhelper.setLocalPos(child, pos[1], pos[2], pos[3])
		end

		if size[1] and size[2] then
			transformhelper.setLocalScale(child, size[1], size[2], child.localScale.z)
		end
	end
end

function PlayerBgComp:_onSpineLoaded2()
	self._uiSpine2:setModelVisible(true)
end

function PlayerBgComp:onDestroy()
	if self._uiSpine then
		gohelper.destroy(self._gospine)

		self._gospine = nil
		self._uiSpine = nil
	end

	if self._bgLoader then
		self._bgLoader:dispose()

		self._bgLoader = nil
	end
end

return PlayerBgComp
