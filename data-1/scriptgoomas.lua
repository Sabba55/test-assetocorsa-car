-- data/script.lua (prueba de dos métodos)

local MODO = 'hub'        -- 'hub' = fuerza en el buje, 'grip' = override de superficie
local CARGA_MAX = 3000    -- Newtons por rueda (modo hub)
local GRIP_TEST = 0.3     -- valor extremo para notar el efecto (modo grip)

local p = ac.accessCarPhysics()
local T = ac.SurfaceExtendedType
local errores = {}
local gMax = 0

local function probar(nombre, fn)
  if errores[nombre] then return end
  local ok, err = pcall(fn)
  if not ok then
    errores[nombre] = true
    ac.log('ERROR ' .. nombre .. ': ' .. tostring(err))
    ac.debug('ERROR ' .. nombre, tostring(err))
  end
end

local function esAsfalto(w)
  local t = w.surfaceExtendedType
  return (t == T.Base or t == T.Kerb) and w.surfaceGrip >= 0.9
end

function script.update(dt)
  local activo = not car.extraA   -- Extra A apaga el efecto
  ac.debug('0 modo', MODO)
  ac.debug('0 activo', activo)

  for i = 0, 3 do
    local w = p.wheels[i]
    local asfalto = esAsfalto(w)
    ac.debug('R' .. i .. ' tipo', w.surfaceExtendedType)
    ac.debug('R' .. i .. ' asfalto', asfalto)

    if activo and asfalto then
      if MODO == 'hub' then
        probar('hub R' .. i, function()
          ac.addHubForce(i, car.wheels[i].position, vec3(0, -CARGA_MAX, 0))
        end)
      elseif MODO == 'grip' then
        probar('grip R' .. i, function()
          local s = ac.getCarWheelSurface(i)
          ac.debug('R' .. i .. ' grip antes', s.grip)
          s.grip = GRIP_TEST
        end)
      end
    end
  end

  probar('g', function()
    local g = math.abs(p.gForces.x)
    if g > gMax then gMax = g end
    ac.debug('1 g lateral', g)
    ac.debug('1 g MAX', gMax)
  end)
end

function script.reset()
  gMax = 0
end