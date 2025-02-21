local tap = require('tap')
-- A test file to demonstrate a stack overflow in `pcall()`.
-- https://github.com/LuaJIT/LuaJIT/issues/1048
local test = tap.test('lj-1048-fix-stack-checks-vararg-calls'):skipcond({
  ['Test requires JIT enabled'] = not jit.status(),
})

test:plan(4)

-- The first testcase.

local function prober(...) -- luacheck: no unused
  -- luacheck: push no unused
  local v0, v1, v2, v3, v4, v5, v6, v7, v8, v9
  local v10, v11, v12, v13, v14, v15, v16, v17, v18, v19
  -- luacheck: pop
  pcall(pcall, pcall, pcall, pcall, pcall, pcall, pcall, pcall, pairs, {})
end

local function looper(n, ...)
  prober(...)
  prober(nil, ...)
  return looper(n + 1, n, ...)
end

pcall(coroutine.wrap(looper), 0)

test:ok(true, 'no stack overflow')

-- The second testcase.

local t = setmetatable({}, {__newindex = pcall, __call = pairs})

function prober(...) -- luacheck: no unused
  -- luacheck: push no unused
  local v0, v1, v2, v3, v4, v5, v6, v7, v8, v9
  local v10, v11, v12, v13, v14, v15, v16, v17, v18, v19
  -- luacheck: pop
  t[t] = t
end

function looper(n, ...)
  prober(...)
  prober(nil, ...)
  return looper(n + 1, n, ...)
end

pcall(coroutine.wrap(looper), 0)

test:ok(true, 'no stack overflow with metatable')

-- The third testcase.

for i = 1, 100 do
  local code = 'return pcall(' .. string.rep('pcall, ', i) .. 'pairs, {})'
  local f = load(code)
  coroutine.wrap(f)()
end

test:ok(true, 'no stack segmentation fault')

-- The fourth testcase.

local t = {}
local function f()
  return pcall(unpack(t))
end

for i = 1, 100 do
  t[i], t[i + 1], t[i + 2] = pcall, pairs, {}
  coroutine.wrap(f)()
end

test:ok(true, 'no stack segmentation fault')

test:done(true)
