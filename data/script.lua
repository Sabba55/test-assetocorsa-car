--========================================================
-- RALLY PACK + HANDBRAKE OVERTORQUE
-- Wheelspin + Braking + Gearshift (avanzado)
-- Launch Control (EXTRA A)
-- Modos de mapa: turbo + ALS (EXTRA B)
-- Handbrake Overtorque (freno de mano + gas + marcha)
-- CSP 0.3.0
--========================================================

----------------------------------------------------------
-- HANDBRAKE OVERTORQUE
----------------------------------------------------------

local HANDBRAKE_EXTRA_TORQUE = 450

----------------------------------------------------------
-- VIBRATION
----------------------------------------------------------

local torqueOsc = 0
local prevGas = 0
local liftKick = 0
local lastGear = -1
local wheelspinSmooth = 0
----------------------------------------------------------
-- GEARSHIFT (oscilación avanzada, ex script2)
----------------------------------------------------------

local shiftTimer = 0
local shiftActive = false
local shiftAmplitude = 0
local shiftFrequency = 0
local shiftDelay = 0
local shiftWaiting = false

----------------------------------------------------------
-- LAUNCH CONTROL
----------------------------------------------------------

-- Launch sigue directamente al switch Extra A (igual que el display)
local launchEnabled = car.extraA
local prevExtraA = car.extraA

----------------------------------------------------------
-- MODOS DE MAPA (EXTRA B cambia de modo)
----------------------------------------------------------

local MODOS = {
    { nombre = 'ROAD',    turbo = 0.20, als = 0.0 },
    { nombre = 'STAGE', turbo = 1.00, als = 1.0 },
}

local RPM_MIN = 1800
local GAS_SUELTO = 0.8
local GAS_ALS_MAX = 0.2           -- mariposa del ALS al 100%
local LAG_DN_RETENIDO = 0.9998    -- retención al 100%
local TIEMPO_POST_CAMBIO = 0.4

local p = ac.accessCarPhysics()
local turbos = {}
-- El modo sigue directamente al switch Extra B (igual que el display):
-- Extra B apagado = ROAD, Extra B prendido = STAGE
local function modoDesdeSwitch()
    return car.extraB and 2 or 1
end
local modo = modoDesdeSwitch()
local extraBPrevio = car.extraB
local reteniendo = nil
local tCambio = 0

-- Valores originales de cada turbo
local ini = ac.INIConfig.carData(car.index, 'engine.ini')
for i = 0, (car.turboCount or 0) - 1 do
    local s = 'TURBO_' .. i
    turbos[i] = {
        lagUp     = ini:get(s, 'LAG_UP', 0.99),
        lagDn     = ini:get(s, 'LAG_DN', 0.99),
        refRpm    = ini:get(s, 'REFERENCE_RPM', 5000),
        gamma     = ini:get(s, 'GAMMA', 1),
        maxBoost  = ini:get(s, 'MAX_BOOST', 0),
        wastegate = ini:get(s, 'WASTEGATE', 0),
    }
end

local function aplicarTurbo()
    local m = MODOS[modo]
    for i, t in pairs(turbos) do
        if t.maxBoost > 0 then ac.setTurboMaxBoost(i, t.maxBoost * m.turbo) end
        if t.wastegate > 0 then
            ac.setTurboWastegate(i, t.wastegate * m.turbo, ac.isTurboWastegateAdjustable(i))
        end
    end
end

local function aplicarLag(retener)
    local als = MODOS[modo].als
    for i, t in pairs(turbos) do
        local lagDn = retener and (t.lagDn + (LAG_DN_RETENIDO - t.lagDn) * als) or t.lagDn
        ac.setTurboExtras2(i, t.lagUp, lagDn, t.refRpm, t.gamma)
    end
end

aplicarTurbo()

----------------------------------------------------------
-- UPDATE
----------------------------------------------------------

function script.update(dt)
local car = ac.getCar(0)
local data = ac.accessCarPhysics()

if not car or not data then
    return
end

for i = 0, 3 do
    local w = car.wheels[i]

    if w then
        ac.debug("Surface "..i, w.surfaceType)
    end
end

-- AUTO CLUTCH HANDBRAKE
------------------------------------------------------

local physics = ac.accessCarPhysics()

if physics.handbrake > 0.1
and car.gas > 0.3
and car.clutch > 0.9 then
    physics.clutch = 0.5
end
    ------------------------------------------------------
    -- EXTRA A = LAUNCH CONTROL
    ------------------------------------------------------

    if car.extraA ~= prevExtraA then
        prevExtraA = car.extraA

        launchEnabled = car.extraA

        ac.setMessage(
            launchEnabled
            and "LAUNCH ON"
            or "LAUNCH OFF"
        )
    end

    ------------------------------------------------------
    -- EXTRA B = MODO DE MAPA (apagado = ROAD, prendido = STAGE)
    ------------------------------------------------------

    if car.extraB ~= extraBPrevio then
        extraBPrevio = car.extraB
        modo = modoDesdeSwitch()
        aplicarTurbo()
        reteniendo = nil   -- forzar que se reaplique el lag con el nuevo modo
        ac.setMessage("MODO " .. MODOS[modo].nombre)
    end

    ------------------------------------------------------
    -- VARIABLES
    ------------------------------------------------------

    local vibrationTorque = 0
    local launchTorque = 0
    local shiftTorque = 0
    local handbrakeTorque = 0

    local accelSlip = 0
    local brakeSlip = 0

    local rpmFactor =
        math.min(car.rpm / 7500, 1)

------------------------------------------------------
-- HANDBRAKE OVERTORQUE
------------------------------------------------------

if car.handbrake > 0.0
and car.gas > 0.3
and car.gear >= 1
and (car.clutch < 0.6 and car.clutch > 0.4) then

    handbrakeTorque = HANDBRAKE_EXTRA_TORQUE

end

------------------------------------------------------
-- LIFT OFF
------------------------------------------------------

local gasDelta = car.gas - prevGas
prevGas = car.gas

if car.speedKmh > 10 and gasDelta < -0.2 then
    liftKick = 1
end

    ------------------------------------------------------
    -- CAMBIOS DE MARCHA (perfil avanzado)
    ------------------------------------------------------

    if car.gear ~= lastGear
    and car.gear > 0
    and car.clutch > 0.85 then

        -- No generar oscilación en una reducción con el acelerador pisado
        if car.gear < lastGear and car.gas > 0.5 then

            shiftActive = false
            shiftWaiting = false
            shiftTimer = 0
            shiftDelay = 0

        else

            shiftTimer = 0
            shiftDelay = 0

            shiftWaiting = true
            shiftActive = false

            if car.gas >= 0.5 then

                -- Perfil con acelerador
                shiftAmplitude =
                    500 - 300 * rpmFactor

                shiftAmplitude =
                    math.min(shiftAmplitude, 1000)

                shiftFrequency =
                    10 + 45 * rpmFactor

            else

                -- Perfil en retención
                shiftAmplitude =
                    (700 - 500 * rpmFactor) * 0.5

                shiftAmplitude =
                    math.min(shiftAmplitude, 450)

                shiftFrequency =
                    5 + 35 * rpmFactor

            end

        end

        lastGear = car.gear

    end

    if shiftWaiting then

        shiftDelay = shiftDelay + dt

        if shiftDelay >= 0.055 then   -- 35 ms

            shiftWaiting = false
            shiftActive = true
            shiftTimer = 0

        end

    end

    if shiftActive then

        shiftTimer = shiftTimer + dt

        local fade = 1 - (shiftTimer / 0.95)

        if fade < 0 then
            fade = 0
            shiftActive = false
        end

        shiftTorque =
            math.sin(shiftTimer * shiftFrequency)
            * shiftAmplitude
            * fade

        -- Evita que la oscilación empuje demasiado el motor
        if car.gas > 0.5 and car.rpm > 7000 then

            local factor =
                math.min((car.rpm - 7000) / 600, 1)

            shiftTorque =
                shiftTorque - shiftAmplitude * 0.5 * factor * fade

        end

    end

    ------------------------------------------------------
    -- LEER SLIP
    ------------------------------------------------------

    for i = 0, 3 do

        local w = car.wheels[i]

        if w and w.slipRatio then

            if w.slipRatio >= 0 then

                accelSlip =
                    math.max(
                        accelSlip,
                        w.slipRatio
                    )

            else

                brakeSlip =
                    math.max(
                        brakeSlip,
                        -w.slipRatio
                    )

            end

        end

    end

 ------------------------------------------------------
-- WHEELSPIN
------------------------------------------------------

local dirtWheels = 0

for i = 0, 3 do
    local w = car.wheels[i]

    if w and w.surfaceType == 1 then
        dirtWheels = dirtWheels + 1
    end
end

local targetIntensity = 0

if dirtWheels >= 2
and car.speedKmh > 8
and car.gas > 0.7
and accelSlip > 0.1 then          -- arranca apenas empieza a patinar

    local slipPeak = 0.95          -- centro de tu rango "lindo" (0.3-1.2)

    if accelSlip <= slipPeak then

        targetIntensity =
            math.sqrt(accelSlip / slipPeak)

    else

        local excess = accelSlip - slipPeak

        targetIntensity =
            math.max(
                1.0 - excess * 0.5,   -- calibrado para que en 1.2 todavía se sienta fuerte
                0.25                    -- piso en patinada grande (2.5-3.0)
            )

    end

end

local rate = (targetIntensity > wheelspinSmooth) and 30 or 4

wheelspinSmooth =
    wheelspinSmooth +
    (targetIntensity - wheelspinSmooth) * math.min(dt * rate, 1)

local amplitude =
    250 + 450 * (1 - rpmFactor)

torqueOsc =
    math.sin(ac.getSim().gameTime * 75)
    * wheelspinSmooth
    * amplitude

ac.debug("Target Intensity", targetIntensity)
ac.debug("Wheelspin Smooth", wheelspinSmooth)
local car = ac.accessCarPhysics()
local active = false

function script.update(dt)
    if car.handbrake > 0.1 and not active then
        active = true
        car.clutch = 0.5
    end

    if car.handbrake <= 0.1 then
        active = false
    end
end

------------------------------------------------------
-- LIFT OFF OSCILLATION
------------------------------------------------------

local liftOsc =
(
    math.sin(ac.getSim().gameTime * 50) * 0.7 +
    math.sin(ac.getSim().gameTime * 70) * 0.3
)
* liftKick
* 600

liftKick =
    liftKick * math.exp(-dt * 4)

vibrationTorque =
    torqueOsc +
    liftOsc +
    shiftTorque

    ------------------------------------------------------
    -- LAUNCH CONTROL
    ------------------------------------------------------

    local launchMode =
        launchEnabled
        and car.speedKmh < 30
        and car.clutch < 0.8
        and car.gas > 0.9

    if launchMode then

        local error =
            car.rpm - 6500

        if error > 0 then
            launchTorque =
                -error * 1
        end

    end

    ------------------------------------------------------
    -- MODOS DE MAPA: TURBO + ALS
    ------------------------------------------------------

    local m = MODOS[modo]
    local alsOn = m.als > 0

    -- Detección de cambio de marcha
    if p.targetGear ~= -1 then
        tCambio = TIEMPO_POST_CAMBIO
    else
        tCambio = math.max(tCambio - dt, 0)
    end
    local enCambio = alsOn and tCambio > 0

    -- Antilag al soltar
    local alsActivo = alsOn and p.gas < GAS_SUELTO and p.rpm > RPM_MIN

    local retener = enCambio or alsActivo
    if retener ~= reteniendo then
        aplicarLag(retener)
        reteniendo = retener
    end

    ac.overrideGasInput(alsActivo and GAS_ALS_MAX * m.als or math.huge)

    -- Modo disponible para el tablero del auto (SCRIPT_0 = 1 ROAD, 2 STAGE)
    p.controllerInputs[0] = modo

    ------------------------------------------------------
    -- TORQUE FINAL
    ------------------------------------------------------

    local totalTorque =
        vibrationTorque +
        launchTorque +
        handbrakeTorque

    ac.setExtraTorque(totalTorque)

    ------------------------------------------------------
    -- DEBUG
    ------------------------------------------------------

    local frontSpeed =
        (car.wheels[0].angularSpeed
        + car.wheels[1].angularSpeed) * 0.5

    local rearSpeed =
        (car.wheels[2].angularSpeed
        + car.wheels[3].angularSpeed) * 0.5

    local diffSpeed =
        math.abs(frontSpeed - rearSpeed)

    local estimatedLock =
        1 - math.saturate(diffSpeed / 20)

    estimatedLock = estimatedLock * 100

    ac.debug("Launch", launchEnabled and 1 or 0)

    ac.debug("MODO", m.nombre)
    ac.debug("turbo %", m.turbo * 100)
    ac.debug("ALS %", m.als * 100)
    ac.debug("ALS activo", alsActivo)
    ac.debug("reteniendo turbo", retener)
    ac.debug("boost", p.turboBoost)

    ac.debug("Gear", car.gear)
    ac.debug("Accel Slip", accelSlip)
    ac.debug("Brake Slip", brakeSlip)

    ac.debug("Shift Active", shiftActive and 1 or 0)
    ac.debug("Shift Torque", shiftTorque)
    ac.debug("Wheelspin Osc", torqueOsc)

    ac.debug("Launch Torque", launchTorque)
    ac.debug("Handbrake", car.handbrake)
    ac.debug("Handbrake Torque", handbrakeTorque)

    ac.debug("Total Torque", totalTorque)
    ac.debug("Center Diff Slip", diffSpeed)
    ac.debug("Estimated Center Lock %", estimatedLock)

end

function script.reset()
    aplicarTurbo()
    aplicarLag(false)
    reteniendo = false
    tCambio = 0
    ac.overrideGasInput(math.huge)
end

return true
