local t = setmetatable({}, {__newindex = pcall, __call = pairs})

local function prober(...) -- luacheck: no unused
    local v0, v1, v2, v3, v4, v5, v6, v7, v8, v9 -- luacheck: no unused
    local v10, v11, v12, v13, v14, v15, v16, v17, v18, v19 -- luacheck: no unused
    t[t] = t
end

local function looper(n, ...)
    prober(...)
    prober(nil, ...)
    return looper(n+1, n, ...)
end
pcall(coroutine.wrap(looper), 0)
