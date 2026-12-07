--- THANK YOU TO: https://aoc.csokavar.hu/2026/7/
--- i finally understood how i can implement this after reading this blog

--- @class EquationSolver<T>
--- @field variables string[]
--- @field indexByVariable table<string, integer>
--- @field system table
--- @field default T
--- @field new fun(self: EquationSolver, find: string, default: T): EquationSolver
--- @field addVariable fun(self: EquationSolver, variable: string)
--- @field addEquation fun(self: EquationSolver, terms: { [1]: integer, [2]: integer }[], result?: T)
--- @field isZero fun(self: EquationSolver, row: integer, col: integer): boolean
--- @field mulRow fun(self: EquationSolver, row: integer, d: integer)
--- @field addRow fun(self: EquationSolver, destRow: integer, srcRow: integer, d: integer)
--- @field swapRows fun(self: EquationSolver, destRow: integer, srcRow: integer)
--- @field solve fun(self:EquationSolver): T
local EquationSolver = {}

EquationSolver = {
  variables = {},
  indexByVariable = {},
  system = {},
  default = nil,

  --- @generic T
  --- @param self EquationSolver
  --- @param find string
  --- @param default T
  --- @return EquationSolver<T>
  new = function(self, find, default)
    local solver = setmetatable({
      variables = {},
      indexByVariable = {},
      system = {},
      default = default,
    }, { __index = self })

    solver:addVariable(find)

    return solver
  end,

  --- @param self EquationSolver
  --- @param variable string
  addVariable = function(self, variable)
    if not self.indexByVariable[variable] then
      table.insert(self.variables, variable)
      self.indexByVariable[variable] = #self.variables
    end
  end,

  --- @generic T
  --- @param self EquationSolver<T>
  --- @param terms { [1]: integer, [2]: integer }[]
  --- @param result? T
  addEquation = function(self, terms, result)
    table.insert(
      self.system,
      setmetatable({}, {
        __index = function(_, key)
          if key == #self.variables + 1 then
            return self.default
          else
            return 0
          end
        end,
      })
    )

    for _, term in ipairs(terms) do
      self.system[#self.system][term[1]] = term[2]
    end

    self.system[#self.system][#self.variables + 1] = result or self.default
  end,

  --- @param self EquationSolver
  --- @param row integer
  --- @param col integer
  --- @return boolean
  isZero = function(self, row, col)
    return self.system[row][col] == (col == #self.variables + 1 and self.default or 0)
  end,

  --- @param self EquationSolver
  --- @param row integer
  --- @param d integer
  mulRow = function(self, row, d)
    for i = 1, #self.variables + 1 do
      self.system[row][i] = self.system[row][i] * d
    end
  end,

  --- @param self EquationSolver
  --- @param destRow integer
  --- @param srcRow integer
  --- @param d integer
  addRow = function(self, destRow, srcRow, d)
    for i = 1, #self.variables + 1 do
      self.system[destRow][i] = self.system[destRow][i] + self.system[srcRow][i] * d
    end
  end,

  --- @param self EquationSolver
  --- @param destRow integer
  --- @param srcRow integer
  swapRows = function(self, destRow, srcRow)
    if destRow == srcRow then
      return
    end

    for i = 1, #self.variables + 1 do
      self.system[destRow][i], self.system[srcRow][i] = self.system[srcRow][i], self.system[destRow][i]
    end
  end,

  --- @generic T
  --- @param self EquationSolver<T>
  --- @return T
  solve = function(self)
    local crow = #self.system
    local ccol = #self.variables + 1
    local irow = 1
    local icol = 1

    while icol <= ccol - 1 and irow <= crow do
      local found = false

      for jrow = irow, crow do
        if not self:isZero(jrow, icol) then
          found = true
          self:swapRows(irow, jrow)
          break
        end
      end

      if not found then
        icol = icol + 1
      else
        self:mulRow(irow, 1 / self.system[irow][icol])

        for jrow = 1, crow do
          if irow ~= jrow then
            self:addRow(jrow, irow, self.system[jrow][icol] * -1)
          end
        end

        irow = irow + 1
        icol = icol + 1
      end
    end

    return self.system[1][ccol]
  end,
}

--- @generic T
--- @param find string
--- @param default T
--- @return EquationSolver<T>
function _G.EquationSolver(find, default)
  return EquationSolver:new(find, default)
end
