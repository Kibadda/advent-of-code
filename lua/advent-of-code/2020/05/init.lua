--- @class AOCDay202005: AOCDay
--- @field input string[]
local M = require("advent-of-code.AOCDay"):new("2020", "05")

function M:solver(pass)
  local bstring = pass:gsub("B", "1"):gsub("F", "0"):gsub("R", "1"):gsub("L", "0")
  local row = tonumber(bstring:sub(1, 7), 2)
  local col = tonumber(bstring:sub(8), 2)

  return { row = row, col = col, id = 8 * row + col }
end

function M:solve1()
  return table.reduce(self.input, 0, function(max, pass)
    return math.max(max, self:solver(pass).id)
  end)
end

function M:solve2()
  local taken = {}

  for _, pass in ipairs(self.input) do
    local data = self:solver(pass)

    taken[data.row .. "|" .. data.col] = data.id
  end

  local free = {}

  for i = 0, 127 do
    for j = 0, 7 do
      if not taken[i .. "|" .. j] then
        table.insert(free, i * 8 + j)
      end
    end
  end

  local ids = table.switch(taken)

  for _, id in ipairs(free) do
    if ids[id - 1] and ids[id + 1] then
      return id
    end
  end
end

M:run()
