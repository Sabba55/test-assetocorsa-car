local p = ac.getCarPhysics()
local car = ac.getCar()

local refLock = 200000 -- valor observado con centro completamente acoplado

function script.update(dt)

  local front =
      math.abs(p.wheels[0].driveTorque +
               p.wheels[1].driveTorque)

  local rear =
      math.abs(p.wheels[2].driveTorque +
               p.wheels[3].driveTorque)

  local transfer = (front + rear) * 0.5

  local lockPercent =
      math.min(100,
      math.max(0,
      (transfer / refLock) * 100))

  ac.debug("Handbrake", car.handbrake)
  ac.debug("Gas", car.gas)
ac.debug("Desacople %",
    (1 - car.handbrake) * 100)
  ac.debug("Front", front)
  ac.debug("Rear", rear)

  ac.debug("Transfer", transfer)

  ac.debug("Bloqueo Efectivo %", lockPercent)

end