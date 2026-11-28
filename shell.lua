-- shell.lua: простейшая консоль MyOS
local shell = {}

function shell.start(gpu, net)
  local w, h = gpu.getResolution()
  local y = 5
  local function prompt()
    gpu.setForeground(0x5CC9E6)
    gpu.set(2, y, "> ")
    gpu.setForeground(0xFFFFFF)
  end

  gpu.set(2, 4, "Система готова. Команды: help, net, ping, exit")
  prompt()

  local line = ""
  while true do
    local event, _, char, code = computer.pullSignal()
    if event == "key_down" then
      if code == 28 then -- Enter
        local cmd = line
        line = ""
        y = y + 1
        if cmd == "help" then
          gpu.set(2, y, "help  net <url>  ping  exit")
          y = y + 1
        elseif cmd:match("^net ") then
          local url = cmd:sub(5)
          local resp, err = net.request(url)
          if resp then
            gpu.set(2, y, ("Ответ: %s"):format(resp.body:sub(1, w - 4)))
          else
            gpu.set(2, y, "Ошибка: " .. tostring(err))
          end
          y = y + 1
        elseif cmd == "ping" then
          local resp, err = net.request("https://api.github.com/zen")
          gpu.set(2, y, resp and "Сеть работает!" or ("Нет сети: " .. tostring(err)))
          y = y + 1
        elseif cmd == "exit" then
          gpu.set(2, y, "Выключение...")
          computer.shutdown()
        elseif #cmd > 0 then
          gpu.set(2, y, "Неизвестная команда")
          y = y + 1
        end
        if y >= h - 1 then y = h - 2 end
        prompt()
      elseif code == 14 then -- Backspace
        line = line:sub(1, -2)
        gpu.set(4, y, string.rep(" ", w - 4))
        gpu.set(4, y, line)
      elseif char and char ~= "" and code ~= 0 then
        if #line < w - 4 then
          line = line .. char
          gpu.set(4, y, line)
        end
      end
    end
  end
end

return shell
