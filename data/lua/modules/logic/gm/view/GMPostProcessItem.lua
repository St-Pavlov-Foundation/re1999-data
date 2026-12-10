-- chunkname: @modules/logic/gm/view/GMPostProcessItem.lua

module("modules.logic.gm.view.GMPostProcessItem", package.seeall)

local GMPostProcessItem = class("GMPostProcessItem", MixScrollCell)
local AnimatorType = typeof(UnityEngine.Animator)

GMPostProcessItem.CamBtnSelectedColor = Color.New(0.98, 0.85, 0.45, 1)
GMPostProcessItem.CamBtnNormalColor = Color.New(0.86, 0.86, 0.86, 1)

local function setActiveSafe(go, active)
	if go then
		gohelper.setActive(go, active)
	end
end

function GMPostProcessItem:init(go)
	self._go = go
	self._tr = go.transform
	self._topBarGO = gohelper.findChild(go, "topBar")
	self._dropVolume = self._topBarGO and gohelper.findChildDropdown(self._topBarGO, "volumeDropdown") or nil
	self._btnAnimator = self._topBarGO and gohelper.findChildButton(self._topBarGO, "animatorBtn") or nil
	self._textAnimator = self._topBarGO and gohelper.findChildText(self._topBarGO, "animatorBtn/Text") or nil
	self._btnReset = self._topBarGO and gohelper.findChildButton(self._topBarGO, "resetBtn") or nil

	if self._dropVolume then
		self._dropVolume:AddOnValueChanged(self._onVolumeChanged, self)
	end

	if self._btnAnimator then
		self._btnAnimator:AddClickListener(self._onClickAnimator, self)
	end

	if self._btnReset then
		self._btnReset:AddClickListener(self._onClickReset, self)
	end

	self._camSwitchGO = gohelper.findChild(go, "camSwitch")
	self._camBtnMainGO = self._camSwitchGO and gohelper.findChild(self._camSwitchGO, "btnMain") or nil
	self._camBtnUnitGO = self._camSwitchGO and gohelper.findChild(self._camSwitchGO, "btnUnit") or nil
	self._camBtnMain = self._camSwitchGO and gohelper.findChildButton(self._camSwitchGO, "btnMain") or nil
	self._camBtnUnit = self._camSwitchGO and gohelper.findChildButton(self._camSwitchGO, "btnUnit") or nil
	self._camImgMain = self._camSwitchGO and gohelper.findChildImage(self._camSwitchGO, "btnMain") or nil
	self._camImgUnit = self._camSwitchGO and gohelper.findChildImage(self._camSwitchGO, "btnUnit") or nil
	self._camLblUI = self._camSwitchGO and gohelper.findChild(self._camSwitchGO, "lblUI") or nil

	if self._camBtnMain then
		self._camBtnMain:AddClickListener(self._onClickCamMain, self)
	end

	if self._camBtnUnit then
		self._camBtnUnit:AddClickListener(self._onClickCamUnit, self)
	end

	self._headerGO = gohelper.findChild(go, "header")
	self._headerText = self._headerGO and gohelper.findChildText(self._headerGO, "Text") or nil
	self._headerClick = self._headerGO and gohelper.getClick(self._headerGO) or nil

	if self._headerClick then
		self._headerClick:AddClickListener(self._onClickHeader, self)
	end

	self._togglePrefab = gohelper.findChild(go, "toggle")
	self._sliderPrefab = gohelper.findChild(go, "slider")
	self._vector2Prefab = gohelper.findChild(go, "vector2")
	self._colorPrefab = gohelper.findChild(go, "color")

	gohelper.setActive(self._togglePrefab, false)
	gohelper.setActive(self._sliderPrefab, false)
	gohelper.setActive(self._vector2Prefab, false)
	gohelper.setActive(self._colorPrefab, false)

	self._typePrefabs = {
		bool = self._togglePrefab,
		float = self._sliderPrefab,
		int = self._sliderPrefab,
		Vector2 = self._vector2Prefab,
		Color = self._colorPrefab
	}
	self._itemGOs = {}
	self._itemGOType = {}
	self._itemGOMax = 0
	self._channel = "pp"
end

function GMPostProcessItem:onDestroy()
	local function safeRemove(wrap, methodName)
		if not wrap or gohelper.isNil(wrap) then
			return
		end

		local func = wrap[methodName]

		if func then
			func(wrap)
		end
	end

	safeRemove(self._dropVolume, "RemoveOnValueChanged")
	safeRemove(self._btnAnimator, "RemoveClickListener")
	safeRemove(self._btnReset, "RemoveClickListener")
	safeRemove(self._camBtnMain, "RemoveClickListener")
	safeRemove(self._camBtnUnit, "RemoveClickListener")
	safeRemove(self._headerClick, "RemoveClickListener")
end

function GMPostProcessItem:removeEventListeners()
	for i = 1, self._itemGOMax or 0 do
		local itemGO = self._itemGOs[i]

		if itemGO and not gohelper.isNil(itemGO) then
			local toggle = gohelper.findChildToggle(itemGO, "Toggle")
			local slider = gohelper.findChildSlider(itemGO, "Slider")
			local inpx = gohelper.findChildTextMeshInputField(itemGO, "inpx")
			local inpy = gohelper.findChildTextMeshInputField(itemGO, "inpy")
			local inp = gohelper.findChildTextMeshInputField(itemGO, "inp")

			if toggle then
				toggle:RemoveOnValueChanged()
			end

			if slider then
				slider:RemoveOnValueChanged()
			end

			if inpx then
				inpx:RemoveOnValueChanged()
			end

			if inpy then
				inpy:RemoveOnValueChanged()
			end

			if inp then
				inp:RemoveOnValueChanged()
			end
		end
	end
end

function GMPostProcessItem:_onClickHeader()
	if not self._mo then
		return
	end

	GMPostProcessModel.instance:toggleGroup(self._mo.groupIndex)
end

function GMPostProcessItem:_onVolumeChanged(params, index)
	if not self._dropVolume then
		return
	end

	local target = self._dropVolume:GetValue() + 1

	if GMPostProcessModel.instance:getTarget() == target then
		return
	end

	GMPostProcessModel.instance:setTarget(target)
end

function GMPostProcessItem:_onClickCamMain()
	self:_switchCam(GMPostProcessModel.CamTarget.Main)
end

function GMPostProcessItem:_onClickCamUnit()
	self:_switchCam(GMPostProcessModel.CamTarget.Unit)
end

function GMPostProcessItem:_switchCam(camTarget)
	local model = GMPostProcessModel.instance

	if model:getCamTarget() == camTarget then
		return
	end

	model:setCamTarget(camTarget)

	if self._mo then
		self:onUpdateMO(self._mo)
	end
end

function GMPostProcessItem:_getRootAnimator(createIfMissing)
	local rootGO = CameraMgr.instance:getCameraRootGO()

	if gohelper.isNil(rootGO) then
		return nil
	end

	local animator = rootGO:GetComponent(AnimatorType)

	if animator == nil and createIfMissing then
		animator = CameraMgr.instance:getCameraRootAnimator()
	end

	return animator
end

function GMPostProcessItem:_updateAnimatorText()
	if not self._textAnimator then
		return
	end

	local animator = self:_getRootAnimator(false)
	local enabled = animator ~= nil and animator.enabled == true

	self._textAnimator.text = enabled and "关闭相机动画" or "恢复相机动画"
end

function GMPostProcessItem:_onClickAnimator()
	local animator = self:_getRootAnimator(true)

	if animator == nil then
		return
	end

	animator.enabled = not animator.enabled

	local wrap = GMPostProcessModel.instance:getWrap()

	if not gohelper.isNil(wrap) then
		wrap.refresh = true
	end

	self:_updateAnimatorText()
end

function GMPostProcessItem:_onClickReset()
	GMPostProcessModel.instance:resetParams()
end

function GMPostProcessItem:_updateTopBar()
	setActiveSafe(self._topBarGO, true)
	setActiveSafe(self._headerGO, false)
	setActiveSafe(self._camSwitchGO, false)

	for i = 1, #self._itemGOs do
		gohelper.setActive(self._itemGOs[i], false)
	end

	recthelper.setHeight(self._tr, GMPostProcessModel.RowHeight + GMPostProcessModel.CellExtra)

	local model = GMPostProcessModel.instance

	if self._dropVolume then
		if not self._topBarInited then
			self._topBarInited = true

			self._dropVolume:ClearOptions()
			self._dropVolume:AddOptions(GMPostProcessModel.TargetName)
		end

		self._dropVolume:SetValue(model:getTarget() - 1)
	end

	self:_updateAnimatorText()
end

function GMPostProcessItem:_updateCamSwitch()
	local model = GMPostProcessModel.instance
	local isUI = model:isUITarget()

	setActiveSafe(self._camBtnMainGO, not isUI)
	setActiveSafe(self._camBtnUnitGO, not isUI)
	setActiveSafe(self._camLblUI, isUI)

	if isUI then
		return
	end

	local camTarget = model:getCamTarget()

	if self._camImgMain then
		self._camImgMain.color = camTarget == GMPostProcessModel.CamTarget.Main and GMPostProcessItem.CamBtnSelectedColor or GMPostProcessItem.CamBtnNormalColor
	end

	if self._camImgUnit then
		self._camImgUnit.color = camTarget == GMPostProcessModel.CamTarget.Unit and GMPostProcessItem.CamBtnSelectedColor or GMPostProcessItem.CamBtnNormalColor
	end
end

function GMPostProcessItem:onUpdateMO(mo, mixType, param)
	self._mo = mo

	if mo.isTopBar then
		self:_updateTopBar()

		return
	end

	local model = GMPostProcessModel.instance
	local expanded = model:isExpanded(mo.groupIndex)
	local items = expanded and mo.items or nil
	local count = items and #items or 0
	local switchRow = expanded and mo.cameraSwitch and 1 or 0

	self._channel = mo.group.channel or "pp"

	setActiveSafe(self._topBarGO, false)
	setActiveSafe(self._headerGO, true)

	if self._headerText then
		self._headerText.text = (expanded and "[-]  " or "[+]  ") .. mo.group.name
	end

	local camSwitchActive = mo.cameraSwitch == true and expanded

	setActiveSafe(self._camSwitchGO, camSwitchActive)

	if camSwitchActive then
		self:_updateCamSwitch()
	end

	recthelper.setHeight(self._tr, (count + switchRow + 1) * GMPostProcessModel.RowHeight + GMPostProcessModel.CellExtra)
	self:removeEventListeners()

	for i = 1, count do
		local itemMO = items[i]
		local itemGO = self._itemGOs[i]

		if itemGO and self._itemGOType[i] ~= itemMO.type then
			gohelper.destroy(itemGO)

			itemGO = nil
			self._itemGOs[i] = nil
		end

		if not itemGO then
			itemGO = gohelper.cloneInPlace(self._typePrefabs[itemMO.type], i)
			self._itemGOs[i] = itemGO
			self._itemGOType[i] = itemMO.type

			if i > self._itemGOMax then
				self._itemGOMax = i
			end
		end

		gohelper.setActive(itemGO, true)

		local func = GMPostProcessItem["_update" .. itemMO.type]

		if func then
			func(self, i, itemGO, itemMO)
		else
			logError("fuck no type function: " .. tostring(itemMO.type))
		end

		local splitGO = gohelper.findChild(itemGO, "split")

		gohelper.setActive(splitGO, true)
	end

	for i = count + 1, self._itemGOMax or 0 do
		local itemGO = self._itemGOs[i]

		if itemGO then
			gohelper.setActive(itemGO, false)
		end
	end
end

function GMPostProcessItem:_getValue(mo)
	local model = GMPostProcessModel.instance

	if self._channel == "camera" then
		local camData = model:getCamData()

		if gohelper.isNil(camData) then
			return nil
		end

		return camData[mo.val]
	end

	local wrap = model:getWrap()

	if gohelper.isNil(wrap) then
		return nil
	end

	if mo.fieldOnly then
		return wrap[mo.val]
	end

	local key = string.upper(string.sub(mo.val, 1, 1)) .. string.sub(mo.val, 2)
	local value = wrap[key]

	if value == nil then
		value = wrap[mo.val]
	end

	return value
end

function GMPostProcessItem:_setValue(mo, value)
	local model = GMPostProcessModel.instance

	if self._channel == "camera" then
		local camData = model:getCamData()

		if not gohelper.isNil(camData) then
			camData[mo.val] = value
		end

		return
	end

	local wrap = model:getWrap()

	if gohelper.isNil(wrap) then
		return
	end

	wrap.refresh = true
	wrap[mo.val] = value

	if wrap.UpdateImmediately then
		wrap:UpdateImmediately()
	end
end

function GMPostProcessItem:_updatebool(index, itemGO, mo)
	local toggle = gohelper.findChildToggle(itemGO, "Toggle")
	local text = gohelper.findChildText(itemGO, "Text")

	text.text = mo.name
	toggle.isOn = self:_getValue(mo) == true

	local function toggleValueChanged(self, params, isOn)
		self:_setValue(mo, isOn)
	end

	toggle:AddOnValueChanged(toggleValueChanged, self)
end

function GMPostProcessItem:_updatefloat(index, itemGO, mo)
	local slider = gohelper.findChildSlider(itemGO, "Slider")
	local sliderText = gohelper.findChildText(itemGO, "Slider/Text")
	local text = gohelper.findChildText(itemGO, "Text")

	text.text = mo.name
	slider.slider.wholeNumbers = false
	slider.slider.minValue = mo.min
	slider.slider.maxValue = mo.max

	local value = self:_getValue(mo)

	if value == nil then
		value = mo.min or 0
	end

	slider:SetValue(value)

	sliderText.text = string.format("%.2f", value)

	local function sliderChangeFunc(self, params, newValue)
		self:_setValue(mo, newValue)

		sliderText.text = string.format("%.2f", newValue)
	end

	slider:AddOnValueChanged(sliderChangeFunc, self)
end

function GMPostProcessItem:_updateint(index, itemGO, mo)
	local slider = gohelper.findChildSlider(itemGO, "Slider")
	local sliderText = gohelper.findChildText(itemGO, "Slider/Text")
	local text = gohelper.findChildText(itemGO, "Text")

	text.text = mo.name
	slider.slider.wholeNumbers = true
	slider.slider.minValue = mo.min
	slider.slider.maxValue = mo.max

	local value = self:_getValue(mo)

	if value == nil then
		value = mo.min or 0
	end

	value = math.floor(value + 0.5)

	slider:SetValue(value)

	sliderText.text = string.format("%d", value)

	local function sliderChangeFunc(self, params, newValue)
		local intValue = math.floor(newValue + 0.5)

		self:_setValue(mo, intValue)

		sliderText.text = string.format("%d", intValue)
	end

	slider:AddOnValueChanged(sliderChangeFunc, self)
end

function GMPostProcessItem:_updateVector2(index, itemGO, mo)
	local inpx = gohelper.findChildTextMeshInputField(itemGO, "inpx")
	local inpy = gohelper.findChildTextMeshInputField(itemGO, "inpy")
	local text = gohelper.findChildText(itemGO, "Text")

	text.text = mo.name

	local value = self:_getValue(mo)

	if value == nil then
		value = Vector2.New(0, 0)
	end

	inpx:SetText(value.x)
	inpy:SetText(value.y)

	local function inputChangeFunc(self, newValue)
		local x = tonumber(inpx:GetText()) or 0
		local y = tonumber(inpy:GetText()) or 0

		self:_setValue(mo, Vector2.New(x, y))
	end

	inpx:AddOnValueChanged(inputChangeFunc, self)
	inpy:AddOnValueChanged(inputChangeFunc, self)
end

function GMPostProcessItem:_updateColor(index, itemGO, mo)
	local inp = gohelper.findChildTextMeshInputField(itemGO, "inp")
	local text = gohelper.findChildText(itemGO, "Text")

	text.text = mo.name

	local value = self:_getValue(mo)

	if value == nil then
		value = Color.New(1, 1, 1, 1)
	end

	inp:SetText(GameUtil.colorToHex(value))

	local function inputChangeFunc(self, newValue)
		local colorStr = inp:GetText()

		self:_setValue(mo, GameUtil.parseColor(colorStr))
	end

	inp:AddOnValueChanged(inputChangeFunc, self)
end

return GMPostProcessItem
