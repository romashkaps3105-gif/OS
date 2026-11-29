-- init.lua — точка входа мини-ОС "ShkafOS"
local component = require("component")
local computer  = require("computer")
local gpu = component.gpu

gpu.setBackground(0x0E0E14)
gpu.fill(1, 1, gpu.getResolution(), 1, " ")
print("===================================")
print("  ShkafOS v1.0  (тактическая сборка)")
print("===================================")
print("Загрузка модулей...")

local ok, net = pcall(require, "net")
if ok then
  _G.net = net
  print("  net    : ok, адрес " .. (net.getAddress() or "?"))
else
  print("  net    : недоступен (" .. tostring(net) .. ")")
end

print("Готово. Запуск оболочки...")
local shell = require("shell")
shell.run()

-- на случай выхода из шелла
print("ShkafOS остановлен.")
