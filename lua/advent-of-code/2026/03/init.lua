--- @class AOCDay202603: AOCDay
--- @field input ("."|"#")[][]
local M = require("advent-of-code.AOCDay"):new("2026", "03")

--- @param lines string[]
function M:parse(lines)
  for _, line in ipairs(lines) do
    table.insert(self.input, line:to_list())
  end
end

function M:solve1()
  local squares = 0

  for i = 1, #self.input do
    for j = 1, #self.input[i] do
      if self.input[i][j] == "#" then
        for k = 1, #self.input - i do
          if self.input[i + k][j] == "#" and self.input[i][j + k] == "#" and self.input[i + k][j + k] == "#" then
            squares = squares + 1
          end
        end
      end
    end
  end

  return squares
end

function M:solve2()
  local squares = 0

  for i = 1, #self.input do
    for j = 1, #self.input[i] do
      if self.input[i][j] == "#" then
        for k = 1, #self.input - i do
          for l = 1, #self.input[i] - j do
            if
              self.input[i + k][j + l] == "#"
              and (self.input[i + k - l] or {})[j + k + l] == "#"
              and (self.input[i - l] or {})[j + k] == "#"
            then
              squares = squares + 1
            end
          end
        end
      end
    end
  end

  return self.solution["1"] + squares
end

M:run()
