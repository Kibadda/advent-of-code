--- @class AOCDay202610: AOCDay
--- @field input { robots: Vector[], shelters: Vector[], grid: string[][] }[]
local M = require("advent-of-code.AOCDay"):new("2026", "10")

--- @param lines string[]
function M:parse(lines)
  local grid = {
    robots = {},
    shelters = {},
    grid = {},
  }

  for _, line in ipairs(lines) do
    if line == "" then
      table.insert(self.input, grid)
      grid = {
        robots = {},
        shelters = {},
        grid = {},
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
  return table.reduce(self.input, 1, function(carry, grid)
    return carry
      * table.reduce(grid.robots, 0, function(instructions, robot, i)
        return instructions + self:solver(robot, grid.shelters[i], grid.grid)
      end)
  end)
end

function M:solve2()
  return table.reduce({}, 1, function(carry, grid, key)
    print("doing grid number: " .. key)
    return carry
      * treesearch {
        depth = true,
        bound = math.huge,
        start = { robots = grid.robots, steps = 0 },
        --- @param current { robots: Vector[], steps: integer }
        compare = function(solution, current)
          if current.steps < solution then
            print(current.steps)
            return current.steps
          else
            return solution
          end
        end,
        --- @param current { robots: Vector[], steps: integer }
        exit = function(current)
          return table.reduce(current.robots, true, function(sheltered, robot, i)
            return sheltered and robot == grid.shelters[i]
          end)
        end,
        --- @param current { robots: Vector[], steps: integer }
        memoize = function(current)
          return table.concat(
            table.map(current.robots, function(robot)
              return robot:string()
            end),
            "-"
          ),
            current.steps
        end,
        --- @param current { robots: Vector[], steps: integer }
        step = function(current, solution)
          if
            table.reduce(current.robots, 1, function(distance, robot, i)
              return distance * self:solver(robot, grid.shelters[i], grid.grid)
            end) >= solution
          then
            return {}
          end
          if current.steps >= solution then
            return {}
          end

          return {
            {
              robots = table.map(current.robots, function(robot)
                if grid.grid[robot.x - 1][robot.y] ~= "#" then
                  return V(robot.x - 1, robot.y)
                else
                  return V(robot.x, robot.y)
                end
              end),
              steps = current.steps + 1,
            },
            {
              robots = table.map(current.robots, function(robot)
                if grid.grid[robot.x + 1][robot.y] ~= "#" then
                  return V(robot.x + 1, robot.y)
                else
                  return V(robot.x, robot.y)
                end
              end),
              steps = current.steps + 1,
            },
            {
              robots = table.map(current.robots, function(robot)
                if grid.grid[robot.x][robot.y + 1] ~= "#" then
                  return V(robot.x, robot.y + 1)
                else
                  return V(robot.x, robot.y)
                end
              end),
              steps = current.steps + 1,
            },
            {
              robots = table.map(current.robots, function(robot)
                if grid.grid[robot.x][robot.y - 1] ~= "#" then
                  return V(robot.x, robot.y - 1)
                else
                  return V(robot.x, robot.y)
                end
              end),
              steps = current.steps + 1,
            },
          }
        end,
      }
  end)
end

M:run()
