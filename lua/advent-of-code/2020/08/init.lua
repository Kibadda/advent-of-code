--- @class AOCDay202008: AOCDay
--- @field input string[]
local M = require("advent-of-code.AOCDay"):new("2020", "08")

--- @param lines string[]
function M:parse(lines)
  for _, line in ipairs(lines) do
    table.insert(self.input, {
      line:match "^([%S]+)",
      line:only_ints("-?%d+")[1],
    })
  end
end

function M:solver(instructions)
  local cache = {}
  local infinite = false

  return Program({
    registers = { 0 },
    hooks = {
      pre = function(p)
        if cache[p.pointer] then
          infinite = true
          return true
        end

        cache[p.pointer] = true
      end,
    },
    operations = {
      nop = function() end,
      acc = function(p, instruction)
        p.registers[1] = p.registers[1] + tonumber(instruction[2])
      end,
      jmp = function(p, instruction)
        p.pointer = p.pointer + (tonumber(instruction[2]) - 1)
      end,
    },
    instructions = instructions,
  })[1],
    infinite
end

function M:solve1()
  return self:solver(self.input)
end

function M:solve2()
  for i = 1, #self.input do
    if self.input[i][1] ~= "acc" then
      local instructions = table.deepcopy(self.input)
      instructions[i][1] = self.input[i][1] == "jmp" and "nop" or "jmp"

      local acc, infinite = self:solver(instructions)

      if not infinite then
        return acc
      end
    end
  end
end

M:run()
