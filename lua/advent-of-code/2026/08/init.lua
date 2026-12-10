--- @class AOCDay202608: AOCDay
--- @field input { seed: string, start: integer, length: integer }
local M = require("advent-of-code.AOCDay"):new("2026", "08")

--- @param lines string[]
function M:parse(lines)
  self.input = {
    seed = lines[1]:split()[2],
    start = lines[2]:only_ints()[1],
    length = lines[3]:only_ints()[1],
  }
end

function M:solve1()
  local pass = self.input.seed
  local i = 1
  while #pass < self.input.start + self.input.length do
    pass = pass .. table.concat(table.reverse(pass:sub(i, 2 * i - 1):to_list()))

    i = i + 1
  end

  return pass:sub(self.input.start, self.input.start + self.input.length - 1)
end

function M:solve2()
  local pass_length = #self.input.seed

  local i = 1
  while pass_length < self.input.start + 100000000000000 + self.input.length do
    pass_length = pass_length + i
    i = i + 1
  end

  local pass_start = self.input.start + 100000000000000
  local i_start = pass_length - i
  local offset_e = pass_start - i_start
  local offset_s = offset_e + self.input.length - 1

  local pass = self.input.seed
  local j = 1
  while #pass < 2 * i do
    pass = pass .. table.concat(table.reverse(pass:sub(j, 2 * j - 1):to_list()))
    j = j + 1
  end

  return table.concat(table.reverse(pass:sub(2 * i - offset_s - 1, 2 * i - offset_e - 1):to_list()))
end

M:run()
