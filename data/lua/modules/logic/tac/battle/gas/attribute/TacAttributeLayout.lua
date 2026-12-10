-- chunkname: @modules/logic/tac/battle/gas/attribute/TacAttributeLayout.lua

module("modules.logic.tac.battle.gas.attribute.TacAttributeLayout", package.seeall)

local TacAttributeLayout = class("TacAttributeLayout")

function TacAttributeLayout:ctor(attributeConfigs)
	self:_initAttributes()
	self:_initLimits(attributeConfigs)
	self:_initInitialValues()
	self:_initLimitFollowers()
end

function TacAttributeLayout:_initAttributes()
	self.attributeIds = {}

	for _, attributeId in pairs(TacGasAssetEnum.Attribute) do
		table.insert(self.attributeIds, attributeId)
	end

	table.sort(self.attributeIds)

	self.hasAttribute = {}
	self.eventNames = {}

	for _, attributeId in ipairs(self.attributeIds) do
		self.hasAttribute[attributeId] = true
		self.eventNames[attributeId] = TacBattleEvent.getAttributeChangeEvent(attributeId)
	end
end

function TacAttributeLayout:_initLimits(attributeConfigs)
	self.minValues = {}
	self.maxValues = {}
	self.isDirect = {}

	for _, attributeId in ipairs(self.attributeIds) do
		local config = assert(attributeConfigs[attributeId], "tac_attr 缺少属性配置，id:" .. attributeId)

		self.minValues[attributeId] = config.min
		self.maxValues[attributeId] = config.max or math.huge
		self.isDirect[attributeId] = config.isDirect == true
	end
end

function TacAttributeLayout:_initInitialValues()
	local attribute = TacGasAssetEnum.Attribute

	self.initialFields = {
		[attribute.MaxHp] = "max_hp",
		[attribute.Attack] = "attack",
		[attribute.Defense] = "defense",
		[attribute.BaseAttackInterval] = "attack_frequency",
		[attribute.AttackSpeed] = "attack_speed",
		[attribute.AttackRange] = "attack_range",
		[attribute.MoveSpeed] = "move_speed",
		[attribute.Mass] = "mass",
		[attribute.CollisionVolume] = "collision_volume",
		[attribute.Size] = "size"
	}

	local constants = {
		[attribute.GeneralDamageMultiplier] = 1,
		[attribute.ExtraDamageMultiplier] = 1,
		[attribute.HealingReceivedMultiplier] = 1
	}

	self.initialConstants = {}

	for _, attributeId in ipairs(self.attributeIds) do
		self.initialConstants[attributeId] = constants[attributeId] or 0
	end
end

function TacAttributeLayout:_initLimitFollowers()
	local attribute = TacGasAssetEnum.Attribute
	local limitSources = {
		[attribute.Hp] = attribute.MaxHp
	}

	for followerId, sourceId in pairs(limitSources) do
		assert(self.hasAttribute[followerId], "上限跟随属性不存在，id:" .. tostring(followerId))
		assert(self.hasAttribute[sourceId], "上限来源属性不存在，id:" .. tostring(sourceId))

		local cursor = sourceId
		local steps = 0

		while cursor do
			assert(cursor ~= followerId, "属性上限跟随存在循环依赖，id:" .. tostring(followerId))

			cursor = limitSources[cursor]
			steps = steps + 1

			assert(steps <= #self.attributeIds, "属性上限跟随存在循环依赖，id:" .. tostring(followerId))
		end
	end

	self.limitFollowers = {}

	for followerId, sourceId in pairs(limitSources) do
		local followers = self.limitFollowers[sourceId]

		if not followers then
			followers = {}
			self.limitFollowers[sourceId] = followers
		end

		table.insert(followers, followerId)
	end
end

return TacAttributeLayout
