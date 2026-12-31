-- Where the compiled highlights are saved. NvChad's plugins read this too, so
-- load base46 before them.
vim.g.base46_cache = vim.g.base46_cache or vim.fn.stdpath "data" .. "/base46/"

-- lazy.nvim doesn't run build hooks when it first sees a local plugin, so
-- compile the highlights here if they're missing
if not vim.uv.fs_stat(vim.g.base46_cache .. "defaults") then
  require("base46").compile()
end

-- Apply the compiled highlights
dofile(vim.g.base46_cache .. "defaults")
dofile(vim.g.base46_cache .. "statusline")

-- Ask the terminal for its palette once the UI is up
require("base46.palette").setup()
