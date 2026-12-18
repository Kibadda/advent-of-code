--- @class PriorityQueueItem
--- @field data any
--- @field heurisitc any
--- @field next PriorityQueueItem?

--- @alias PriorityQueueComparator fun(a: any, b: any): boolean

--- @class PriorityQueue
--- @field item PriorityQueueItem?
--- @field size integer
--- @field comparator PriorityQueueComparator
--- @field new fun(self: PriorityQueue, comparator?: PriorityQueueComparator): PriorityQueue
--- @field get fun(self: PriorityQueue): boolean, any, any
--- @field insert fun(self: PriorityQueue, data: any, heuristic: any)
local PriorityQueue = {}

PriorityQueue = {
  item = nil,
  size = 0,

  new = function(self, comparator)
    return setmetatable({
      item = nil,
      size = 0,
      comparator = comparator,
    }, { __index = self })
  end,

  comparator = function(a, b)
    return a < b
  end,

  get = function(self)
    if not self.item then
      return false
    end

    local item = self.item
    self.item = item.next
    self.size = self.size - 1

    return true, item.data, item.heuristic
  end,

  insert = function(self, data, heuristic)
    if self.size == 0 then
      self.item = {
        data = data,
        heuristic = heuristic,
        next = nil,
      }
      self.size = 1
    elseif self.comparator(heuristic, self.item.heuristic) then
      self.item = {
        data = data,
        heuristic = heuristic,
        next = self.item,
      }
      self.size = self.size + 1
    else
      local current = self.item

      while true do
        if not current.next or self.comparator(heuristic, current.next.heuristic) then
          current.next = {
            data = data,
            heuristic = heuristic,
            next = current.next,
          }
          self.size = self.size + 1

          break
        end

        current = current.next
      end
    end
  end,
}

--- @param comparator? PriorityQueueComparator
function _G.PriorityQueue(comparator)
  return PriorityQueue:new(comparator)
end
