--- @class AOCDay202607: AOCDay
--- @field input table<string, table>
local M = require("advent-of-code.AOCDay"):new("2026", "07")

--- @param lines string[]
function M:parse(lines)
  for _, line in ipairs(lines) do
    local split = line:split()
    local ints = line:only_ints "-?%d+"
    -- if line:find "at" then
    --   self.input[split[1]] = { "at", V(ints[1], ints[2]) }
    -- elseif line:find "between" then
    --   self.input[split[1]] = { "between", split[4], split[6] }
    -- else
    --   self.input[split[1]] = { "from", split[5], V(ints[1], ints[2]) }
    -- end
    if line:find "at" then
      table.insert(self.input, { "at", split[1], V(ints[1], ints[2]) })
    elseif line:find "between" then
      table.insert(self.input, { "between", split[1], split[4], split[6] })
    else
      table.insert(self.input, { "from", split[1], split[5], V(ints[1], ints[2]) })
    end
  end
end

-- local cache = {}
-- function M:solver(point)
--   if not cache[point] then
--     if self.input[point][1] == "at" then
--       cache[point] = self.input[point][2]
--     elseif self.input[point][1] == "between" then
--       local d = self:solver(self.input[point][2]) - self:solver(self.input[point][3])
--       cache[point] = self:solver(self.input[point][3]) + (d * 0.5)
--     else
--       cache[point] = self:solver(self.input[point][2]) + self.input[point][3]
--     end
--   end
--
--   return cache[point]
-- end

function M:solve1()
  -- local shovel = self:solver "SHOVEL"
  -- return shovel.x .. "," .. shovel.y

  return self:solver "C"
end

function M:solve2()
  --
end

--- https://aoc.csokavar.hu/2026/7/
function M:solver(point)
  require "advent-of-code.helpers.equation"

  local function matrix(firstColumn, default)
    local m = {
      variables = {},
      indexByVariable = {},
      system = {},
    }

    function m.addVariable(v)
      if not m.indexByVariable[v] then
        table.insert(m.variables, v)
        m.indexByVariable[v] = #m.variables
      end
    end

    m.addVariable(firstColumn)

    function m.addEquation(terms, result)
      table.insert(
        m.system,
        setmetatable({}, {
          __index = function(_, k)
            if k == #m.variables + 1 then
              return default
            else
              return 0
            end
          end,
        })
      )

      for _, term in ipairs(terms) do
        m.system[#m.system][term[1]] = term[2]
      end

      m.system[#m.system][#m.variables + 1] = result or default
    end

    function m.isZero(i, k)
      if k == #m.variables + 1 then
        return m.system[i][k] == V(0, 0)
      else
        return m.system[i][k] == 0
      end
    end

    function m.mulRow(irow, mul)
      for k = 1, #m.system[irow] do
        m.system[irow][k] = m.system[irow][k] * mul
      end
    end

    function m.addRow(irowDst, add, irowSrc)
      for k = 1, #m.system[irowDst] do
        m.system[irowDst][k] = m.system[irowDst][k] + m.system[irowSrc][k] * add
      end
    end

    function m.swapRows(irow, jrow)
      m.system[irow], m.system[jrow] = m.system[jrow], m.system[irow]
    end

    function m.solve()
      local irow = 1
      local icol = 1
      while icol <= #m.variables and irow <= #m.system do
        local found = false

        for jrow = irow, #m.system do
          if not m.isZero(jrow, icol) then
            found = true
            m.swapRows(irow, jrow)
            break
          end
        end

        if not found then
          icol = icol + 1
        else
          m.mulRow(irow, 1 / m.system[irow][icol])

          for jrow = 1, #m.system do
            if irow ~= jrow then
              m.addRow(jrow, m.system[jrow][icol] * -1, irow)
            end
          end

          irow = irow + 1
          icol = icol + 1
        end
      end

      print(m.system[1])
      return m.system[1][#m.variables + 1]
    end

    return m
  end

  local m = matrix(point, V(0, 0))

  for _, equation in ipairs(self.input) do
    if equation[1] == "at" then
      m.addVariable(equation[2])
    elseif equation[1] == "from" then
      m.addVariable(equation[2])
      m.addVariable(equation[3])
    elseif equation[1] == "between" then
      m.addVariable(equation[2])
      m.addVariable(equation[3])
      m.addVariable(equation[4])
    end
  end

  for _, equation in ipairs(self.input) do
    if equation[1] == "at" then
      m.addEquation({
        { m.indexByVariable[equation[2]], 1 },
      }, equation[3])
    elseif equation[1] == "from" then
      m.addEquation({
        { m.indexByVariable[equation[2]], 1 },
        { m.indexByVariable[equation[3]], -1 },
      }, equation[4])
    elseif equation[1] == "between" then
      m.addEquation({
        { m.indexByVariable[equation[2]], 2 },
        { m.indexByVariable[equation[3]], -1 },
        { m.indexByVariable[equation[4]], -1 },
      }, V(0, 0))
    end
  end

  print(m.variables)
  print(m.indexByVariable)
  print(m.system)

  local p = m.solve()
  return p.x .. "," .. p.y
end

M:run()
