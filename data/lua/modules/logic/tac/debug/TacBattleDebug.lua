-- chunkname: @modules/logic/tac/debug/TacBattleDebug.lua

module("modules.logic.tac.debug.TacBattleDebug", package.seeall)

local TacBattleDebug = class("TacBattleDebug")
local enabled = false
local selected = setmetatable({}, {
	__mode = "v"
})
local selectedUid, revision = nil, 0
local objectIds = setmetatable({}, {
	__mode = "k"
})
local nextObjectId = 0
local arrayMeta = {
	__jsonArray = true
}

local function array()
	return setmetatable({}, arrayMeta)
end

local function isEditor()
	return SLFramework and SLFramework.FrameworkSettings and SLFramework.FrameworkSettings.IsEditor == true
end

local function objectKey(object)
	if not objectIds[object] then
		nextObjectId = nextObjectId + 1
		objectIds[object] = nextObjectId
	end

	return tostring(objectIds[object])
end

local function quote(value)
	return "\"" .. tostring(value):gsub("[%z\x01-\x1F\\\"]", function(char)
		if char == "\\" then
			return "\\\\"
		end

		if char == "\"" then
			return "\\\""
		end

		return string.format("\\u%04x", string.byte(char))
	end) .. "\""
end

local function json(value)
	local kind = type(value)

	if kind == "nil" then
		return "null"
	end

	if kind == "boolean" then
		return value and "true" or "false"
	end

	if kind == "number" then
		if value ~= value or value == math.huge or value == -math.huge then
			return "null"
		end

		return string.format("%.17g", value)
	end

	if kind == "string" then
		return quote(value)
	end

	local parts = {}

	if getmetatable(value) == arrayMeta then
		for i, item in ipairs(value) do
			parts[i] = json(item)
		end

		return "[" .. table.concat(parts, ",") .. "]"
	end

	local keys = {}

	for key in pairs(value) do
		table.insert(keys, key)
	end

	table.sort(keys)

	for _, key in ipairs(keys) do
		table.insert(parts, quote(key) .. ":" .. json(value[key]))
	end

	return "{" .. table.concat(parts, ",") .. "}"
end

local function empty(state, message)
	return {
		version = 1,
		revision = revision,
		state = state,
		message = message,
		attributes = array(),
		sources = array(),
		pending = array()
	}
end

local function clear()
	selected.world, selected.actor, selectedUid = nil
end

function TacBattleDebug.setEnabled(value)
	enabled = value == true and isEditor()

	if not enabled then
		clear()
	end
end

function TacBattleDebug.select(world, actor)
	if not enabled or not isEditor() or not world or not actor or not actor.data then
		return
	end

	selected.world, selected.actor, selectedUid = world, actor, actor.data.uid
	revision = revision + 1
end

local function named(config, fallback)
	local name = config and config.name

	return name and tostring(name):match("^%s*(.-)%s*$") ~= "" and tostring(name):match("^%s*(.-)%s*$") or fallback
end

local function bridgeOwners(world)
	local owners, kinds = {}, {}

	for _, owner in ipairs(world.techMgr and world.techMgr.techDataList or {}) do
		kinds[owner] = "科技"
	end

	for _, owner in ipairs(world.encounter and world.encounter.encounterInfos or {}) do
		kinds[owner] = "事件"
	end

	for owner, source in pairs(world.behaviorMgr and world.behaviorMgr._sources or {}) do
		local config = owner.config
		local info = {
			kind = kinds[owner] or "外部增益",
			id = config and config.id,
			name = named(config, "来源未记录"),
			key = objectKey(owner)
		}

		for _, bridge in ipairs(source.bridgeDataList or {}) do
			owners[bridge] = info
		end
	end

	for _, bridge in ipairs(world.talentSystem and world.talentSystem.bridgeDataList or {}) do
		owners[bridge] = {
			kind = "天赋",
			name = "兵种天赋",
			id = bridge.chessType,
			key = objectKey(bridge)
		}
	end

	return owners
end

local function assetId(asset, prefix)
	local name = type(asset) == "table" and asset.__cname

	return name and tonumber(name:match("^" .. prefix .. "_(%d+)$")) or nil
end

local function effectSources(world, actor, snapshot, owners)
	local byModifier, byHandle, assetIds = {}, {}, {}

	for bridge, application in pairs(actor.bridge and actor.bridge._applications or {}) do
		for _, handle in ipairs(application.effectHandles or {}) do
			byHandle[handle] = owners[bridge]
		end
	end

	for id, asset in pairs(TacBattleConfig.instance._effectAssets) do
		assetIds[asset] = id
	end

	for _, effect in ipairs(actor.effect and actor.effect._effects or {}) do
		if not effect.isPendingRemove and effect.spec then
			local owner = byHandle[effect.handle]
			local spec = effect.spec
			local abilityId = assetId(spec.data, "TacAbility")
			local abilityConfig = abilityId and TacBattleConfig.instance:getAbilityConfig(abilityId)
			local source = {
				key = "effect:" .. tostring(effect.handle),
				kind = owner and owner.kind or abilityId and "技能" or "效果",
				id = owner and owner.id or abilityId,
				name = owner and owner.name or named(abilityConfig, "来源未记录"),
				effectId = assetIds[effect.effectAsset] or assetId(effect.effectAsset, "TacEffect"),
				assetName = effect.effectAsset and effect.effectAsset.__cname or "",
				casterUid = spec.casterUid and tostring(spec.casterUid),
				stacks = effect.stackCount or 1,
				remaining = effect:getRemainingS()
			}

			table.insert(snapshot.sources, source)

			for _, handle in ipairs(effect.modifierHandles or {}) do
				byModifier[handle] = source.key
			end
		end
	end

	return byModifier
end

local function collectAttributes(actor, snapshot, byModifier)
	local enum = TacGasAssetEnum.Attribute
	local configSource = TacBattleConfig.instance
	local layout = configSource:getAttributeLayout()
	local attrConfig = actor.data.attrConfig
	local initialFields = layout.initialFields
	local initialConstants = layout.initialConstants
	local attr = actor.attr
	local handlesById = {}

	for handle = 1, attr:getModifierCapacity() do
		local id = attr:getModifier(handle)

		if id then
			handlesById[id] = handlesById[id] or {}

			table.insert(handlesById[id], handle)
		end
	end

	for _, id in ipairs(attr:getAttributeIds()) do
		local config = configSource:getAttributeConfig(id)
		local field = initialFields[id]
		local configured = field and attrConfig[field] or initialConstants[id]

		if id == enum.Hp or id == enum.Shield then
			configured = nil
		end

		local base, current = attr:getBaseValue(id), attr:getValue(id)
		local min, max = attr:getLimits(id)
		local attribute = {
			derived = false,
			id = id,
			name = id == enum.Hp and "当前生命" or id == enum.MaxHp and "生命上限" or named(config, tostring(id)),
			configured = configured,
			configField = field,
			base = base,
			current = current,
			min = min,
			max = max,
			contributions = array()
		}
		local totals = {
			0,
			0,
			0,
			0
		}

		for _, handle in ipairs(handlesById[id] or {}) do
			local _, modifierType, value = attr:getModifier(handle)
			local sourceKey = byModifier[handle]

			if not sourceKey then
				sourceKey = "unknown:" .. tostring(id) .. ":" .. tostring(modifierType) .. ":" .. tostring(handle)

				table.insert(snapshot.sources, {
					kind = "未记录",
					name = "修正项来源未记录",
					stacks = 1,
					key = sourceKey
				})
			end

			table.insert(attribute.contributions, {
				sourceKey = sourceKey,
				modifierType = modifierType,
				value = value
			})

			totals[modifierType] = totals[modifierType] + value
		end

		table.sort(attribute.contributions, function(a, b)
			if a.modifierType ~= b.modifierType then
				return a.modifierType < b.modifierType
			end

			return a.sourceKey < b.sourceKey
		end)

		attribute.unclamped = (base * (1 + totals[3]) + totals[4]) * (1 + totals[1]) + totals[2]

		table.insert(snapshot.attributes, attribute)
	end
end

local function collectPending(actor, snapshot, owners)
	for _, bridge in ipairs(actor.bridge and actor.bridge._bridgeDataList or {}) do
		if bridge.applyType ~= TacBattleEnum.BridgeApplyType.Effect and actor.world.bridgeTarget:matchesActor(actor, bridge.campId, bridge.target, bridge.chessType) then
			local owner = owners[bridge]
			local description = "开战时应用，当前属性未计入"

			if bridge.applyType == TacBattleEnum.BridgeApplyType.MaxHpShield then
				description = "按开战时生命上限生成护盾，当前护盾未计入"
			elseif bridge.applyType == TacBattleEnum.BridgeApplyType.EffectByTargetCount then
				description = "开战时按命中单位数叠层，当前属性未计入"
			end

			table.insert(snapshot.pending, {
				key = "pending:" .. objectKey(bridge),
				kind = owner and owner.kind or "外部增益",
				id = owner and owner.id,
				name = owner and owner.name or "来源未记录",
				applyType = bridge.applyType,
				shieldRate = bridge.shieldRate,
				description = description
			})
		end
	end

	table.sort(snapshot.pending, function(a, b)
		return a.key < b.key
	end)
end

local function capture()
	if not enabled or not isEditor() then
		return empty("disabled", "调试读取未启用")
	end

	local world, actor = selected.world, selected.actor

	if selectedUid == nil then
		return empty("waiting", "在布阵界面点击单位")
	end

	if not world or world.isDispose or not world.battleWorld or not actor or actor.isDispose or not actor.data or actor.data.uid ~= selectedUid or actor.world ~= world.battleWorld or not actor.attr or actor.attr.isDispose then
		clear()

		return empty("invalid", "所选单位已移除，请重新点击")
	end

	if world.actorSystem and world.actorSystem.formationVisible == false or world.pvpProcess and world.pvpProcess.isPreparing == false then
		clear()

		return empty("not_formation", "已离开布阵，返回后重新点击单位")
	end

	local snapshot = empty("ready", "")
	local data = actor.data

	snapshot.unit = {
		uid = tostring(data.uid),
		chessType = data.chessType,
		level = data.level,
		camp = data.campId,
		name = named(data.config, tostring(data.chessType)),
		grids = array()
	}

	for _, grid in ipairs(data.chessData and data.chessData.gridIds or {}) do
		table.insert(snapshot.unit.grids, grid)
	end

	local owners = bridgeOwners(world)
	local byModifier = effectSources(world, actor, snapshot, owners)

	collectAttributes(actor, snapshot, byModifier)
	collectPending(actor, snapshot, owners)
	table.sort(snapshot.sources, function(a, b)
		return a.key < b.key
	end)

	return snapshot
end

function TacBattleDebug.poll()
	local ok, result = pcall(capture)

	if not ok then
		result = empty("error", "读取失败: " .. tostring(result))
	end

	return json(result)
end

return TacBattleDebug
