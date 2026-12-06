--- @class AOCDay202604: AOCDay
--- @field input string[]
local M = require("advent-of-code.AOCDay"):new("2026", "04")

local function check(pattern, barcode)
  local i = #pattern
  local p = pattern:at(#pattern)
  while i <= #barcode do
    local c = barcode:at(i)
    if c ~= "?" and c ~= p then
      return false
    end
    i = i + #pattern
  end
  return true
end

local function search(barcode)
  return treesearch {
    start = "",
    depth = false,
    exit = function(current)
      print(#current)
      if #current == 0 then
        return false
      end

      local i = 1

      for _, char in cycle(current:to_list()) do
        if i > #barcode then
          return true
        end

        if barcode:at(i) ~= "?" and barcode:at(i) ~= char then
          return false
        end
        i = i + 1
      end
    end,
    step = function(current)
      local steps = {}

      local char = barcode:at(#current + 1)

      if char ~= "?" then
        table.insert(steps, current .. char)
      else
        for _, c in ipairs { "r", "o", "y", "g", "b", "v" } do
          table.insert(steps, current .. c)
        end
      end

      return steps
    end,
  }
end

function M:solve1()
  return table.reduce(self.input, 0, function(sum, barcode)
    return sum + #search(barcode)
  end)
end

function M:solve2()
  return #search(table.concat(self.input))
end

M:run()
