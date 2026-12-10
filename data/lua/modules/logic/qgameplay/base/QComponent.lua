-- chunkname: @modules/logic/qgameplay/base/QComponent.lua

module("modules.logic.qgameplay.base.QComponent", package.seeall)

local QComponent = class("QComponent", QEventObject)

function QComponent:ctor(...)
	self.parent = nil
	self._components = nil
	self.activeSelf = true

	QComponent.super.ctor(self, ...)
end

function QComponent:_onBeforeInitData()
	if self._components then
		for _, component in ipairs(self._components) do
			local initData = component._initData

			if initData then
				component:initData(unpack(initData, 1, initData.n))
			else
				component:initData()
			end
		end
	end
end

function QComponent:setWorld(world)
	QComponent.super.setWorld(self, world)

	if self._components then
		for _, component in ipairs(self._components) do
			component:setWorld(world)
		end
	end
end

function QComponent:_onBeforeAwake()
	if self._components then
		for i, v in ipairs(self._components) do
			if not v.isAwake then
				v:init(false)
			end
		end
	end
end

function QComponent:_onBeforeEnable()
	if self._components then
		for i, v in ipairs(self._components) do
			if not v.isEnable then
				v:enable()
			end
		end
	end
end

function QComponent:_onBeforeDisable()
	if self._components then
		for i = #self._components, 1, -1 do
			local v = self._components[i]

			if v.isEnable then
				v:disable()
			end
		end
	end
end

function QComponent:_onBeforeDispose()
	if self._components then
		for i = #self._components, 1, -1 do
			self._components[i]:dispose()
		end
	end
end

function QComponent:_onBeforeRelease()
	self:_releaseComponents()
end

function QComponent:_onBeforeDestroy()
	self:_releaseComponents()
end

function QComponent:_releaseComponents()
	local components = self._components

	if components then
		self._components = nil

		for i = #components, 1, -1 do
			components[i]:release()
		end
	end
end

function QComponent:enable(isSetData, ...)
	if not self.activeSelf then
		return
	end

	QComponent.super.enable(self, isSetData, ...)
end

function QComponent:enableSelf()
	if self.activeSelf then
		return
	end

	self.activeSelf = true

	if not self.parent or self.parent.isEnable then
		self:enable()
	end
end

function QComponent:disableSelf()
	if not self.activeSelf then
		return
	end

	self.activeSelf = false

	self:disable()
end

function QComponent:addComponentByObject(baseObj)
	baseObj:setParentComponent(self)

	local comps = self:getComponents()

	table.insert(comps, baseObj)

	if self.isInitData then
		local initData = baseObj._initData

		if initData then
			baseObj:initData(unpack(initData, 1, initData.n))
		else
			baseObj:initData()
		end
	end

	if self.isAwake then
		baseObj:init(self.isEnable)
	end

	return baseObj
end

function QComponent:removeComponentByObject(baseObj)
	tabletool.removeValue(self._components, baseObj)
	baseObj:setParentComponent(nil)
end

function QComponent:getComponents()
	if not self._components then
		self._components = {}
	end

	return self._components
end

function QComponent:setParentComponent(baseObj)
	self.parent = baseObj

	self:setWorld(baseObj and baseObj.world or nil)
end

return QComponent
