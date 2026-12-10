-- chunkname: @modules/logic/gm/model/GMPostProcessModel.lua

module("modules.logic.gm.model.GMPostProcessModel", package.seeall)

local GMPostProcessModel = class("GMPostProcessModel", MixScrollModel)

GMPostProcessModel.RowHeight = 65
GMPostProcessModel.CellExtra = 0
GMPostProcessModel.Target = {
	Unit = 1,
	UI = 2
}
GMPostProcessModel.TargetName = {
	"Unit 相机 PPVolume",
	"UI 相机 PPUIVolume"
}
GMPostProcessModel.CamTarget = {
	UI = 3,
	Unit = 2,
	Main = 1
}
GMPostProcessModel.Groups = {
	{
		cameraSwitch = true,
		name = "相机数据 - Custom Camera Data",
		channel = "camera",
		items = {
			{
				val = "usePostProcess",
				name = "使用后处理 usePostProcess",
				type = "bool"
			},
			{
				val = "usePreProcess",
				name = "使用前处理 usePreProcess",
				type = "bool"
			},
			{
				val = "useInstanced",
				name = "drawInstanced",
				type = "bool"
			},
			{
				val = "useMirrorEffect",
				name = "镜面倒影",
				type = "bool"
			},
			{
				val = "useProbe",
				name = "UseProbe",
				type = "bool"
			},
			{
				val = "useLightmap",
				name = "使用LightMap",
				type = "bool"
			},
			{
				val = "useLightData",
				name = "PerObject灯光数据",
				type = "bool"
			},
			{
				val = "needLights",
				name = "使用灯光",
				type = "bool"
			},
			{
				val = "useRoleMask",
				name = "使用角色RT",
				type = "bool"
			},
			{
				val = "isUICamera",
				name = "是UI相机",
				type = "bool"
			},
			{
				val = "useEffectRTMask",
				name = "特效遮罩",
				type = "bool"
			},
			{
				val = "offScreenCamera",
				name = "离屏相机",
				type = "bool"
			},
			{
				val = "disableTransparentBackToFrontSort",
				name = "关闭透明物体排序",
				type = "bool"
			},
			{
				name = "渲染缩放 renderScale",
				min = 0.1,
				type = "float",
				val = "renderScale",
				max = 2
			},
			{
				val = "renderShadow",
				name = "渲染阴影 renderShadow",
				type = "bool"
			},
			{
				name = "景深Mask层 dofMaskRenderingLayer",
				min = 0,
				type = "int",
				val = "dofMaskRenderingLayer",
				max = 255
			}
		}
	},
	{
		name = "通用 - Common",
		items = {
			{
				val = "refresh",
				name = "动画驱动时刷新 refresh",
				fieldOnly = true,
				type = "bool"
			},
			{
				name = "同步间隔 syncMulti",
				min = 1,
				fieldOnly = true,
				type = "int",
				val = "syncMulti",
				max = 60
			}
		}
	},
	{
		effect = "LocalMaskEffect",
		name = "热扭曲 - Heat Distortion",
		items = {
			{
				name = "热扭曲强度",
				min = 0,
				type = "float",
				val = "localDistortStrength",
				max = 5
			}
		}
	},
	{
		effect = "ColorCorrection",
		name = "颜色校正 - Color Correction",
		items = {
			{
				name = "饱和度 saturation",
				min = 0,
				type = "float",
				val = "saturation",
				max = 1
			},
			{
				name = "对比度 contrast",
				min = 0,
				type = "float",
				val = "contrast",
				max = 1
			},
			{
				val = "mulColor",
				name = "颜色叠加 mulColor",
				type = "Color"
			},
			{
				val = "keepColor",
				name = "保留的颜色 keepColor",
				type = "Color"
			},
			{
				name = "保留强度 keepPow",
				min = 0,
				type = "int",
				val = "keepPow",
				max = 500
			},
			{
				val = "inverse",
				name = "颜色反相 inverse",
				type = "bool"
			},
			{
				name = "画面压暗强度",
				min = 0,
				type = "float",
				val = "uberBrightnessFactor",
				max = 1
			},
			{
				name = "画面压暗阈值",
				min = 0,
				type = "float",
				val = "uberBrightnessIntensity",
				max = 1
			}
		}
	},
	{
		effect = "RGBSplitRadialBlur",
		name = "颜色分离 / 径向模糊 - Rgb Split / Radial Blur",
		items = {
			{
				val = "rgbSplitCenter",
				name = "中心（与径向模糊共用）",
				type = "Vector2"
			},
			{
				val = "dynamicBlurRange",
				name = "动态模糊范围",
				type = "Vector2"
			},
			{
				name = "采样占比",
				min = 0,
				type = "float",
				val = "blurSamplePercent",
				max = 1
			},
			{
				name = "径向模糊采样次数",
				min = 1,
				type = "int",
				val = "radialBlurLevel",
				max = 32
			},
			{
				name = "rgb分离强度",
				min = 0,
				type = "float",
				val = "rgbSplitStrength",
				max = 0.2
			},
			{
				name = "分离权重",
				min = 0,
				type = "float",
				val = "splitPercent",
				max = 1
			},
			{
				name = "分离权重2",
				min = 0,
				type = "float",
				val = "splitPercent2",
				max = 1
			},
			{
				val = "isDynamicBlur",
				name = "动态模糊",
				type = "bool"
			},
			{
				val = "isDistortion",
				name = "开启畸变",
				type = "bool"
			},
			{
				name = "畸变范围",
				min = 0,
				type = "float",
				val = "distortionRange",
				max = 1
			},
			{
				val = "isLocalRGBSplit",
				name = "局部颜色分离",
				type = "bool"
			},
			{
				val = "isLocalRadialBlur",
				name = "局部径向模糊",
				type = "bool"
			}
		}
	},
	{
		effect = "DepthOfField",
		name = "景深 - Depth Of Field",
		items = {
			{
				name = "景深强度",
				min = 0,
				type = "float",
				val = "dofFactor",
				max = 1
			},
			{
				name = "景深位置",
				min = 0,
				type = "float",
				val = "dofDistance",
				max = 1
			},
			{
				name = "景深范围_近",
				min = 0,
				type = "float",
				val = "dofNearBlur",
				max = 5
			},
			{
				name = "景深范围_远",
				min = 0,
				type = "float",
				val = "dofFarBlur",
				max = 5
			},
			{
				name = "景深范围",
				min = 1,
				type = "float",
				val = "dofLength",
				max = 100
			}
		}
	},
	{
		effect = "VortexEffect",
		name = "旋涡 - Vortex",
		items = {
			{
				name = "旋涡角度",
				min = 0,
				type = "float",
				val = "vortexAngle",
				max = 720
			},
			{
				name = "旋涡幅度",
				min = 0,
				type = "float",
				val = "vortexRange",
				max = 1
			},
			{
				val = "vortexCenter",
				name = "旋涡中心",
				type = "Vector2"
			}
		}
	},
	{
		effect = "SceOldMovies",
		name = "旧电影 - Sce Old Movies",
		items = {
			{
				val = "colorSceOldMoviesActive",
				name = "旧电影效果",
				type = "bool"
			},
			{
				val = "sceOldMoviesColor",
				name = "旧电影颜色",
				type = "Color"
			},
			{
				val = "sceOldMoviesDir",
				name = "线条方向",
				type = "bool"
			}
		}
	},
	{
		effect = "Flicker",
		name = "黑白闪 - Flicker",
		items = {
			{
				name = "噪波类型 -1关 0无 1纵 2横 3极坐标",
				min = -1,
				type = "int",
				val = "flickerType",
				max = 3
			},
			{
				val = "flickerInsideCol",
				name = "内颜色",
				type = "Color"
			},
			{
				val = "flickerOutsideCol",
				name = "外颜色",
				type = "Color"
			},
			{
				val = "isDisplayScene",
				name = "显示场景",
				type = "bool"
			},
			{
				name = "阈值",
				min = -0.5,
				type = "float",
				val = "flickerLumiance",
				max = 1.5
			},
			{
				name = "噪波混合度",
				min = -1,
				type = "float",
				val = "flickerDissolve",
				max = 1
			},
			{
				val = "flickerCenter",
				name = "中心点坐标",
				type = "Vector2"
			}
		}
	},
	{
		effect = "LocalMaskEffect",
		name = "局部边界色 - Edge Color",
		items = {
			{
				val = "emissionEdgeColor",
				name = "边界高光颜色",
				type = "Color"
			},
			{
				val = "shadowEdgeColor",
				name = "边界阴影颜色",
				type = "Color"
			}
		}
	},
	{
		effect = "LocalBloom",
		name = "Bloom - Local Bloom",
		items = {
			{
				name = "PostRT缩放次幂",
				min = 0,
				type = "int",
				val = "postLocalMaskTexDownTimes",
				max = 3
			},
			{
				name = "PreRT缩放次幂",
				min = 0,
				type = "int",
				val = "preLocalMaskTexDownTimes",
				max = 3
			},
			{
				val = "localBloomActive",
				name = "局部Bloom开关",
				type = "bool"
			},
			{
				name = "局部Bloom强度",
				min = 0,
				type = "float",
				val = "localBloomFactor",
				max = 1
			},
			{
				val = "localBloomColor",
				name = "局部Bloom颜色",
				type = "Color"
			},
			{
				name = "全局bloom强度",
				min = 0,
				type = "float",
				val = "bloomIntensity",
				max = 40
			},
			{
				name = "全局bloom阈值",
				min = 0,
				type = "float",
				val = "bloomThreshold",
				max = 4
			},
			{
				name = "全局bloom扩散",
				min = 0,
				type = "float",
				val = "bloomDiffusion",
				max = 10
			},
			{
				name = "bloom rt缩放幂次",
				min = 0,
				type = "int",
				val = "bloomRTDownTimes",
				max = 3
			},
			{
				name = "bloom占比",
				min = 0,
				type = "float",
				val = "bloomPercent",
				max = 1
			}
		}
	},
	{
		effect = "VolumeLight",
		name = "体积光 - Volume Light",
		items = {
			{
				name = "体积光强度",
				min = 0,
				type = "float",
				val = "lightIntencity",
				max = 10
			},
			{
				name = "体积光方向x",
				min = -1,
				type = "float",
				val = "lightx",
				max = 1
			},
			{
				name = "体积光方向y",
				min = -1,
				type = "float",
				val = "lighty",
				max = 1
			}
		}
	},
	{
		effect = "CustomMaterialPass",
		name = "自定义材质 - Custom Material",
		items = {
			{
				val = "customPassActive",
				name = "开启渲染",
				type = "bool"
			},
			{
				name = "材质球ID",
				min = -1,
				type = "int",
				val = "customPassIndex",
				max = 64
			}
		}
	},
	{
		name = "隐身 - Character Invisible",
		items = {
			{
				val = "characterInvisibleActive",
				name = "隐身",
				type = "bool"
			}
		}
	}
}
GMPostProcessModel.Expanded = {}
GMPostProcessModel.ResetValues = {
	flickerDissolve = -0.1,
	splitPercent2 = 0,
	keepPow = 200,
	isDisplayScene = false,
	customPassIndex = -1,
	sceOldMoviesDir = false,
	inverse = false,
	saturation = 0.5,
	radialBlurLevel = 1,
	localDistortStrength = 0.1,
	isDistortion = false,
	flickerType = -1,
	isLocalRGBSplit = false,
	isDynamicBlur = false,
	blurSamplePercent = 0.5,
	uberBrightnessIntensity = 1,
	vortexAngle = 0,
	distortionRange = 0,
	flickerLumiance = 0.15,
	rgbSplitStrength = 0,
	localBloomFactor = 1,
	vortexRange = 0,
	uberBrightnessFactor = 1,
	dofFactor = 0,
	isLocalRadialBlur = false,
	customPassActive = false,
	splitPercent = 0,
	contrast = 0.5,
	mulColor = Color.New(1, 1, 1, 1),
	keepColor = Color.New(0, 0, 0, 1),
	rgbSplitCenter = Vector2.New(0.5, 0.5),
	vortexCenter = Vector2.New(0.5, 0.5),
	emissionEdgeColor = Color.New(0, 0, 0, 0),
	shadowEdgeColor = Color.New(0, 0, 0, 0),
	flickerInsideCol = Color.New(0, 0, 0, 1),
	flickerOutsideCol = Color.New(1, 1, 1, 1),
	flickerCenter = Vector2.New(0.5, 0.5),
	dynamicBlurRange = Vector2.New(1, 0)
}

function GMPostProcessModel:onInit()
	self._target = GMPostProcessModel.Target.Unit
	self._camTarget = GMPostProcessModel.CamTarget.Unit

	self:_rebuild()
end

function GMPostProcessModel:getTarget()
	return self._target
end

function GMPostProcessModel:isUITarget()
	return self._target == GMPostProcessModel.Target.UI
end

function GMPostProcessModel:setTarget(target)
	self._target = target
	self._camTarget = self:isUITarget() and GMPostProcessModel.CamTarget.UI or GMPostProcessModel.CamTarget.Unit

	self:syncFromVolume()
	self:_rebuild()
end

function GMPostProcessModel:reload()
	self:syncFromVolume()
	self:_rebuild()
end

function GMPostProcessModel:syncFromVolume()
	local wrap = self:getWrap()

	if gohelper.isNil(wrap) then
		return
	end

	for _, group in ipairs(GMPostProcessModel.Groups) do
		if group.channel ~= "camera" then
			for _, item in ipairs(group.items) do
				if not item.fieldOnly then
					local key = string.upper(string.sub(item.val, 1, 1)) .. string.sub(item.val, 2)
					local ok, value = pcall(function()
						return wrap[key]
					end)

					if ok and value ~= nil then
						wrap[item.val] = value
					end
				end
			end
		end
	end
end

function GMPostProcessModel:getWrap()
	if self:isUITarget() then
		return PostProcessingMgr.instance:getUIPPVolumeWrap()
	end

	return PostProcessingMgr.instance:getUnitPPVolumeWrap()
end

function GMPostProcessModel:getCamTarget()
	return self._camTarget
end

function GMPostProcessModel:setCamTarget(camTarget)
	self._camTarget = camTarget
end

function GMPostProcessModel:getCamData()
	local camTarget = self._camTarget

	if camTarget == GMPostProcessModel.CamTarget.Main then
		return PostProcessingMgr.instance:getMainCamData()
	elseif camTarget == GMPostProcessModel.CamTarget.UI then
		return PostProcessingMgr.instance:getUICamData()
	end

	return PostProcessingMgr.instance:getUnitCamData()
end

function GMPostProcessModel:isExpanded(groupIndex)
	return GMPostProcessModel.Expanded[groupIndex] == true
end

function GMPostProcessModel:toggleGroup(groupIndex)
	GMPostProcessModel.Expanded[groupIndex] = not self:isExpanded(groupIndex)

	self:_rebuild()
end

function GMPostProcessModel:resetParams()
	local wrap = self:getWrap()

	if gohelper.isNil(wrap) then
		return
	end

	for val, value in pairs(GMPostProcessModel.ResetValues) do
		wrap[val] = value
	end

	wrap.refresh = true

	if wrap.UpdateImmediately then
		wrap:UpdateImmediately()
	end

	self:reload()
end

function GMPostProcessModel:_hasEffect(effectName)
	if string.nilorempty(effectName) then
		return true
	end

	local wrap = self:getWrap()

	if gohelper.isNil(wrap) then
		return true
	end

	local volume = wrap.PPVolume

	if gohelper.isNil(volume) then
		return true
	end

	local profile = volume.sharedProfile

	if not profile then
		return true
	end

	local ok, has = pcall(function()
		local effectType = GMPostProcessModel._getEffectType(effectName)

		if not effectType then
			return true
		end

		return profile:Has(effectType)
	end)

	if not ok then
		return true
	end

	return has
end

GMPostProcessModel._typeCache = {}

function GMPostProcessModel._getEffectType(effectName)
	local typeName = "UrpCustom." .. effectName

	if GMPostProcessModel._typeCache[typeName] ~= nil then
		return GMPostProcessModel._typeCache[typeName] or nil
	end

	local ok, effectType = pcall(function()
		return System.Type.GetType(typeName)
	end)

	effectType = ok and effectType or false
	GMPostProcessModel._typeCache[typeName] = effectType

	if effectType == false then
		return nil
	end

	return effectType
end

function GMPostProcessModel:_rebuild()
	local list = {}

	table.insert(list, {
		isTopBar = true
	})

	for i, group in ipairs(GMPostProcessModel.Groups) do
		if group.channel == "camera" or self:_hasEffect(group.effect) then
			table.insert(list, {
				groupIndex = i,
				group = group,
				items = group.items,
				cameraSwitch = group.cameraSwitch
			})
		end
	end

	self._list = list

	self:onModelUpdate()
end

function GMPostProcessModel:getInfoList(scrollGO)
	local mixCellInfos = {}

	for i, mo in ipairs(self._list or {}) do
		local height

		if mo.isTopBar then
			height = GMPostProcessModel.RowHeight
		else
			local expanded = self:isExpanded(mo.groupIndex)
			local count = expanded and #mo.items or 0
			local switchRow = expanded and mo.cameraSwitch and 1 or 0

			height = (count + switchRow + 1) * GMPostProcessModel.RowHeight + GMPostProcessModel.CellExtra
		end

		local mixCellInfo = SLFramework.UGUI.MixCellInfo.New(i, height, height)

		table.insert(mixCellInfos, mixCellInfo)
	end

	return mixCellInfos
end

GMPostProcessModel.instance = GMPostProcessModel.New()

GMPostProcessModel.instance:onInit()

return GMPostProcessModel
