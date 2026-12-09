-- Prompt template picker using Neovim's built-in snippet engine (0.10+).
-- Reads ~/.config/nvim/snippets/markdown.json (VS Code snippet format).
local M = {}

local path = vim.fn.stdpath("config") .. "/snippets/markdown.json"

local function load()
  local f = io.open(path, "r")
  if not f then
    vim.notify("Prompt snippets not found: " .. path, vim.log.levels.WARN)
    return {}
  end
  local data = vim.json.decode(f:read("*a"))
  f:close()

  local out = {}
  for name, s in pairs(data) do
    local body = type(s.body) == "table" and table.concat(s.body, "\n") or s.body
    out[s.prefix] = { name = name, body = body }
  end
  return out
end

function M.pick()
  local snippets = load()
  local keys = vim.tbl_keys(snippets)
  table.sort(keys)

  vim.ui.select(keys, {
    prompt = "Prompt template",
    format_item = function(k)
      return k .. "  -  " .. snippets[k].name
    end,
  }, function(choice)
    if choice then
      vim.snippet.expand(snippets[choice].body)
    end
  end)
end

return M
