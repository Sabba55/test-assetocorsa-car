local hbOn = ui.MediaPlayer()
hbOn:setSource('./hb_on1.wav')
hbOn:setVolume(0.15)

local hbOff = ui.MediaPlayer()
hbOff:setSource('./hb_off1.wav')
hbOff:setVolume(0.05)

local gearSound = ui.MediaPlayer()
gearSound:setSource('./gear_reject.wav')
gearSound:setVolume(0.15)

local wasHB = false
local prevGear = car.gear
local cooldown = 0
local delayTimer = -1

function update(dt)

  --------------------------------------------------
  -- HANDBRAKE
  --------------------------------------------------

  local hb = car.handbrake > 0.1

  if hb and not wasHB then
    hbOn:play()
  end

  if not hb and wasHB then
    hbOff:play()
  end

  wasHB = hb

  --------------------------------------------------
  -- DOWNSHIFT SOUND
  --------------------------------------------------

  cooldown = math.max(0, cooldown - dt)

  local condition =
      car.gear > 0 and
    car.speedKmh > 25 and
      car.brake > 0.8 and
      car.gas < 0.2 and
      cooldown <= 0

  if condition then
    delayTimer = 0.01
    cooldown = 0.02
  end

if car.gas > 0.1 then
    gearSound:setVolume(0)
else
    gearSound:setVolume(0.15)
end

if delayTimer >= 0 then
    delayTimer = delayTimer - dt

    if delayTimer <= 0 then
        gearSound:play()
        delayTimer = -1
    end
end

  prevGear = car.gear

  --------------------------------------------------
  -- DEBUG
  --------------------------------------------------

  ac.debug("Gear", car.gear)
  ac.debug("Brake", car.brake)
  ac.debug("RPM", car.rpm)
  ac.debug("HB", hb and 1 or 0)
  ac.debug("MediaPlayer", tostring(gearSound))
end