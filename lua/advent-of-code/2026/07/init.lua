--- @class AOCDay202607: AOCDay
--- @field input table<string, table>
local M = require("advent-of-code.AOCDay"):new("2026", "07")

function M:solve1()
  local equations = {}

  for _, line in ipairs(self.input) do
    local split = line:split()
    local ints = line:only_ints "-?%d+"
    if line:find "at" then
      equations[split[1]] = { "at", V(ints[1], ints[2]) }
    elseif line:find "between" then
      equations[split[1]] = { "between", split[4], split[6] }
    else
      equations[split[1]] = { "from", split[5], V(ints[1], ints[2]) }
    end
  end

  local cache = {}

  --- @param point string
  --- @return Vector
  local function resolve(point)
    if not cache[point] then
      if equations[point][1] == "at" then
        cache[point] = equations[point][2]
      elseif equations[point][1] == "between" then
        local d = resolve(equations[point][2]) - resolve(equations[point][3])
        cache[point] = resolve(equations[point][3]) + (d * 0.5)
      else
        cache[point] = resolve(equations[point][2]) + equations[point][3]
      end
    end

    return cache[point]
  end

  local result = resolve "SHOVEL"

  return result.x .. "," .. result.y
end

function M:solve2()
  require "advent-of-code.helpers.equation-solver"

  local equations = {}

  for _, line in ipairs(self.input) do
    local split = line:split()
    local ints = line:only_ints "-?%d+"
    if line:find "at" then
      table.insert(equations, { "at", split[1], V(ints[1], ints[2]) })
    elseif line:find "between" then
      table.insert(equations, { "between", split[1], split[4], split[6] })
    else
      table.insert(equations, { "from", split[1], split[5], V(ints[1], ints[2]) })
    end
  end

  local solver = EquationSolver("X", V(0, 0))

  for _, equation in ipairs(equations) do
    if equation[1] == "at" then
      solver:addVariable(equation[2])
    elseif equation[1] == "from" then
      solver:addVariable(equation[2])
      solver:addVariable(equation[3])
    elseif equation[1] == "between" then
      solver:addVariable(equation[2])
      solver:addVariable(equation[3])
      solver:addVariable(equation[4])
    end
  end

  for _, equation in ipairs(equations) do
    if equation[1] == "at" then
      solver:addEquation({
        { solver.indexByVariable[equation[2]], 1 },
      }, equation[3])
    elseif equation[1] == "from" then
      solver:addEquation({
        { solver.indexByVariable[equation[2]], 1 },
        { solver.indexByVariable[equation[3]], -1 },
      }, equation[4])
    elseif equation[1] == "between" then
      solver:addEquation({
        { solver.indexByVariable[equation[2]], 2 },
        { solver.indexByVariable[equation[3]], -1 },
        { solver.indexByVariable[equation[4]], -1 },
      }, V(0, 0))
    end
  end

  local result = solver:solve()

  return result.x .. "," .. result.y
end

M:run()
