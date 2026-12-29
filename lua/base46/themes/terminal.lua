-- Colors from the terminal's own palette. Each color is a terminal palette
-- slot, in the layout `scheme` writes: base16's slots 0–21, base24's brights
-- in 9–14 and its darker backgrounds in 22–23.

local M = {}

M.slots = {}

M.slots.base_30 = {
  darker_black = 22, -- base10: file tree, inactive status line
  black = 0, -- base00: editor
  statusline_bg = 18, -- base01
  black2 = 18, -- base01: tab bar, cursor line
  one_bg = 18, -- base01
  lightbg = 19, -- base02: status line file section
  line = 19, -- base02: split lines
  one_bg2 = 19, -- base02
  one_bg3 = 19, -- base02: active tab, LSP references
  grey = 8, -- base03: line numbers
  grey_fg = 20, -- base04
  grey_fg2 = 20, -- base04
  light_grey = 20, -- base04
  white = 7, -- base05
  red = 1, -- base08
  baby_pink = 9, -- base12
  pink = 9, -- base12
  orange = 16, -- base09
  yellow = 3, -- base0A
  sun = 11, -- base13
  green = 2, -- base0B
  vibrant_green = 10, -- base14
  teal = 6, -- base0C
  cyan = 14, -- base15
  blue = 4, -- base0D
  nord_blue = 12, -- base16
  pmenu_bg = 4, -- base0D
  folder_bg = 4, -- base0D
  dark_purple = 5, -- base0E
  purple = 13, -- base17
}

M.slots.base_16 = {
  base00 = 0,
  base01 = 18,
  base02 = 19,
  base03 = 8,
  base04 = 20,
  base05 = 7,
  base06 = 21,
  base07 = 15,
  base08 = 1,
  base09 = 16,
  base0A = 3,
  base0B = 2,
  base0C = 6,
  base0D = 4,
  base0E = 5,
  base0F = 17,
}

-- Each color's hex, as the terminal last reported its slot (see
-- `base46.palette`). Code outside base46 reads these like any theme's, e.g.
-- NvChad's theme picker. `get_theme_tb` pairs them with their slots.
local palette = require("base46.palette").load()

if palette then
  M.base_30, M.base_16 = {}, {}

  for tb, slots in pairs(M.slots) do
    for name, slot in pairs(slots) do
      M[tb][name] = palette[slot]
    end
  end

  M.type = require("base46.palette").is_dark(palette[0]) and "dark" or "light"
else
  -- Until the terminal has answered once
  local onedark = require "base46.themes.onedark"

  M.base_30, M.base_16 = vim.deepcopy(onedark.base_30), vim.deepcopy(onedark.base_16)
  M.type = "dark"
end

M = require("base46").override_theme(M, "terminal")

return M
