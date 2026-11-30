local component = require("component")
local event = require("event")
local thread = require("thread")
local term = require("term")

if not component.isAvailable("modem") then
  print("Нет сетевой карты!")
  return
end
local modem = component.modem

local port, nick = ...
if not port or not tonumber(port) then
  io.write("Порт (1-65535): ")
  port = tonumber((term.read() or ""):match("^%s*(%d+)"))
end
if not nick then
  io.write("Твоё имя: ")
  nick = (term.read() or ""):gsub("%s+", "")
end
port = tonumber(port)
if not port or port < 1 or port > 65535 then
  print("Неверный порт!")
  return
end

modem.open(port)
term.clear()
print("Чат открыт на порту " .. port .. ". Ты — " .. nick .. ". 'exit' — выход.")

thread.create(function()
  while true do
    local _, _, from, p, _, sender, msg = event.pull("modem_message")
    if p == port then
      print("<" .. tostring(sender) .. "> " .. tostring(msg))
      io.write("> ")
    end
  end
end)

while true do
  io.write("> ")
  local line = term.read()
  if line == nil then break end
  line = (line:gsub("%s+$", "")):gsub("^%s+", "")
  if line == "exit" then break end
  if line ~= "" then
    modem.broadcast(port, nick, line)
  end
end

modem.close(port)
print("Чат закрыт.")

