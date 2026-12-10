-- chunkname: @modules/logic/tac/tac/view/card/TacActorCardAttributeSources.lua

module("modules.logic.tac.tac.view.card.TacActorCardAttributeSources", package.seeall)

local TacActorCardAttributeSources = class("TacActorCardAttributeSources")

function TacActorCardAttributeSources:ctor(actor)
	self._actor = actor
	self._isEditor = SLFramework.FrameworkSettings.IsEditor
	self.rows = {}

	for _, attribute in ipairs(TacEnum.ActorAttrList) do
		table.insert(self.rows, {
			sourceType = TacEnum.AttributeSourceType.Base,
			attribute = attribute,
			value = actor.attr:getBaseValue(attribute)
		})
	end

	self:_collectAppliedBridgeSources()
end

function TacActorCardAttributeSources:getAttributeRows()
	local modifierType = TacGasAssetEnum.AttributeModifierType
	local baseValues, modifierSums = {}, {}

	for _, row in ipairs(self.rows) do
		if row.sourceType == TacEnum.AttributeSourceType.Base then
			baseValues[row.attribute] = row.value
			modifierSums[row.attribute] = {
				[modifierType.Percent] = 0,
				[modifierType.Fixed] = 0,
				[modifierType.BasePercent] = 0,
				[modifierType.BaseFixed] = 0
			}
		elseif row.sourceType == TacEnum.AttributeSourceType.Talent and modifierSums[row.attribute] then
			local sums = modifierSums[row.attribute]

			sums[row.modifierType] = sums[row.modifierType] + row.value
		end
	end

	local rows = {}

	for _, attribute in ipairs(TacEnum.ActorAttrList) do
		local config = TacBattleConfig.instance:getAttributeConfig(attribute)
		local sums = modifierSums[attribute]
		local baseValue = TacAttributeComponent.evaluate(baseValues[attribute], sums[modifierType.BasePercent], sums[modifierType.BaseFixed], sums[modifierType.Percent], sums[modifierType.Fixed], config.min, config.max or math.huge)

		table.insert(rows, {
			attribute = attribute,
			baseValue = baseValue,
			bonusValue = self._actor.attr:getValue(attribute) - baseValue
		})
	end

	return rows
end

function TacActorCardAttributeSources:printSources()
	if not self._isEditor then
		return
	end

	local sourceType = TacEnum.AttributeSourceType
	local sourceNames = {
		[sourceType.Base] = "基础",
		[sourceType.Talent] = "天赋",
		[sourceType.Technology] = "科技",
		[sourceType.Encounter] = "事件",
		[sourceType.Leader] = "指挥官",
		[sourceType.PvpRule] = "天梯规则"
	}
	local modifierType = TacGasAssetEnum.AttributeModifierType
	local modifierNames = {
		[modifierType.Percent] = "百分比折算",
		[modifierType.Fixed] = "固定值",
		[modifierType.BasePercent] = "基础百分比折算",
		[modifierType.BaseFixed] = "基础固定值"
	}
	local baseAdjustments = {}

	for _, row in ipairs(self.rows) do
		local attribute = row.attribute

		if row.modifierType == modifierType.BasePercent or row.modifierType == modifierType.BaseFixed then
			local value = row.value

			if row.modifierType == modifierType.BasePercent then
				value = value * self._actor.attr:getBaseValue(attribute)
			end

			baseAdjustments[attribute] = (baseAdjustments[attribute] or 0) + value
		end
	end

	local lines = {
		string.format("[TAC 属性来源] 兵种=%s 阵营=%s", self._actor.data.chessType, self._actor.data.campId)
	}

	for _, row in ipairs(self.rows) do
		local attr = TacBattleConfig.instance:getAttributeConfig(row.attribute)
		local value = row.value

		if row.modifierType == modifierType.Percent then
			value = value * (self._actor.attr:getBaseValue(row.attribute) + (baseAdjustments[row.attribute] or 0))
		elseif row.modifierType == modifierType.BasePercent then
			value = value * self._actor.attr:getBaseValue(row.attribute)
		end

		local scale = attr.isFixed and 100 or 1
		local unit = attr.isFixed and "%" or ""

		value = value * scale

		local source = sourceNames[row.sourceType] or "其他"

		if row.sourceConfig then
			if row.sourceConfig.id then
				source = string.format("%s[%s:%s]", source, row.sourceConfig.id, string.trim(row.sourceConfig.name))
			else
				source = string.format("%s[%s]", source, string.trim(row.sourceConfig.name))
			end
		end

		if row.modifierType then
			local finalValue = self._actor.attr:getValue(row.attribute) * scale

			table.insert(lines, string.format("%s %s %s %s%g%s (当前:%g%s)", source, attr.name, modifierNames[row.modifierType], value > 0 and "+" or "", value, unit, finalValue, unit))
		else
			table.insert(lines, string.format("%s %s %g%s", source, attr.name, value, unit))
		end
	end

	logNormal(table.concat(lines, "\n"))
end

function TacActorCardAttributeSources:_collectAppliedBridgeSources()
	local actor = self._actor
	local bridge = actor.bridge
	local bridgeDataList = bridge and bridge:getBridgeDataList()

	if not bridgeDataList then
		return
	end

	local talentType = TacEnum.AttributeSourceType.Talent

	for _, bridgeData in ipairs(bridgeDataList) do
		if bridge:isBridgeDataApplied(bridgeData) and (self._isEditor or bridgeData.sourceType == talentType) then
			for _, spec in ipairs(bridgeData.effectSpecs) do
				for _, modifier in ipairs(spec.effectAsset.modifiers) do
					table.insert(self.rows, {
						sourceType = bridgeData.sourceType,
						sourceConfig = bridgeData.sourceConfig,
						attribute = modifier.attribute,
						modifierType = modifier.modifierType,
						value = modifier:calculateMagnitude(spec, actor)
					})
				end
			end
		end
	end
end

return TacActorCardAttributeSources
