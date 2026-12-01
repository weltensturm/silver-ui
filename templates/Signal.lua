---@class Addon
local Addon = select(2, ...)


local SignalMt = {
    lqtKeyCompile = function(self, cb)
        return function(widget)
            self:Hook(function(...) cb(widget, ...) end)
        end
    end,
    __index = {
        Get = function(self)
            return self[1]
        end,
        Set = function(self, value)
            self[1] = value
            for i=2, #self do
                self[i](value)
            end
        end,
        Hook = function(self, fn)
            table.insert(self, fn)
            fn(self[1])
        end,
        Unhook = function(self, fn)
            for i=#self, 2, -1 do
                if self[i] == fn then
                    table.remove(self, i)
                end
            end
        end
    },
    __call = function(self, value)
        self[1] = value
        for i=2, #self do
            self[i](value)
        end
    end
}

function Addon.Signal(default)
    return setmetatable({ default }, SignalMt)
end
