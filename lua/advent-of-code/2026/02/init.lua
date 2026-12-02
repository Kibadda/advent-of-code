--- @class AOCDay202602: AOCDay
--- @field input string[]
local M = require("advent-of-code.AOCDay"):new("2026", "02")

--- @param lines string[]
function M:parse(lines)
  self.input = lines[1]:to_list()
end

function M:solver()
  local pattern = { "o", "y", "g", "b", "v", "r" }
  return table.reduce(self.input, 0, function(distance, instruction)
    local step = table.find(pattern, instruction)

    for _ = 1, step do
      table.insert(pattern, table.remove(pattern, 1))
    end

    return distance + step
  end)
end

function M:solve1()
  return self:solver()
end

function M:solve2()
  local map = { r = 1, v = 2, b = 3, g = 4, y = 5, o = 6 }

  table.sort(self.input, function(a, b)
    return map[a] < map[b]
  end)

  return self:solver()
end

M:run()
