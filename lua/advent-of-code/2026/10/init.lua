--- @class AOCDay202610: AOCDay
--- @field input { robots: Vector[], shelters: Vector[], grid: string[][], distances: integer[][] }[]
local M = require("advent-of-code.AOCDay"):new("2026", "10")

--- @param lines string[]
function M:parse(lines)
  local grid = {
    robots = {},
    shelters = {},
    grid = {},
    distances = {},
  }

  for _, line in ipairs(lines) do
    if line == "" then
      table.insert(self.input, grid)
      grid = {
        robots = {},
        shelters = {},
        grid = {},
        distances = {},
      }
    else
      table.insert(grid.grid, line:to_list())
      for j, c in ipairs(grid.grid[#grid.grid]) do
        if c == "@" then
          table.insert(grid.robots, V(#grid.grid, j))
        elseif c == "S" then
          table.insert(grid.shelters, V(#grid.grid, j))
        end
      end
    end
  end

  table.insert(self.input, grid)
end

function M:solver(robot, shelter, grid)
  return treesearch({
    depth = false,
    start = { pos = robot, steps = 0 },
    --- @param current { pos: Vector, steps: integer }
    exit = function(current)
      return current.pos == shelter
    end,
    --- @param current { pos: Vector, steps: integer }
    memoize = function(current)
      return current.pos:string(), current.steps
    end,
    --- @param current { pos: Vector, steps: integer }
    step = function(current)
      local steps = {}

      for _, pos in ipairs(current.pos:adjacent(4)) do
        if grid[pos.x] and grid[pos.x][pos.y] ~= "#" then
          table.insert(steps, {
            pos = pos,
            steps = current.steps + 1,
          })
        end
      end

      return steps
    end,
  }).steps
end

function M:solve1()
  return table.reduce(self.input, 1, function(carry, level)
    return carry
      * table.reduce(level.shelters, 0, function(distance, shelter, i)
        treesearch {
          depth = false,
          start = { pos = shelter, steps = 0 },
          --- @param current { pos: Vector, steps: integer }
          exit = function(current)
            level.distances[current.pos.x] = level.distances[current.pos.x] or {}
            level.distances[current.pos.x][current.pos.y] = current.steps
          end,
          --- @param current { pos: Vector, steps: integer }
          memoize = function(current)
            return current.pos:string(), current.steps
          end,
          --- @param current { pos: Vector, steps: integer }
          step = function(current)
            local steps = {}

            for _, pos in ipairs(current.pos:adjacent(4)) do
              if level.grid[pos.x] and level.grid[pos.x][pos.y] ~= "#" then
                table.insert(steps, {
                  pos = pos,
                  steps = current.steps + 1,
                })
              end
            end

            return steps
          end,
        }

        return distance + level.distances[level.robots[i].x][level.robots[i].y]
      end)
  end)
end

function M:solve2()
  return table.reduce(self.input, 1, function(carry, level)
    local scores = {}
    local pq = PriorityQueue(function(a, b)
      if a[1] == b[1] then
        return a[2] < b[2]
      else
        return a[1] < b[1]
      end
    end)

    local function move(robots, dir)
      return table.map(robots, function(robot)
        local pos = robot + dir
        if level.grid[pos.x] and level.grid[pos.x][pos.y] == "#" then
          return robot
        else
          return pos
        end
      end)
    end

    local function heur(robots)
      return table.reduce(robots, 0, function(distance, robot)
        return math.max(distance, level.distances[robot.x][robot.y])
      end)
    end

    local function key(robots)
      return table.concat(
        table.map(robots, function(robot)
          return robot:string()
        end),
        "-"
      )
    end

    local function astar()
      local ok, robots, heuristic = pq:get()

      if not ok then
        return 0
      end

      local ckey = key(robots)

      if
        table.reduce(robots, true, function(finished, robot, i)
          return finished and robot == level.shelters[i]
        end)
      then
        return scores[ckey]
      end

      if heuristic[1] - heuristic[2] > scores[ckey] then
        return astar()
      end

      local nscore = scores[ckey] + 1

      for _, dir in ipairs { V(-1, 0), V(1, 0), V(0, -1), V(0, 1) } do
        local n = move(robots, dir)
        local k = key(n)

        if not scores[k] or nscore < scores[k] then
          scores[k] = nscore

          local nheur = heur(n)
          pq:insert(n, { nscore + nheur, nheur })
        end
      end

      return astar()
    end

    local h = heur(level.robots)
    scores[key(level.robots)] = 0
    pq:insert(level.robots, { h, h })

    local score = astar()
    return carry * score
  end)
end

M:run()
