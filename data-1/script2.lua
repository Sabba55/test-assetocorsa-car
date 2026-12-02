--========================================================
-- RALLY PACK + HANDBRAKE OVERTORQUE
-- Wheelspin + Braking + Gearshift (avanzado)
-- Launch Control (EXTRA A)
-- Anti-Lag / Stage Mode (EXTRA B)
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

local launchEnabled = false
local prevExtraA = false

----------------------------------------------------------
-- ANTI-LAG
----------------------------------------------------------

local antiLagEnabled = false
local prevExtraB = false

local heldBoost = 0
local peakBoost = 0

local retentionFactor = 0.88
local releaseSpeed = 0.12
local maxSafeBoost = 0.90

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

        if car.extraA then
            launchEnabled = not launchEnabled

            ac.setMessage(
                launchEnabled
                and "LAUNCH ON"
                or "LAUNCH OFF"
            )
        end
    end

    ------------------------------------------------------
    -- EXTRA B = STAGE MODE
    ------------------------------------------------------

    if car.extraB ~= prevExtraB then
        prevExtraB = car.extraB

        if car.extraB then
            antiLagEnabled = not antiLagEnabled

            ac.setMessage(
                antiLagEnabled
                and "STAGE MODE"
                or "ROAD MODE"
            )
        end
    end

    ------------------------------------------------------
    -- VARIABLES
    ------------------------------------------------------

    local vibrationTorque = 0
    local launchTorque = 0
    local antiLagTorque = 0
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
    -- ANTI-LAG
    ------------------------------------------------------

    if antiLagEnabled then

        if car.gas > 0.2 then

            peakBoost =
                math.max(
                    peakBoost,
                    car.turboBoost
                )

        end

        local antiLag =
            car.rpm > 10
            and car.rpm < 7400
            and car.gas < 0.12
            and car.gear >= 1
            and car.speedKmh > 0

        if car.gas > 0.15 then

            ac.overrideTurboBoost(
                0,
                nil
            )

            heldBoost =
                math.lerp(
                    heldBoost,
                    0,
                    dt * 0.25
                )

        elseif antiLag then

            data.gas =
                math.max(
                    data.gas or 0,
                    0.1
                )

            data.rpm =
                car.rpm +
                math.random(-40, 40)

            antiLagTorque = 20

            local retainedBoost =
                peakBoost *
                retentionFactor

            heldBoost =
                math.lerp(
                    heldBoost,
                    retainedBoost,
                    dt * 8
                )

            heldBoost =
                math.min(
                    heldBoost,
                    maxSafeBoost
                )

            ac.overrideTurboBoost(
                0,
                heldBoost,
                heldBoost
            )

        else

            ac.overrideTurboBoost(
                0,
                nil
            )

            heldBoost =
                math.lerp(
                    heldBoost,
                    0,
                    dt * releaseSpeed
                )

        end

        peakBoost =
            math.lerp(
                peakBoost,
                car.turboBoost,
                dt * 0.3
            )

        data.controllerInputs[0] =
            antiLag and 1 or 0

    else

        ac.overrideTurboBoost(
            0,
            0,
            0
        )

        heldBoost = 0
        peakBoost = 0

        data.controllerInputs[0] = 0

    end

    ------------------------------------------------------
    -- TORQUE FINAL
    ------------------------------------------------------

    local totalTorque =
        vibrationTorque +
        launchTorque +
        antiLagTorque +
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
    ac.debug("ALS", antiLagEnabled and 1 or 0)
    ac.debug("Turbo Held", heldBoost)

    ac.debug("Gear", car.gear)
    ac.debug("Accel Slip", accelSlip)
    ac.debug("Brake Slip", brakeSlip)

    ac.debug("Shift Active", shiftActive and 1 or 0)
    ac.debug("Shift Torque", shiftTorque)
    ac.debug("Wheelspin Osc", torqueOsc)

    ac.debug("Launch Torque", launchTorque)
    ac.debug("ALS Torque", antiLagTorque)
    ac.debug("Handbrake", car.handbrake)
    ac.debug("Handbrake Torque", handbrakeTorque)

    ac.debug("Total Torque", totalTorque)
    ac.debug("Center Diff Slip", diffSpeed)
    ac.debug("Estimated Center Lock %", estimatedLock)

end

return true
