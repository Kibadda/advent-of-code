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

local grid = { {} }
local lookup = {}

function M:solver(start, travel)
  start = start or 1
  travel = travel or 1

  for i, connections in pairs(self.input) do
    for _, connection in ipairs(connections) do
      self.input[connection] = self.input[connection] or {}
      table.insert(self.input[connection], i)
      self.input[connection] = table.keys(table.frequencies(self.input[connection]))
      table.sort(self.input[connection])
    end
  end

  local edges = { [2] = 0, [3] = 0, [4] = 0 }
  local starts = {}
  for i, connections in pairs(self.input) do
    local n = table.count(connections)
    edges[n] = edges[n] + 1

    if n == 2 then
      table.insert(starts, i)
    end
  end

  local function unused(connections)
    return table.filter(connections, function(c)
      return not lookup[c]
    end)
  end

  local size = math.sqrt(edges[2] + edges[3] + edges[4])

  local current = starts[start]
  local i = 1
  local j = 1
  local dj = 1
  while true do
    grid[i][j] = current
    lookup[current] = V(i, j)

    local possibilities = unused(self.input[current])

    if #possibilities == 0 then
      break
    end

    if current == starts[start] then
      current = self.input[starts[start]][travel]
      j = j + dj
    elseif #possibilities == 1 then
      current = possibilities[1]
      if i < size then
        i = i + 1
        grid[i] = {}
        dj = dj * -1
      else
        j = j + dj
      end
    else
      local a = #self.input[possibilities[1]]
      local ap = #unused(self.input[possibilities[1]])
      local b = #self.input[possibilities[2]]
      local bp = #unused(self.input[possibilities[2]])

      if i == size - 1 and (a == 2 or b == 2) then
        current = a == 2 and possibilities[2] or possibilities[1]
      elseif ap == bp then
        if a > b then
          current = possibilities[1]
        else
          current = possibilities[2]
        end
      elseif ap < bp then
        current = possibilities[1]
      else
        current = possibilities[2]
      end

      j = j + dj
    end
  end
end

function M:solve1()
  self:solver()

  local middle = math.ceil(#grid / 2)

  return grid[middle][middle]
end

function M:solve2()
  local p1 = V(47, 30)
  local p2 = V(29, 59)
  local p3 = V(56, 35)

  for i = 1, 4 do
    for j = 1, 2 do
      grid = { {} }
      lookup = {}
      self:solver(i, j)

      local d1 = p1:distance(lookup[1])
      local d2 = p2:distance(lookup[2])
      local d3 = p3:distance(lookup[3])

      if d1 == d2 and d2 == d3 then
        local p = lookup[2026] + (p1 - lookup[1])
        return p.x .. "," .. p.y
      end
    end
  end
end

M:run()
