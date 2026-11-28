-- net.lua: обёртка над интернет-картой для MyOS
local net = {}

local function getInternet()
  local addr = component.list("internet")()
  if not addr then
    error("Интернет-карта не найдена!")
  end
  return component.proxy(addr)
end

-- HTTP(S)-запрос. Возвращает таблицу {body = "..."} или nil + ошибка
function net.request(url, data, headers, method)
  local inet = getInternet()
  if inet.isHttpEnabled and not inet.isHttpEnabled() then
    return nil, "HTTP отключён в настройках сервера"
  end

  local ok, handle, err = pcall(inet.request, url, data, headers, method)
  if not ok or not handle then
    return nil, err or "не удалось выполнить запрос"
  end

  local body = {}
  for chunk in handle do
    table.insert(body, chunk)
  end
  return { body = table.concat(body) }, nil
end

-- TCP-сокет с блокирующим чтением
function net.open(address, port)
  local inet = getInternet()
  if inet.isTcpEnabled and not inet.isTcpEnabled() then
    return nil, "TCP отключён в настройках сервера"
  end

  local socket, err = inet.connect(address, port)
  if not socket then
    return nil, err or "не удалось подключиться"
  end

  local sock = {}

  function sock:read(n)
    n = n or 1
    local buffer = ""
    while #buffer < n do
      local chunk = socket.read(n - #buffer)
      if chunk and #chunk > 0 then
        buffer = buffer .. chunk
      else
        computer.pullSignal(0.05)
      end
    end
    return buffer
  end

  function sock:readLine()
    local line = ""
    while true do
      local chunk = socket.read(1)
      if chunk and #chunk > 0 then
        line = line .. chunk
        if line:sub(-1) == "\n" then
          return line:sub(1, -2)
        end
      else
        computer.pullSignal(0.05)
      end
    end
  end

  function sock:write(data)
    return socket.write(data)
  end

  function sock:close()
    socket.close()
  end

  return sock
end

return net
