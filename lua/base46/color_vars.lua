local opts = require("nvconfig").base46
local str = ""

local present1, default_theme = pcall(require, "base46.themes." .. opts.theme)
local colors = (present1 and default_theme) or require("themes." .. opts.theme)

for name, color in pairs(colors.base_30) do
  -- A terminal palette slot (the `terminal` theme) stays a number
  local value = type(color) == "number" and tostring(color) or "'" .. color .. "'"
  str = str .. name .. "=" .. value .. ","
end

str = "return {" .. str .. "}"

return str
