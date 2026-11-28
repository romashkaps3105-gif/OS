-- init.lua: точка входа MyOS
local computer, component = computer, component

-- находим GPU и экран
local gpuAddr = component.list("gpu")()
local scrAddr = component.list("screen")()
if not gpuAddr or not scrAddr then
  error("Нет видеокарты или экрана!")
end

local gpu = component.proxy(gpuAddr)
gpu.bind(scrAddr)
local w, h = gpu.getResolution()
gpu.setBackground(0x1B1E24)
gpu.setForeground(0x5CC9E6)
gpu.fill(1, 1, w, h, " ")

gpu.set(2, 2, "MyOS v0.1")
gpu.set(2, 3, "booting...")

-- подключаем сетевую обёртку
local net = dofile("/system/net.lua")

-- подключаем консоль
local shell = dofile("/system/shell.lua")
shell.start(gpu, net)

-- если shell вернулся — главный цикл не даём умирать
while true do
  computer.pullSignal(0.5)
end
