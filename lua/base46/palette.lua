-- The terminal's palette, for the `terminal` theme's hex colors.
--
-- Once Nvim's screen is up, it asks the terminal for slots 0–23 (OSC 4), and
-- saves the answer and recompiles the highlights if it changed.

local M = {}

local last_slot = 23

local function path()
  return vim.g.base46_cache .. "terminal_palette"
end

-- The saved palette, as { [slot] = "#rrggbb" }
M.load = function()
  local ok, palette = pcall(dofile, path())
  return ok and type(palette) == "table" and palette or nil
end

local function save(palette)
  local items = {}

  for slot = 0, last_slot do
    table.insert(items, ("[%d]=%q"):format(slot, palette[slot]))
  end

  local file = io.open(path(), "w")

  if file then
    file:write("return {" .. table.concat(items, ",") .. "}")
    file:close()
  end
end

local function same(a, b)
  for slot = 0, last_slot do
    if a[slot] ~= b[slot] then
      return false
    end
  end

  return true
end

M.is_dark = function(hex)
  local r, g, b = hex:match "#(%x%x)(%x%x)(%x%x)"
  return 0.2126 * tonumber(r, 16) + 0.7152 * tonumber(g, 16) + 0.0722 * tonumber(b, 16) < 128
end

-- An OSC 4 answer gives each channel as 1–4 hex digits, e.g. `rgb:1e1e/1e1e/2e2e`
local function to_hex(channel)
  local max = 16 ^ #channel - 1
  return ("%02x"):format(math.floor(tonumber(channel, 16) / max * 255 + 0.5))
end

-- Asks the terminal for slots 0–23 and calls `on_answer` with them. A slot
-- the terminal doesn't answer for gets slot 0's color. A terminal that
-- doesn't answer at all never calls it.
local function ask(on_answer)
  local palette, received, done, listener = {}, 0, false, nil

  local function finish()
    if done then
      return
    end

    done = true
    vim.api.nvim_del_autocmd(listener)

    if palette[0] then
      for slot = 0, last_slot do
        palette[slot] = palette[slot] or palette[0]
      end

      on_answer(palette)
    end
  end

  listener = vim.api.nvim_create_autocmd("TermResponse", {
    callback = function(ev)
      local slot, r, g, b = ev.data.sequence:match "%]4;(%d+);rgb:(%x+)/(%x+)/(%x+)"
      slot = tonumber(slot)

      if slot and slot <= last_slot and not palette[slot] then
        palette[slot] = "#" .. to_hex(r) .. to_hex(g) .. to_hex(b)
        received = received + 1

        if received == last_slot + 1 then
          finish()
        end
      end
    end,
  })

  local query = {}

  for slot = 0, last_slot do
    table.insert(query, ("\027]4;%d;?\027\\"):format(slot))
  end

  vim.api.nvim_ui_send(table.concat(query))
  vim.defer_fn(finish, 1000)
end

-- Recompiles the highlights if the terminal's palette changed
M.sync = function()
  if require("nvconfig").base46.theme ~= "terminal" then
    return
  end

  ask(function(palette)
    local saved = M.load()

    if not saved or not same(palette, saved) then
      save(palette)
      require("base46").load_all_highlights()
    end
  end)
end

-- Syncs once Nvim's screen is up
M.setup = function()
  vim.api.nvim_create_autocmd("UIEnter", { once = true, callback = M.sync })
end

return M
