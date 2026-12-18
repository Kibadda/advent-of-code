--- @class AOCDay202611: AOCDay
--- @field input string[]
local M = require("advent-of-code.AOCDay"):new("2026", "11")

--- @param lines string[]
function M:parse(lines)
  for _, line in ipairs(lines) do
    local split = line:split()

    if #split == 5 then
      table.insert(self.input, {
        split[4] == "+" and "add" or "sub",
        tonumber(split[3]) or tonumber(split[5]),
      })
    else
      table.insert(self.input, {
        (split[4] == "+" and "add" or "sub") .. (split[8] == "<" and "l" or "g"),
        tonumber(split[3]) or tonumber(split[5]),
        tonumber(split[9]),
      })
    end
  end
end

function M:solver(id)
  return Program({
    registers = { id },
    operations = {
      add = function(p, instruction)
        p.registers[1] = p.registers[1] + instruction[2]
      end,
      addl = function(p, instruction)
        if p.registers[1] < instruction[3] then
          p.registers[1] = p.registers[1] + instruction[2]
        end
      end,
      addg = function(p, instruction)
        if p.registers[1] > instruction[3] then
          p.registers[1] = p.registers[1] + instruction[2]
        end
      end,
      sub = function(p, instruction)
        p.registers[1] = instruction[2] - p.registers[1]
      end,
      subl = function(p, instruction)
        if p.registers[1] < instruction[3] then
          p.registers[1] = instruction[2] - p.registers[1]
        end
      end,
      subg = function(p, instruction)
        if p.registers[1] > instruction[3] then
          p.registers[1] = instruction[2] - p.registers[1]
        end
      end,
    },
    instructions = self.input,
  })[1]
end

function M:solve1()
  return self:solver(2026)
end

function M:solve2()
  local count = 0
  for i = -10000, 10000 do
    if self:solver(i) == 2026 then
      count = count + 1
    end
  end
  return count
end

M:run()
