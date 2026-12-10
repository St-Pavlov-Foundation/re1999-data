-- chunkname: @modules/logic/tac/battle/system/TacResMgr.lua

module("modules.logic.tac.battle.system.TacResMgr", package.seeall)

local TacResMgr = class("TacResMgr", QComponent)
local ActorPrefabPath = "modules/tac/scenes/actor/prefab/actor.prefab"
local ActorControllerPathFormat = "modules/tac/scenes/actor/units/%s/anim/animator.controller"
local SharedUIActorControllerPathFormat = "modules/tac/ui/actor/units/%s/scene_anim/animator.controller"
local SharedUIActorResources = {
	v4a2_670417_wpyy = true,
	v4a2_670418_zcahz = true,
	v4a2_670416_tpds = true
}
local UIActorPrefabPath = "modules/tac/ui/actor/prefab/actor.prefab"
local GpuActorPrefabPath = "modules/tac/scenes/actor/prefab/actor_gpu.prefab"
local GpuActorUnitPathFormat = "modules/tac/scenes/actor/units/%s/%s"
local SharedUIGpuActorUnitPathFormat = "modules/tac/ui/actor/units/%s/%s"
local GpuActorMaterialPath = "gpu/material.mat"
local GpuActorMeshPath = "gpu/quad.asset"
local GpuActorIconPath = "sprite/idle.asset"
local GpuAnimFps = 30
local GpuAnimActorAsset = require("modules.logic.tac.pve.asset.TacGpuAnimActorAsset")
local GpuAnimDisabledResources = {}
local gpuAnimEnabled = true

function TacResMgr.setGpuAnimEnabled(enabled)
	gpuAnimEnabled = enabled
end

function TacResMgr.isGpuAnimEnabled()
	return gpuAnimEnabled
end

function TacResMgr:onInitData()
	self._scenePrefabPath = "modules/tac/scenes/map/scene.prefab"
	self._gpuAnimEnabled = gpuAnimEnabled
	self._chessIconSprites = {}
	self._chessResCaches = {}
	self._cuePrefabs = {}
	self._projectilePrefabs = {}
	self.resLoader = nil
end

function TacResMgr:onRelease()
	self:_clearChessResCaches()

	self._chessIconSprites = nil
	self._chessResCaches = nil
	self._cuePrefabs = nil
	self._projectilePrefabs = nil

	if self.resLoader then
		self.resLoader:dispose()

		self.resLoader = nil
	end
end

function TacResMgr:_clearChessResCaches()
	if self._chessResCaches then
		for _, chessRes in pairs(self._chessResCaches) do
			if chessRes.vfxMaterial then
				UnityEngine.Object.Destroy(chessRes.vfxMaterial)

				chessRes.vfxMaterial = nil
			end
		end

		tabletool.clear(self._chessResCaches)
	end
end

function TacResMgr:getActorControllerPath(actorRes)
	local pathFormat = SharedUIActorResources[actorRes] and SharedUIActorControllerPathFormat or ActorControllerPathFormat

	return string.format(pathFormat, actorRes)
end

function TacResMgr:_isGpuAnimResource(actorRes)
	return self._gpuAnimEnabled and GpuAnimActorAsset[actorRes] == true and not GpuAnimDisabledResources[actorRes]
end

function TacResMgr:_getGpuActorAssetPath(actorRes, assetPath)
	local pathFormat = SharedUIActorResources[actorRes] and SharedUIGpuActorUnitPathFormat or GpuActorUnitPathFormat

	return string.format(pathFormat, actorRes, assetPath)
end

function TacResMgr:getResPaths(includeUIActors)
	local paths = {
		self._scenePrefabPath,
		ActorPrefabPath
	}

	if includeUIActors then
		table.insert(paths, UIActorPrefabPath)
	end

	local actorResources = {}
	local hasGpuActor = false

	for _, config in ipairs(TacBattleConfig.instance:getUnitConfigList()) do
		if not actorResources[config.res] then
			actorResources[config.res] = true

			if self:_isGpuAnimResource(config.res) then
				if not hasGpuActor then
					hasGpuActor = true

					table.insert(paths, GpuActorPrefabPath)
				end

				table.insert(paths, self:_getGpuActorAssetPath(config.res, GpuActorMaterialPath))
				table.insert(paths, self:_getGpuActorAssetPath(config.res, GpuActorMeshPath))
				table.insert(paths, self:_getGpuActorAssetPath(config.res, GpuActorIconPath))
			else
				table.insert(paths, self:getActorControllerPath(config.res))
			end

			if includeUIActors then
				table.insert(paths, string.format(TacEnum.ActorAnimatorPath, config.res))
			end
		end
	end

	local projectilePaths = {}

	for _, config in pairs(TacProjectileAsset) do
		local path = config.resPath

		if not projectilePaths[path] then
			projectilePaths[path] = true

			table.insert(paths, path)
		end
	end

	local cuePaths = {}

	for _, config in pairs(TacCueAsset) do
		local path = config.resPath

		if not cuePaths[path] then
			cuePaths[path] = true

			table.insert(paths, path)
		end
	end

	return paths
end

function TacResMgr:setResLoader(resLoader)
	self:_clearChessResCaches()

	if self.resLoader and self.resLoader ~= resLoader then
		self.resLoader:dispose()
	end

	self.resLoader = resLoader
	self._chessIconSprites = {}
	self._chessResCaches = {}
	self._cuePrefabs = {}
	self._projectilePrefabs = {}

	TacBattleConfig.instance:preloadBattleAssets()
end

function TacResMgr:getCuePrefabByPath(resPath)
	local prefab = self._cuePrefabs[resPath]

	if not prefab then
		prefab = self.resLoader:getAssetItem(resPath):GetResource()
		self._cuePrefabs[resPath] = prefab
	end

	return prefab
end

function TacResMgr:getCuePrefab(cueType)
	return self:getCuePrefabByPath(TacCueAsset[cueType].resPath)
end

function TacResMgr:getScenePrefab()
	return self.resLoader:getAssetItem(self._scenePrefabPath):GetResource()
end

function TacResMgr:isGpuAnimChess(chessType)
	local config = TacBattleConfig.instance:getUnitConfig(chessType)

	return self:_isGpuAnimResource(config.res)
end

function TacResMgr:getChessRes(chessType)
	local config = TacBattleConfig.instance:getUnitConfig(chessType)
	local chessRes = self._chessResCaches[config.res]

	if chessRes then
		return chessRes
	end

	chessRes = {}

	if self:_isGpuAnimResource(config.res) then
		chessRes.prefab = self.resLoader:getAssetItem(GpuActorPrefabPath):GetResource()

		self:_initGpuAnimRes(chessRes, config)
	else
		chessRes.prefab = self.resLoader:getAssetItem(ActorPrefabPath):GetResource()
		chessRes.controller = self.resLoader:getAssetItem(self:getActorControllerPath(config.res)):GetResource()
	end

	self._chessResCaches[config.res] = chessRes

	return chessRes
end

function TacResMgr:_initGpuAnimRes(chessRes, config)
	local actorRes = config.res
	local material = self.resLoader:getAssetItem(self:_getGpuActorAssetPath(actorRes, GpuActorMaterialPath)):GetResource()

	chessRes.material = material

	if TacEnum.EnableActorStarVfx then
		chessRes.vfxMaterial = self:_createGpuVfxMaterial(material, config)
	end

	chessRes.mesh = self.resLoader:getAssetItem(self:_getGpuActorAssetPath(actorRes, GpuActorMeshPath)):GetResource()
	chessRes.idleRect = material:GetVector("_IdleRect")
	chessRes.actions = {}
	chessRes.durations = {}

	for _, animState in pairs(TacBattleAssetEnum.AnimState) do
		local data = material:GetVector("_AnimAction_" .. animState)

		if data.y > 0 then
			chessRes.actions[animState] = {
				start = data.x,
				count = data.y,
				loop = data.z > 0.5
			}
			chessRes.durations[animState] = data.y / GpuAnimFps
		else
			chessRes.durations[animState] = 0
		end
	end
end

function TacResMgr:_createGpuVfxMaterial(material, config)
	local vfxMaterial = UnityEngine.Material.New(material)

	vfxMaterial:EnableKeyword("ENABLE_VFX_MAP")
	vfxMaterial:SetFloat("__enable_vfx_map", 1)
	vfxMaterial:SetVector("_MaskOffset", Vector4.New(config.offsetX or 0, config.offsetY or 0, 0, 0))

	return vfxMaterial
end

function TacResMgr:getChessPrefab(chessType)
	return self:getChessRes(chessType).prefab
end

function TacResMgr:getChessAnimatorController(chessType)
	return self:getChessRes(chessType).controller
end

function TacResMgr:getChessIconSprite(chessType)
	local config = TacBattleConfig.instance:getUnitConfig(chessType)
	local sprite = self._chessIconSprites[config.res]

	if sprite then
		return sprite
	end

	if self:_isGpuAnimResource(config.res) then
		sprite = self.resLoader:getAssetItem(self:_getGpuActorAssetPath(config.res, GpuActorIconPath)):GetResource()
		self._chessIconSprites[config.res] = sprite

		return sprite
	end

	local clips = self:getChessAnimatorController(chessType).animationClips
	local clip = clips[0]

	for index = 0, clips.Length - 1 do
		if clips[index].name == TacBattleAssetEnum.AnimState.Idle then
			clip = clips[index]

			break
		end
	end

	local sampleGo = UnityEngine.GameObject.New("TacChessIconSample")

	gohelper.setActive(sampleGo, false)

	local renderer = gohelper.onceAddComponent(sampleGo, typeof(UnityEngine.SpriteRenderer))

	gohelper.onceAddComponent(sampleGo, typeof(UnityEngine.Animator))
	clip:SampleAnimation(sampleGo, 0)

	sprite = renderer.sprite
	self._chessIconSprites[config.res] = sprite

	gohelper.destroy(sampleGo)

	return sprite
end

function TacResMgr:getProjectilePrefab(projectileType)
	local prefab = self._projectilePrefabs[projectileType]

	if not prefab then
		local config = TacProjectileAsset[projectileType]

		prefab = self.resLoader:getAssetItem(config.resPath):GetResource()
		self._projectilePrefabs[projectileType] = prefab
	end

	return prefab
end

return TacResMgr
