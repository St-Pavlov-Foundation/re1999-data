-- chunkname: @modules/logic/tac/battle/system/TacMapMgr.lua

module("modules.logic.tac.battle.system.TacMapMgr", package.seeall)

local TacMapMgr = class("TacMapMgr", QComponent)

function TacMapMgr:onInitData()
	self.referenceWorldWidth = 100
	self.referenceWidth = 2592
	self.referenceHeight = 1080
	self.pixelToWorldScale = self.referenceWorldWidth / self.referenceWidth
	self.mapCenter = Vector3.New(0, 0, 0)
	self.gridMinX, self.gridMaxX = -60, 60
	self.gridMinZ, self.gridMaxZ = -36, 24
	self.spawnMinX, self.spawnMaxX = -36, 36
	self.spawnMinZ, self.spawnMaxZ = -14, 10
	self._gizmoGridSize = 5
	self._gizmoGridLineWidth = 3
	self.isPreview = false
	self._mapTransitionTweenId = nil
	self._mapTransitionProgress = 0
end

function TacMapMgr:onInitialize()
	self.sceneRoot = UnityEngine.GameObject.New("TacMap")

	local sceneRoot = CameraMgr.instance:getSceneRoot()

	gohelper.addChild(sceneRoot, self.sceneRoot)
	transformhelper.setPos(self.sceneRoot.transform, 0, 0, 0)

	local scenePrefab = self.world.resMgr:getScenePrefab()

	self.sceneGo = gohelper.clone(scenePrefab, self.sceneRoot, "scene")

	local mapGo = gohelper.findChild(self.sceneGo, "Map")

	self.sceneAnimator = mapGo:GetComponent(typeof(UnityEngine.Animator))
	self.sceneAnimator.enabled = false
	self._sceneAnimatorPlayer = SLFramework.AnimatorPlayer.Get(mapGo)
	self._rotTransform = gohelper.findChild(mapGo, "map/rot").transform
	self._mapLayers = {
		{
			offsetSpeed = 0.01,
			path = "map/v4a2_tac_04_a"
		},
		{
			offsetSpeed = 0.005,
			path = "map/v4a2_tac_04_b"
		},
		{
			offsetSpeed = 0.02,
			path = "map/v4a2_tac_04_d"
		}
	}

	for _, layer in ipairs(self._mapLayers) do
		layer.material = gohelper.findChild(mapGo, layer.path):GetComponent(typeof(UnityEngine.Renderer)).material
		layer.textureST = layer.material:GetVector("_MainTex_ST")
	end

	self.gridBackgroundGo = gohelper.findChild(self.sceneGo, "Map/grid/v4a2_tac_03_a")
	self.gridGo = gohelper.findChild(self.sceneGo, "Map/grid/grid_1")

	gohelper.setActive(self.gridGo, false)

	self.previewGridGo = gohelper.findChild(self.sceneGo, "Map/grid/grid_2")

	gohelper.setActive(self.previewGridGo, false)

	self.actorGo = gohelper.create3d(self.sceneRoot, "Actor")

	transformhelper.setLocalPos(self.actorGo.transform, 0, 0, 0)
end

function TacMapMgr:onRegister()
	self:addEventCb(self.world, TacBattleEvent.OnBattlePrepare_TacBattle, self._onBattlePrepare, self)
end

function TacMapMgr:onEnable()
	self:refreshBoundaryEdges()

	if SLFramework.FrameworkSettings.IsEditor then
		self:_initMapGizmos()
	end
end

function TacMapMgr:onUnregister()
	self:stopMapTransition()

	if self._clearMapGizmos then
		self._clearMapGizmos:Call()

		self._clearMapGizmos = nil
	end
end

function TacMapMgr:onRelease()
	self._sceneAnimatorPlayer:Stop()

	self._sceneAnimatorPlayer = nil

	for _, layer in ipairs(self._mapLayers) do
		UnityEngine.Object.Destroy(layer.material)
	end

	self._mapLayers = nil
	self._rotTransform = nil
	self.boundaryEdges = nil

	if self.sceneRoot then
		gohelper.destroy(self.sceneRoot)

		self.sceneRoot = nil
		self.sceneGo = nil
		self.sceneAnimator = nil
		self.actorGo = nil
		self.gridBackgroundGo = nil
		self.gridGo = nil
		self.previewGridGo = nil
	end
end

function TacMapMgr:setGridVisible(visible)
	gohelper.setActive(self.gridGo, visible)
end

function TacMapMgr:playMapTransition()
	self:stopMapTransition()

	self._mapTransitionProgress = 0
	self._mapTransitionTweenId = ZProj.TweenHelper.DOTweenFloat(0, 1, 3.32, self._onMapTransitionUpdate, self._onMapTransitionComplete, self, nil, EaseType.Linear)
end

function TacMapMgr:_onMapTransitionUpdate(progress)
	local delta = progress - self._mapTransitionProgress

	self._rotTransform:Rotate(0, 0, delta * 60)

	self._mapTransitionProgress = progress

	for _, layer in ipairs(self._mapLayers) do
		local textureST = layer.textureST

		textureST.z = textureST.z + delta * layer.offsetSpeed

		layer.material:SetVector("_MainTex_ST", textureST)
	end
end

function TacMapMgr:_onMapTransitionComplete()
	self._mapTransitionTweenId = nil

	self:_onMapTransitionUpdate(1)
	self:playMapTransition()
end

function TacMapMgr:stopMapTransition()
	if self._mapTransitionTweenId then
		ZProj.TweenHelper.KillById(self._mapTransitionTweenId, false)

		self._mapTransitionTweenId = nil
	end
end

function TacMapMgr:setSceneAnimation(animName)
	self._sceneAnimatorPlayer:Stop()

	self.sceneAnimator.enabled = true

	self.sceneAnimator:Play(animName, 0, 0)
	self.sceneAnimator:Update(0)

	self.sceneAnimator.enabled = false
end

function TacMapMgr:setPreview(isPreview, refreshAnimation, playAnimation, hidePreviousGrid)
	self.isPreview = isPreview

	if playAnimation then
		gohelper.setActive(self.gridGo, not isPreview or not hidePreviousGrid)
		gohelper.setActive(self.previewGridGo, isPreview or not hidePreviousGrid)

		local animName

		if hidePreviousGrid then
			animName = isPreview and "open_grid_2" or "open_grid_1"
		else
			animName = isPreview and "switch_grid_2" or "switch_grid_1"
		end

		self._sceneAnimatorPlayer:Play(animName, self._onPreviewAnimationFinish, self)
	else
		self:_onPreviewAnimationFinish()
	end

	if refreshAnimation and not playAnimation then
		self:setSceneAnimation(isPreview and "grid_2" or "grid_1")
	end
end

function TacMapMgr:_onPreviewAnimationFinish()
	gohelper.setActive(self.gridGo, not self.isPreview)
	gohelper.setActive(self.previewGridGo, self.isPreview)
end

function TacMapMgr:_onBattlePrepare()
	self:refreshBoundaryEdges()
	gohelper.setActive(self.previewGridGo, false)
end

function TacMapMgr:refreshBoundaryEdges()
	self.boundaryEdges = {}

	local colliders = gohelper.findChild(self.sceneGo, "Colliders"):GetComponentsInChildren(typeof(UnityEngine.BoxCollider))

	for index = 0, colliders.Length - 1 do
		local collider = colliders[index]

		if collider.enabled and not collider.isTrigger then
			local center, size = collider.center, collider.size
			local transform = collider.transform
			local left = transform:TransformPoint(center.x - size.x * 0.5, center.y, center.z + size.z * 0.5)
			local right = transform:TransformPoint(center.x + size.x * 0.5, center.y, center.z + size.z * 0.5)
			local dx, dz = right.x - left.x, right.z - left.z
			local length = math.sqrt(dx * dx + dz * dz)

			table.insert(self.boundaryEdges, {
				startX = left.x,
				startZ = left.z,
				endX = right.x,
				endZ = right.z,
				normalX = -dz / length,
				normalZ = dx / length,
				segmentX = dx,
				segmentZ = dz,
				minX = math.min(left.x, right.x),
				maxX = math.max(left.x, right.x),
				minZ = math.min(left.z, right.z),
				maxZ = math.max(left.z, right.z)
			})
		end
	end
end

function TacMapMgr:_initMapGizmos()
	require("tolua.reflection")
	tolua.loadassembly("Tac.Editor")

	local projection = self.world.projection
	local gridSize = self._gizmoGridSize
	local minColumn, maxColumn = math.ceil(self.gridMinX / gridSize), math.floor(self.gridMaxX / gridSize)
	local minRow, maxRow = math.ceil(self.gridMinZ / gridSize), math.floor(self.gridMaxZ / gridSize)
	local vectorType = typeof(Vector3)
	local gridLines = System.Array.CreateInstance(vectorType, (maxColumn - minColumn + maxRow - minRow + 2) * 2)
	local pointIndex = 0

	for column = minColumn, maxColumn do
		local x = column * gridSize

		gridLines[pointIndex] = Vector3.New(projection:projectPosition(x, 0, self.gridMinZ))
		gridLines[pointIndex + 1] = Vector3.New(projection:projectPosition(x, 0, self.gridMaxZ))
		pointIndex = pointIndex + 2
	end

	for row = minRow, maxRow do
		local z = row * gridSize

		gridLines[pointIndex] = Vector3.New(projection:projectPosition(self.gridMinX, 0, z))
		gridLines[pointIndex + 1] = Vector3.New(projection:projectPosition(self.gridMaxX, 0, z))
		pointIndex = pointIndex + 2
	end

	local gizmosType = tolua.findtype("ZProjEditor.TacMapGizmos")
	local setMap = tolua.getmethod(gizmosType, "setMap", typeof(UnityEngine.Transform), vectorType:MakeArrayType(), tolua.findtype("System.Single"))

	setMap:Call(self.sceneRoot.transform, gridLines, self._gizmoGridLineWidth)

	self._clearMapGizmos = tolua.getmethod(gizmosType, "clearMap")
end

return TacMapMgr
