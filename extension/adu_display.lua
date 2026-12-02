-- Effective screen aspect calibrated from in-car screenshots.
local SCREEN_ASPECT=1.74
local LAUNCH_GLYPHS={['0']={14,79,87,116,-2,-2,87.40625},['1']={270,81,87,111,-2,0,87.40625},['2']={526,79,87,113,-2,-2,87.40625},['3']={782,79,87,116,-2,-2,87.40625},['4']={1038,81,87,111,-2,0,87.40625},['5']={1294,82,87,113,-2,1,87.40625},['6']={1550,79,87,116,-2,-2,87.40625},['7']={1806,82,87,110,-2,1,87.40625},['8']={2062,79,87,116,-2,-2,87.40625},['9']={2318,79,87,117,-2,-2,87.40625},['N']={2574,79,112,113,-2,-2,112.296875},['R']={2830,79,112,113,-2,-2,112.296875},['-']={3086,136,54,56,-2,55,53.953125},['L']={3342,79,96,113,-2,-2,95.65625},['A']={3598,79,112,113,-2,-2,112.296875},['U']={3854,79,112,116,-2,-2,112.296875},['N']={14,335,112,113,-2,-2,112.296875},['C']={270,333,112,118,-2,-4,112.296875},['H']={526,335,112,113,-2,-2,112.296875},['%']={782,337,137,114,-2,0,137.34375}}
local GEAR_GLYPHS={['0']={16,81,83,112,0,0,83.40625},['1']={272,83,83,107,0,2,83.40625},['2']={528,81,83,109,0,0,83.40625},['3']={784,81,83,112,0,0,83.40625},['4']={1040,83,83,107,0,2,83.40625},['5']={1296,84,83,109,0,3,83.40625},['6']={1552,81,83,112,0,0,83.40625},['7']={1808,84,83,106,0,3,83.40625},['8']={2064,81,83,112,0,0,83.40625},['9']={2320,81,83,113,0,0,83.40625},['N']={2576,81,108,109,0,0,108.296875},['R']={2832,81,108,109,0,0,108.296875},['-']={3088,138,50,52,0,57,49.953125}}
local GEAR_CAP=109
local GLYPHS={['0']={16,82,83,111,0,1,83.40625},['1']={272,81,83,109,0,0,83.40625},['2']={528,82,83,108,0,1,83.40625},['3']={784,82,83,111,0,1,83.40625},['4']={1040,81,83,109,0,0,83.40625},['5']={1296,84,83,109,0,3,83.40625},['6']={1552,82,83,111,0,1,83.40625},['7']={1808,84,83,106,0,3,83.40625},['8']={2064,82,83,111,0,1,83.40625},['9']={2320,82,83,111,0,1,83.40625},['A']={2576,81,100,109,0,0,100.046875},['B']={2832,81,100,109,0,0,100.046875},['C']={3088,79,108,114,0,-2,108.296875},['D']={3344,81,108,109,0,0,108.296875},['E']={3600,81,100,109,0,0,100.046875},['F']={3856,81,92,109,0,0,91.65625},['G']={16,335,117,114,0,-2,116.703125},['H']={272,337,108,109,0,0,108.296875},['I']={528,337,42,109,0,0,41.703125},['J']={784,337,75,112,0,0,75.0},['K']={1040,337,100,109,0,0,100.046875},['L']={1296,337,83,109,0,0,83.40625},['M']={1552,337,125,109,0,0,124.953125},['N']={1808,337,108,109,0,0,108.296875},['O']={2064,335,117,114,0,-2,116.703125},['P']={2320,337,100,109,0,0,100.046875},['Q']={2576,335,117,120,0,-2,116.703125},['R']={2832,337,108,109,0,0,108.296875},['S']={3088,335,100,114,0,-2,100.046875},['T']={3344,337,92,109,0,0,91.65625},['U']={3600,337,108,112,0,0,108.296875},['V']={3856,337,100,109,0,0,100.046875},['W']={16,593,142,109,0,0,141.59375},['X']={272,593,100,109,0,0,100.046875},['Y']={528,593,100,109,0,0,100.046875},['Z']={784,593,92,109,0,0,91.65625},['a']={1040,621,83,84,0,28,83.40625},['b']={1296,593,83,112,0,0,83.40625},['c']={1552,621,75,84,0,28,75.0},['d']={1808,593,83,112,0,0,83.40625},['e']={2064,621,83,84,0,28,83.40625},['f']={2320,592,42,110,0,-1,41.703125},['g']={2576,621,83,113,0,28,83.40625},['h']={2832,593,83,109,0,0,83.40625},['i']={3088,593,33,109,0,0,33.296875},['j']={3341,593,36,142,-3,0,33.296875},['k']={3600,593,76,109,0,0,75.0},['l']={3856,593,33,109,0,0,33.296875},['m']={16,876,125,82,0,27,124.953125},['n']={272,876,83,82,0,27,83.40625},['o']={528,877,83,84,0,28,83.40625},['p']={784,876,83,115,0,27,83.40625},['q']={1040,877,83,114,0,28,83.40625},['r']={1296,877,50,81,0,28,49.953125},['s']={1552,877,75,84,0,28,75.0},['t']={1808,857,42,104,0,8,41.703125},['u']={2064,879,83,83,0,30,83.40625},['v']={2320,879,75,79,0,30,75.0},['w']={2576,879,108,79,0,30,108.296875},['x']={2832,879,75,79,0,30,75.0},['y']={3088,879,75,112,0,30,75.0},['z']={3344,879,75,79,0,30,75.0},[' ']={3600,958,42,0,0,109,41.703125},['.']={3856,942,42,16,0,93,41.703125},[':']={16,1135,42,79,0,30,41.703125},['-']={272,1167,50,47,0,62,49.953125},['/']={526,1105,45,112,-2,0,41.703125},['%']={784,1107,133,110,0,2,133.34375}}
local CAP=109
-- eRally: ROAD / LAUNCH / STAGE, reference-based variant.
local WHITE=rgbm(.86,.94,1,1)
local GREEN=rgbm(0,1,0,1)
local BLACK=rgbm(0,0,0,1)
local PANEL=rgbm(.045,.055,.065,1)
-- SS REMAIN needs a stage-distance source (km), not a lap-distance guess.
local STAGE_REMAINING_KM=nil
local function box(x,y,w,h,col)
 display.rect{pos=vec2(x*2048/600,426+y*1198/340),size=vec2(w*2048/600,h*1198/340),color=col}
end
local function label(v,x,y,w,h,col,center,bold)
 local glyphs=bold=='extra' and LAUNCH_GLYPHS or (bold and GEAR_GLYPHS or GLYPHS)
 local atlas=bold=='extra' and 'dash_assets/launch_extra.png' or (bold and 'dash_assets/gear_bold.png' or 'dash_assets/font.png')
 v=tostring(v);local advance=0
 for i=1,#v do local g=glyphs[v:sub(i,i)] or glyphs['-'];advance=advance+g[7] end
 local sy=h/(bold and GEAR_CAP or CAP);local sx=sy*(600/340)/SCREEN_ASPECT
 if advance*sx>w then local f=w/(advance*sx);sx=sx*f;sy=sy*f end
 if center then x=x+(w-advance*sx)/2 end
 for i=1,#v do
  local g=glyphs[v:sub(i,i)] or glyphs['-']
  if g[3]>0 and g[4]>0 then
   display.image{image=atlas,pos=vec2((x+g[5]*sx)*2048/600,426+(y+g[6]*sy)*1198/340),size=vec2(g[3]*sx*2048/600,g[4]*sy*1198/340),color=col or WHITE,uvStart=vec2(g[1]/4096,g[2]/1280),uvEnd=vec2((g[1]+g[3])/4096,(g[2]+g[4])/1280)}
  end
  x=x+g[7]*sx
 end
end
local function field(c,key)
 local ok,v=pcall(function()return c[key]end)
 if ok then return v end
end
local function number(c,key)
 local v=field(c,key);if type(v)=='number' and v==v then return v end
end
local function reading(c,key,fmt)
 local v=number(c,key);return v and string.format(fmt or '%.1f',v) or '--'
end
local function gear(c)
 if c.gear==-1 then return 'R' elseif c.gear==0 then return 'N' end
 return tostring(c.gear)
end

local function mapValue(c)
 local v=number(c,'fuelMap');return v and math.floor(v)+1 or '-'
end
local function smallField(title,value,x,y,w,h)
 label(title,x,y,w,14,WHITE,true)
 label(value,x,y+24,w,h or 39,WHITE,true)
end


local YELLOW=rgbm(.88,.9,.32,1)
local GREY=rgbm(.47,.51,.56,1)
local trip,elapsed=0,0
local LAUNCH_SETTING=6500 -- Label only.
local function outline(x,y,w,h,col)
 box(x,y,w,1,col);box(x,y+h,w,1,col);box(x,y,1,h,col);box(x+w,y,1,h,col)
end
local function timeText(t)
 local ms=math.floor(t*1000);return string.format('%02d:%02d.%03d',math.floor(ms/60000),math.floor(ms/1000)%60,ms%1000)
end
local function ignition(c)
 return (c.rpm or 0)>0 and 'Ignition-ON' or 'Ignition-OFF'
end
local function panel(title,value,x,y,w,h)
 outline(x,y,w,h,GREY);label(title,x+7,y+6,w-14,15,GREY)
 label(value,x+7,y+27,w-14,h-31,YELLOW,true)
end
local function rpmBar(c)
 for i=0,39 do
  local col=i<math.floor(math.min(8000,math.max(0,c.rpm or 0))/200) and GREEN or PANEL
  box(20+i*14,18,11,10,col)
 end
 for i=0,8 do label(i*1000,10+i*69,33,43,8,GREY,true) end
end
local function drawRoad(c)
 rpmBar(c)
 panel('Water',reading(c,'waterTemperature','%.0f')..' C  '..reading(c,'waterPressure','%.1f')..' bar',12,53,210,66)
 panel('Oil',reading(c,'oilTemperature','%.0f')..' C  '..reading(c,'oilPressure','%.1f')..' bar',12,119,210,66)
 outline(12,185,210,64,GREY);label('Fuel',19,191,110,15,GREY);label(reading(c,'fuel','%.0f')..' L',23,212,103,28,YELLOW,true)
 label('Ped',146,191,66,12,GREY,true)
 label(math.floor(math.max(0,math.min(1,c.gas or 0))*100)..'%',144,213,67,27,YELLOW,true)
 outline(12,249,210,72,rgbm(.3,.08,.08,1))
 outline(222,53,158,268,GREY)
 label(gear(c),230,67,45,39,GREEN,true,true)
 label(math.floor(c.rpm or 0),279,76,94,27,YELLOW,true)
 box(222,119,158,1,GREY)
 label('Map',230,127,59,13,GREY);label('Launch',294,127,80,13,GREY)
 label(mapValue(c),230,151,48,33,YELLOW,true)
 label(LAUNCH_SETTING,287,154,85,27,YELLOW,true)
 label((c.rpm or 0)>0 and 'IGN.ON' or 'IGN.OFF',230,252,141,17,YELLOW,true)
 label(timeText(elapsed),228,284,147,24,WHITE,true)
 panel('Speed',math.floor(math.abs(c.speedKmh or 0))..' Km/h',380,53,208,66)
 panel('Trip',string.format('%.2f Km',trip),380,119,208,66)
 panel('Exhaust',reading(c,'exhaustTemperature','%.0f')..' C',380,185,208,66)
 panel('Battery',reading(c,'batteryVoltage','%.1f')..' Volt',380,251,208,70)
end
local function warning(name)
 display.image{image='dash_assets/'..name..'.png',pos=vec2(158*2048/600,426+87*1198/340),size=vec2(284*2048/600,226*1198/340),color=rgbm(1,1,1,1)}
end
local function drawStage(c)
 local xs={12,111,181,284,390,588}
 for i=1,5 do outline(xs[i],13,xs[i+1]-xs[i],42,GREY) end
 label(mapValue(c),115,17,62,33,YELLOW,true)
 label(LAUNCH_SETTING,187,25,89,23,YELLOW,true)
 label(c.extraA and 'ON' or 'OFF',291,26,90,21,WHITE,true)
 label(timeText(elapsed),398,24,182,25,YELLOW,true)
 label(ignition(c),416,62,168,15,YELLOW,true)
 label(math.floor(c.rpm or 0),15,85,126,31,YELLOW)
 label(string.format('%.2f',trip),458,92,126,29,YELLOW,true)
 local rows={{'tWater','waterTemperature','%.0f'},{'pOil','oilPressure','%.1f'},{'tExh','exhaustTemperature','%.0f'},{'Battery','batteryVoltage','%.1f'},{'Fuel','fuel','%.0f'}}
 for i,v in ipairs(rows) do
  label(v[1],15,147+(i-1)*27,77,12,GREY)
  label(reading(c,v[2],v[3]),94,142+(i-1)*27,56,22,YELLOW,true)
 end
 local rpm=c.rpm or 0
 if rpm>=6000 then warning('green') end
 if rpm>=6200 then warning('orange') end
 if rpm>=6500 then warning('red') end
 label(gear(c),231,119,141,173,YELLOW,true,true)
end
function script.update(dt)
 local c=car;if not c then return end
 dt=math.max(0,dt or 0);elapsed=elapsed+dt;trip=trip+math.abs(c.speedKmh or 0)*dt/3600
 box(0,-426*340/1198,600,2048*340/1198,BLACK)
 if c.extraB then drawStage(c) else drawRoad(c) end
end
