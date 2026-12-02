local hbOn = ui.MediaPlayer()
hbOn:setSource('./hb_on1.wav')
hbOn:setVolume(0.2)
local hbOff = ui.MediaPlayer()
hbOff:setSource('./hb_off1.wav')
hbOff:setVolume(0.2)
local wasHB = false

function update(dt)

  local hb = car.handbrake > 0.1

  if hb and not wasHB then
    hbOn:play()
  end

  if not hb and wasHB then
    hbOff:play()
  end

  wasHB = hb

end