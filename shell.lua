-- shell.lua — простая командная оболочка
local computer = require("computer")
local shell = {}

local BANNER = [[
Команды:
  help          — список команд
  ls            — файлы в текущей папке
  cat <файл>    — показать файл
  ping          — проверить сеть
  msg <текст>   — отправить сообщение в сеть
  uptime        — время работы системы
  exit          — выход
]]

function shell.run()
  print(BANNER)
  while true do
    io.write("shkaf> ")
    local line = io.read()
    if not line then return end
    local cmd, arg = line:match("^(%S+)%s*(.*)$")
    if cmd == "exit" or cmd == "quit" then
      return
    elseif cmd == "help" then
      print(BANNER)
    elseif cmd == "ls" then
      local fs = require("filesystem")
      local path = shell.cwd or "/"
      for f in fs.list(path) do print(f) end
    elseif cmd == "cat" then
      if arg and #arg > 0 then
        local f = io.open(arg, "r")
        if f then print(f:read("*a")) f:close() else print("нет такого файла") end
      else
        print("использование: cat <файл>")
      end
    elseif cmd == "ping" then
      if _G.net and _G.net.isAvailable() then
        print("сеть: ок, узел " .. tostring(_G.net.getAddress()))
      else
        print("сеть: недоступна")
      end
    elseif cmd == "msg" then
      if _G.net and #arg > 0 then
        _G.net.send(nil, arg)
        print("отправлено: " .. arg)
      else
        print("использование: msg <текст>")
      end
    elseif cmd == "uptime" then
      print(string.format("система работает %.1f сек", computer.uptime()))
    elseif cmd and #cmd > 0 then
      print("неизвестная команда: " .. cmd .. " (help — список)")
    end
  end
end

return shell
