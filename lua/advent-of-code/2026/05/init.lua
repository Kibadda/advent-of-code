--- @class AOCDay202605: AOCDay
--- @field input (fun(num: integer): integer)[]
local M = require("advent-of-code.AOCDay"):new("2026", "05")

--- @param lines string[]
function M:parse(lines)
  lines[1]:gsub("%[[^%]]+%]", function(a)
    --- @cast a string
    a = a:sub(2, -2)

    if a == "oct" then
      table.insert(self.input, function(num)
        local new = 0

        for i = 0, math.huge do
          if num == 0 then
            break
          end

          new = new + math.pow(10, i) * (num % 8)
          num = math.floor(num / 8)
        end

        return new
      end)
    elseif a == "bksp" then
      table.insert(self.input, function(num)
        return math.floor(num / 10)
      end)
    elseif a:at(1) == "*" then
      local mul = tonumber(a:sub(2))
      table.insert(self.input, function(num)
        return num * mul
      end)
    elseif a:at(1) == "/" then
      local div = tonumber(a:sub(2))
      table.insert(self.input, function(num)
        return math.floor(num / div)
      end)
    elseif a:find "-" then
      local ints = a:only_ints()
      table.insert(self.input, function(num)
        local new = tostring(num):gsub(ints[1], ints[2])
        return tonumber(new)
      end)
    else
      table.insert(self.input, function(num)
        return num * 10 + tonumber(a)
      end)
    end
  end)
end

local function generate(functions, amount)
  local all = {}

  treesearch {
    start = {},
    depth = false,
    exit = function(current)
      if #current == amount then
        table.insert(all, current)
      end
    end,
    step = function(current)
      if #current == amount then
        return {}
      end

      local steps = {}

      for _, fun in ipairs(functions) do
        local n = table.deepcopy(current)
        table.insert(n, fun)
        table.insert(steps, n)
      end

      return steps
    end,
  }

  return all
end

function M:solve1()
  local list = {}

  for i = 1, 3 do
    for _, funs in ipairs(generate(self.input, i)) do
      list[table.reduce(funs, 0, function(time, fun)
        return fun(time)
      end)] = true
    end
  end

  return table.sum(table.keys(list))
end

function M:solve2()
  local list = {}

  treesearch {
    depth = false,
    start = 0,
    exit = function()
      return false
    end,
    step = function(current)
      local steps = {}

      for _, fun in ipairs(self.input) do
        local n = fun(current)

        if tostring(n):len() <= 4 and not list[n] then
          table.insert(steps, n)
          list[n] = true
        end
      end

      return steps
    end,
  }

  return table.sum(table.keys(list))
end

M:run()
