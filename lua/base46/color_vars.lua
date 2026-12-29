local opts = require("nvconfig").base46
local str = ""

local present1, default_theme = pcall(require, "base46.themes." .. opts.theme)
local colors = (present1 and default_theme) or require("themes." .. opts.theme)

for name, color in pairs(colors.base_30) do
  -- A `terminal` theme color gives its hex, once known
  if type(color) == "table" then
    color = color.hex
  end

  if color then
    str = str .. name .. "='" .. color .. "',"
  end
end

str = "return {" .. str .. "}"

return str
