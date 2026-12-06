--- @class AOCDay202606: AOCDay
--- @field input table<integer, integer[]>
local M = require("advent-of-code.AOCDay"):new("2026", "06")

--- @param lines string[]
function M:parse(lines)
  for _, line in ipairs(lines) do
    local ints = line:only_ints()
    self.input[ints[1]] = { unpack(ints, 2) }
  end
end

function M:solve1()
  for i, connections in pairs(self.input) do
    for _, connection in ipairs(connections) do
      table.insert(self.input[connection], i)
      table.sort(self.input[connection])
    end
  end

  local edges = { [2] = 0, [3] = 0, [4] = 0 }
  local start
  for i, connections in pairs(self.input) do
    local n = table.count(connections)
    edges[n] = edges[n] + 1

    if not start and n == 2 then
      start = i
    end
  end

  local lookup = {}
  local grid = {}

  local current = start
  local i = 1
  local j = 1
  local dj = 1
  while true do
    grid[i][j] = current
    lookup[current] = { i, j }

    -- if i == 21 and j == 21 then
    --   return current
    -- end
    --
    -- if i == 41 and j == 41 then
    --   break
    -- end
    --
    -- if i % 2 == 1 then
    --   if j == 41 then
    --     i = i + 1
    --   else
    --     j = j + 1
    --   end
    -- else
    --   if j == 1 then
    --     i = i + 1
    --   else
    --     j = j - 1
    --   end
    -- end

    if i == 1 and j == 1 then
      current = self.input[current][1]
      j = j + dj
    elseif i == 21 and j == 21 then
      print(current)
      -- break
    else
      local possibilities = table.filter(self.input[current], function(p)
        return not lookup[p]
      end)

      if #possibilities == 0 then
        break
      end

      if #possibilities == 1 then
        current = possibilities[1]
        if i < 41 then
          i = i + 1
          grid[i] = {}
          dj = dj * -1
        end
      else
        local a = self.input[possibilities[1]]
        local b = self.input[possibilities[2]]

        j = j + dj
      end
    end
  end

  return current
end

function M:solve2()
  --
end

M:run()
