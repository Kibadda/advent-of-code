--- @class AOCDay202006: AOCDay
--- @field input string[][][]
local M = require("advent-of-code.AOCDay"):new("2020", "06")

--- @param lines string[]
function M:parse(lines)
  local group = {}

  for _, line in ipairs(lines) do
    if line == "" then
      table.insert(self.input, group)
      group = {}
    else
      table.insert(group, line:to_list())
    end
  end

  table.insert(self.input, group)
end

function M:solve1()
  return table.reduce(self.input, 0, function(sum, group)
    return sum + table.count_uniques(table.flatten(group))
  end)
end

function M:solve2()
  return table.reduce(self.input, 0, function(sum, group)
    for _, i in pairs(table.frequencies(table.flatten(group))) do
      if i == #group then
        sum = sum + 1
      end
    end

    return sum
  end)
end

M:run()
