-- net.lua — сетевой модуль на компоненте modem
local component = require("component")
local event     = require("event")

local M = {}

local modem
if component.isAvailable("tunnel") then
  modem = component.tunnel
elseif component.isAvailable("modem") then
  modem = component.modem
  modem.open(2412) -- наш служебный порт
end

function M.getAddress()
  if not modem then return nil end
  local addr = modem.address
  return type(addr) == "string" and addr:sub(1, 8) or "?"
end

function M.isAvailable() return modem ~= nil end

-- отправить сообщение: broadcast или конкретному адресату
function M.send(target, msg)
  if not modem then return false, "нет модема" end
  if component.isAvailable("tunnel") then
    modem.send(msg)
  else
    modem.send(target or nil, 2412, msg)
  end
  return true
end

-- подписка на входящие сообщения: callback(port, sender, message)
function M.listen(cb)
  event.listen("modem_message", function(_, _, remote, port, _, _, msg)
    pcall(cb, port, remote, msg)
  end)
end

return M
