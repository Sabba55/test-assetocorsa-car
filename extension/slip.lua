local gravel = ui.MediaPlayer()
gravel:setSource('./normal.wav')
gravel:setLooping(true)
gravel:setVolume(0)

local gravelSlip = ui.MediaPlayer()
gravelSlip:setSource('./slip.wav')
gravelSlip:setLooping(true)
gravelSlip:setVolume(0)

gravel:play()
gravelSlip:play()

local currentGravelVolume = 0
local currentSlipVolume = 0

local function clamp(x, minVal, maxVal)
    return math.max(minVal, math.min(maxVal, x))
end

function update(dt)

    local sim = ac.getSim()

    if sim.isPaused then
        gravel:setVolume(0)
        gravelSlip:setVolume(0)
        return
    end

    ---------------------------------------------------
    -- SONIDO SOLO EN EL INTERIOR DEL AUTO
    ---------------------------------------------------

    local isInteriorCamera = sim.cameraMode == ac.CameraMode.Cockpit

    if not isInteriorCamera then
        currentGravelVolume = 0
        currentSlipVolume = 0
        gravel:setVolume(0)
        gravelSlip:setVolume(0)
        return
    end

    local gravelVolume = 0
    local gravelSlipVolume = 0

    ---------------------------------------------------
    -- COMPROBAR SI ESTA SOBRE GRAVA
    ---------------------------------------------------

    local onGravel = false

    for i = 0, 3 do
        if car.wheels[i].surfaceType == 1
        and car.wheels[i].load > 150 then
            onGravel = true
            break
        end
    end

    ---------------------------------------------------
    -- CALCULAR VOLUMENES SOLO SI ESTA SOBRE GRAVA
    ---------------------------------------------------

    if onGravel and car.speedKmh >= 5 then

        -- Mayor slip de las ruedas apoyadas
local maxSlip = 0

for i = 0, 3 do

    if car.wheels[i].load > 150 then

        local slip = math.abs(car.wheels[i].ndSlip)

        if slip > maxSlip then
            maxSlip = slip
        end

    end

end

        ---------------------------------------------------
        -- FACTOR DE VELOCIDAD
        ---------------------------------------------------

        local speedFactor = clamp(
            (car.speedKmh - 15) / 45,
            0,
            1
        )

        ---------------------------------------------------
        -- FACTOR DE SLIP
        ---------------------------------------------------
local minSlip = 0.3      -- Empieza a sonar el slip
local maxSlipValue = 2.00  -- Volumen máximo del slip

local slipFactor = clamp(
    (maxSlip - minSlip) /
    (maxSlipValue - minSlip),
    0,
    1
)

-- Hace que el slip sea más sensible
slipFactor = math.pow(slipFactor, 0.6)
        ---------------------------------------------------
        -- VOLUMENES MAXIMOS
        ---------------------------------------------------

        local gravelMaxVolume = 0.06
        local slipMaxVolume = 0.1

        ---------------------------------------------------
        -- CALCULAR VOLUMENES
        ---------------------------------------------------

        gravelVolume =
            (1 - slipFactor) *
            speedFactor *
            gravelMaxVolume

        gravelSlipVolume =
            slipFactor *
            slipMaxVolume

        ---------------------------------------------------
        -- DEBUG
        ---------------------------------------------------

        ac.debug("Speed KMH", car.speedKmh)
        ac.debug("On Gravel", onGravel)
        ac.debug("Max Slip", maxSlip)
        ac.debug("Slip Factor", slipFactor)
        ac.debug("Speed Factor", speedFactor)
        ac.debug("Gravel Volume", gravelVolume)
        ac.debug("Slip Volume", gravelSlipVolume)
        ac.debug("ND Slip", maxSlip)

    end

    ---------------------------------------------------
    -- FADE IN / FADE OUT
    ---------------------------------------------------

    local fadeSpeed = 20

    currentGravelVolume =
        currentGravelVolume +
        (gravelVolume - currentGravelVolume) *
        dt * fadeSpeed

    currentSlipVolume =
        currentSlipVolume +
        (gravelSlipVolume - currentSlipVolume) *
        dt * fadeSpeed

    ---------------------------------------------------
    -- APLICAR VOLUMENES
    ---------------------------------------------------

    gravel:setVolume(currentGravelVolume)
    gravelSlip:setVolume(currentSlipVolume)

end