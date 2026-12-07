local EquationRow = {}

EquationRow = {
  terms = {},
  xsum = 0,
  ysum = 0,
  termCount = 0,
  leadingIndex = 0,

  new = function(_, terms, xsum, ysum)
    local termCount = 0
    local leadingIndex = #terms

    for i, term in ipairs(terms) do
      if term ~= 0 then
        if termCount == 0 then
          leadingIndex = i
        end
        termCount = termCount + 1
      end
    end

    return setmetatable({
      terms = terms,
      xsum = xsum,
      ysum = ysum,
      termCount = termCount,
      leadingIndex = leadingIndex,
    }, {
      __index = EquationRow,
    })
  end,

  normalize = function(self)
    local referenceValue = self.terms[self.leadingIndex]

    if referenceValue == 1 then
      return
    end

    self.terms = table.map(self.terms, function(term)
      return term / referenceValue
    end)
    self.xsum = self.xsum / referenceValue
    self.ysum = self.ysum / referenceValue
  end,

  eliminateWith = function(self, equationRow)
    if self == equationRow then
      return
    end

    local referenceValue = self.terms[self.leadingIndex]

    if referenceValue == 0 then
      return
    end

    local subtractedTerms = table.map(equationRow.terms, function(term)
      return term * referenceValue
    end)

    self.termCount = 0
    self.leadingIndex = #self.terms

    for i = 1, #self.terms do
      self.terms[i] = self.terms[i] - subtractedTerms[i]

      if self.terms[i] ~= 0 then
        if self.termCount == 0 then
          self.leadingIndex = i
        end

        self.termCount = self.termCount + 1
      end
    end

    self.xsum = self.xsum - equationRow.xsum * referenceValue
    self.ysum = self.ysum - equationRow.ysum * referenceValue
  end,
}

local EquationSystem = {}

EquationSystem = {
  variables = {},
  indexByVariable = {},
  resolvedValues = {},
  equationRows = {},

  new = function(_)
    return setmetatable({
      variables = {},
      indexByVariable = {},
      resolvedValues = {},
      equationRows = {},
    }, {
      __index = EquationSystem,
    })
  end,

  registerVariable = function(self, variable)
    if self.indexByVariable[variable] then
      return
    end

    table.insert(self.variables, variable)
    self.indexByVariable[variable] = #self.variables
  end,

  addEquation = function(self, terms, xsum, ysum)
    local allTerms = {}

    for _, term in ipairs(terms) do
      allTerms[self.indexByVariable[term[1]]] = term[2]
    end

    table.insert(self.indexByVariable, EquationRow:new(allTerms, xsum, ysum))
  end,

  solve = function(self)
    for leadingIndex = 1, #self.variables do
      local rowsToEliminate = table.filter(self.equationRows, function(row)
        return row.leadingIndex == leadingIndex
      end)
      table.sort(rowsToEliminate, function(a, b)
        return a.termCount < b.termCount
      end)
      if #rowsToEliminate > 1 then
        local referenceRow = rowsToEliminate[1]
        referenceRow:normalize()
        for i = 2, #rowsToEliminate do
          rowsToEliminate[i]:eliminateWith(referenceRow)
        end
      end
    end

    local remainingRows = table.filter(self.equationRows, function(row)
      return row.termCount > 0
    end)
    table.sort(remainingRows, function(a, b)
      return a.leadingIndex > b.leadingIndex
    end)
    for i = 1, #remainingRows do
      remainingRows[i]:normalize()
      for j = i + 1, #remainingRows do
        remainingRows[j].eliminateWith(remainingRows[i])
      end
    end

    local resolvedRows = table.filter(remainingRows, function(row)
      return row.termCount == 1
    end)
    for _, row in ipairs(resolvedRows) do
      local varname = self.variables[row.leadingIndex]
      self.resolvedVariables[varname] = { row.xsum, row.ysum }
    end
  end,
}

function _G.EquationSystem()
  return EquationSystem:new()
end
