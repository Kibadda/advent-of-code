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

function M:solver(offset)
  offset = offset or 0
  local pass = self.input.seed
  local i = 1
  while #pass < self.input.start + offset + self.input.length do
    pass = pass .. table.concat(table.reverse(pass:sub(i, 2 * i - 1):to_list()))

    i = i + 1
  end

  return pass:sub(self.input.start + offset, self.input.start + offset + self.input.length - 1)
end

function M:solve1()
  return self:solver()
end

function M:solve2()
  -- local map = {}
  -- local pass = 0
  -- for i, c in ipairs(self.input.seed:to_list()) do
  --   map[c] = i
  --   pass = pass * 10 + i
  -- end
  --
  -- local i = 1
  -- while math.log10(pass) < self.input.start + self.input.length do
  --   local si = i
  --   local se = 2 * i - 1
  --   local divider = math.pow(10, math.floor(math.log10(pass)) - se + 1)
  --   local mod = math.pow(10, si)
  --   local sub = math.floor(pass / divider) % mod
  --
  --   while sub > 0 do
  --     pass = pass * 10 + sub % 10
  --     sub = math.floor(sub / 10)
  --   end
  --
  --   i = i + 1
  -- end
  --
  -- print(pass)
  --
  -- local pass_length = #self.input.seed
  --
  -- local i = 1
  -- while pass_length < self.input.start + self.input.length do
  --   pass_length = pass_length + i
  --   i = i + 1
  -- end
  --
  -- local pass = self.input.seed
  -- local j = 1
  -- while #pass < 2 * i do
  --   pass = pass .. table.concat(table.reverse(pass:sub(j, 2 * j - 1):to_list()))
  --   j = j + 1
  -- end
  --
  -- n(n + 1)/2 >= self.input.start + self.input.length - #self.input.seed
  -- n² + n >= (self.input.start + self.input.length - #self.input.seed) * 2

  return self:solver(100000000000000)
end

M:run()
