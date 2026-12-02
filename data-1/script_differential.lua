local carPh = ac.accessCarPhysics()

local setupItem = ac.getScriptSetupValue('CENTRE_DIFF_PRELOAD') or error('Setup item CENTRE_DIFF_PRELOAD is missing')

local function reset()
end

local function update()
	local awd_unlock = math.clamp(setupItem.value * math.pow(carPh.brake, 0.5) * math.max((carPh.gas - 0.1) * 3, 0) + carPh.handbrake * setupItem.value, 0, setupItem.value - 50)
	ac.setAWDCenterDifferentialPreload(setupItem.value - awd_unlock)

	ac.debug('diffPreload', setupItem.value - awd_unlock)
end

return { update = update, reset = reset }
