--- @class AOCDay202604: AOCDay
--- @field input string[]
local M = require("advent-of-code.AOCDay"):new("2026", "04")

--- @param barcode string
function M:solver(barcode)
  for i = 1, #barcode do
    local pattern = {}
    local ok = true

    for j = 1, #barcode do
      if barcode:at(j) ~= "?" then
        if not pattern[j % i] then
          pattern[j % i] = barcode:at(j)
        elseif pattern[j % i] ~= barcode:at(j) then
          ok = false
          break
        end
      end
    end

    if ok then
      return i
    end
  end
end

function M:solve1()
  return table.reduce(self.input, 0, function(sum, barcode)
    return sum + self:solver(barcode)
  end)
end

function M:solve2()
  return self:solver(table.concat(self.input))
end

M:run()
