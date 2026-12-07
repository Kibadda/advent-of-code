--- @class AOCDay202007: AOCDay
--- @field input table<string, table<string, integer>>
local M = require("advent-of-code.AOCDay"):new("2020", "07")

--- @param lines string[]
function M:parse(lines)
  for _, line in ipairs(lines) do
    local split = line:split()
    local bag = {}

    local i = 6
    while true do
      if not split[i] then
        break
      end

      bag[split[i] .. " " .. split[i + 1]] = tonumber(split[i - 1])
      i = i + 4
    end

    self.input[split[1] .. " " .. split[2]] = bag
  end
end

function M:solve1()
  local searches = { "shiny gold" }
  local can = {}

  for _ = 1, 5 do
    for name, contents in pairs(self.input) do
      for _, s in ipairs(searches) do
        if contents[s] then
          can[name] = true
          table.insert(searches, name)
          break
        end
      end
    end
  end

  return table.count(can)
end

function M:solve2()
  local function calculate(bag)
    return table.reduce(self.input[bag], 0, function(sum, amount, name)
      return sum + amount + amount * calculate(name)
    end, pairs)
  end

  return calculate "shiny gold"
end

M:run()
