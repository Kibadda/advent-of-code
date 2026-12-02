--- @class AOCDay202601: AOCDay
--- @field input string[]
local M = require("advent-of-code.AOCDay"):new("2026", "01")

--- @param comp fun(a: integer, b: integer): boolean
function M:solver(comp)
  --- @type integer[]
  local freq = table.frequencies(self.input)

  local max = table.reduce(table.keys(freq), {}, function(carry, id)
    if #carry < 3 then
      table.insert(carry, id)
    elseif comp(freq[id], freq[carry[3]]) then
      table.remove(carry)
      table.insert(carry, id)
    end

    table.sort(carry, function(a, b)
      return comp(freq[a], freq[b])
    end)

    return carry
  end)

  return table.prod(max)
end

function M:solve1()
  return self:solver(function(a, b)
    return a > b
  end)
end

function M:solve2()
  return self:solver(function(a, b)
    return a < b
  end)
end

M:run()
