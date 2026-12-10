--- @class AOCDay202609: AOCDay
--- @field input string[][]
local M = require("advent-of-code.AOCDay"):new("2026", "09")

--- @param lines string[]
function M:parse(lines)
  for _, line in ipairs(lines) do
    table.insert(self.input, line:to_list())
  end
end

local function available_traces(grid, i, j, extra)
  local t = ({ ["#"] = 1, ["."] = 100, ["L"] = 1, ["F"] = 10, ["7"] = 10, ["J"] = 1, ["-"] = 1, ["|"] = 10 })[grid[i - 1] and grid[i - 1][j] or "#"]
  local r = ({ ["#"] = 1, ["."] = 100, ["L"] = 1, ["F"] = 1, ["7"] = 10, ["J"] = 10, ["-"] = 10, ["|"] = 1 })[grid[i][j + 1] or "#"]
  local b = ({ ["#"] = 1, ["."] = 100, ["L"] = 10, ["F"] = 1, ["7"] = 1, ["J"] = 10, ["-"] = 1, ["|"] = 10 })[grid[i + 1] and grid[i + 1][j] or "#"]
  local l = ({ ["#"] = 1, ["."] = 100, ["L"] = 10, ["F"] = 10, ["7"] = 1, ["J"] = 1, ["-"] = 10, ["|"] = 1 })[grid[i][j - 1] or "#"]

  local open = math.floor((t + r + b + l) / 100)
  local connections = math.floor((t + r + b + l) / 10) % 10
  local walls = (t + r + b + l) % 10

  local function get_by_wall(tt, rr, bb, ll)
    if tt == 1 then
      if rr == 1 then
        return "7"
      elseif bb == 1 then
        return "-"
      elseif ll == 1 then
        return "F"
      end
    elseif rr == 1 then
      if bb == 1 then
        return "J"
      elseif ll == 1 then
        return "|"
      end
    elseif bb == 1 then
      if ll == 1 then
        return "L"
      end
    end
  end

  if walls == 2 then
    return get_by_wall(t, r, b, l)
  elseif connections == 2 then
    if t == 10 then
      if r == 10 then
        return "L"
      elseif b == 10 then
        return "|"
      elseif l == 10 then
        return "J"
      end
    elseif r == 10 then
      if b == 10 then
        return "F"
      elseif l == 10 then
        return "-"
      end
    elseif b == 10 then
      if l == 10 then
        return "7"
      end
    end
  elseif extra and open == 2 then
    local dir = ({ t = V(-1, 0), r = V(0, 1), b = V(1, 0), l = V(0, -1) })[t == 10 and "t" or r == 10 and "r" or b == 10 and "b" or "l"]
    local current = V(i, j)

    repeat
      current = current + dir
      if dir == V(1, 0) then
        dir = ({
          ["L"] = V(0, 1),
          ["J"] = V(0, -1),
          ["|"] = dir,
        })[grid[current.x][current.y]]
      elseif dir == V(-1, 0) then
        dir = ({
          ["F"] = V(0, 1),
          ["7"] = V(0, -1),
          ["|"] = dir,
        })[grid[current.x][current.y]]
      elseif dir == V(0, 1) then
        dir = ({
          ["7"] = V(1, 0),
          ["J"] = V(-1, 0),
          ["-"] = dir,
        })[grid[current.x][current.y]]
      elseif dir == V(0, -1) then
        dir = ({
          ["F"] = V(1, 0),
          ["L"] = V(-1, 0),
          ["-"] = dir,
        })[grid[current.x][current.y]]
      end
    until grid[current.x][current.y] == "."

    if t == 100 and current == V(i - 1, j) then
      return get_by_wall(1, r, b, l)
    elseif r == 100 and current == V(i, j + 1) then
      return get_by_wall(t, 1, b, l)
    elseif b == 100 and current == V(i + 1, j) then
      return get_by_wall(t, r, 1, l)
    elseif l == 100 and current == V(i, j - 1) then
      return get_by_wall(t, r, b, 1)
    end
  end
end

function M:solver(extra)
  while true do
    local changes = false

    for i = 1, #self.input do
      for j = 1, #self.input[i] do
        if self.input[i][j] == "." then
          local trace = available_traces(self.input, i, j, extra)

          if trace then
            self.input[i][j] = trace
            changes = true
          end
        end
      end
    end

    if not changes then
      break
    end
  end

  local time = 0
  local times = { ["#"] = 0, ["."] = 0, ["L"] = 11, ["F"] = 5, ["7"] = 7, ["J"] = 13, ["-"] = 3, ["|"] = 2 }

  for i, row in ipairs(self.input) do
    for j, c in ipairs(row) do
      time = time + (1 + (i - 1) + (j - 1) * 1000) * times[c]
    end
  end

  return time
end

function M:solve1()
  return self:solver(false)
end

function M:solve2()
  return self:solver(true)
end

M:run()
