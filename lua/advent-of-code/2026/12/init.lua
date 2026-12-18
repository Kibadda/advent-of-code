--- @class AOCDay202612: AOCDay
--- @field input table<string, { recursive: string[][], mundane: string[][] }>
local M = require("advent-of-code.AOCDay"):new("2026", "12")

--- @param lines string[]
function M:parse(lines)
  local name = ""
  local room = { recursive = {}, mundane = {} }
  local current = "recursive"
  local prev = nil

  for _, line in ipairs(lines) do
    if line == "" then
      if prev == "" then
        self.input[name] = room
        room = { recursive = {}, mundane = {} }
        current = "recursive"
        name = ""
      elseif #room.recursive > 0 then
        current = "mundane"
      end
    elseif line:startswith "Room" then
      name = line:match '"(.*)"'
    else
      table.insert(room[current], line:to_list())
    end

    prev = line
  end

  self.input[name] = room
end

function M:solve1()
  local grid = self.input.T.recursive
  local size = #grid

  local amount = 9
  for x = 1, amount do
    local tmp = {}
    local cur_size = #grid

    for i = 1, cur_size * cur_size do
      tmp[i] = {}
      for j = 1, cur_size * cur_size do
        local k, l = math.ceil(i / cur_size), math.ceil(j / cur_size)
        local m, n = i % size, j % size
        m, n = m == 0 and size or m, n == 0 and size or n

        if x == amount then
          tmp[i][j] = self.input[grid[k][l]].mundane[m][n]
        else
          tmp[i][j] = self.input[grid[k][l]].recursive[m][n]
        end
      end
    end

    grid = tmp
  end

  return treesearch({
    depth = false,
    start = { pos = V(0, 0), steps = 0 },
    exit = function(current)
      return current.pos.y == #grid
    end,
    memoize = function(current)
      return current.pos:string(), current.steps
    end,
    step = function(current)
      local steps = {}

      if current.pos == V(0, 0) then
        for i = 1, #grid do
          if grid[i][1] == "." then
            table.insert(steps, { pos = V(i, 1), steps = 0 })
          end
        end
      else
        for _, pos in ipairs(current.pos:adjacent(4)) do
          if grid[pos.x] and grid[pos.x][pos.y] == "." then
            table.insert(steps, { pos = pos, steps = current.steps + 1 })
          end
        end
      end

      return steps
    end,
  }).steps
end

function M:solve2()
  --
end

M:run()
