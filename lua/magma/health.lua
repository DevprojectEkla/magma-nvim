local M = {}

local function python_has_module(module)
  local ok = vim.fn.py3eval(
    string.format(
      '__import__("importlib.util") and __import__("importlib").util.find_spec("%s") is not None',
      module
    )
  )
  return ok == 1 or ok == true
end

local function python_module_check(module, pip_package)
  if python_has_module(module) then
    vim.health.ok("Python package " .. pip_package .. " found")
  else
    vim.health.error("Python package " .. pip_package .. " not found", {
      "pip install " .. pip_package,
    })
  end
end

function M.check()
  vim.health.start("magma requirements")

  if vim.fn.has("nvim-0.5") == 1 then
    vim.health.ok("NeoVim >=0.5")
  else
    vim.health.error("magma-nvim requires NeoVim >=0.5")
  end

  if vim.fn.has("python3") ~= 1 then
    vim.health.error("magma-nvim requires a Python provider to be configured!")
    return
  end

  vim.cmd("python3 import sys")
  if vim.fn.py3eval("sys.version_info.major == 3 and sys.version_info.minor >= 8") then
    vim.health.ok("Python >=3.8")
  else
    vim.health.error("magma-nvim requires Python >=3.8")
  end

  python_module_check("pynvim", "pynvim")
  python_module_check("jupyter_client", "jupyter-client")
  python_module_check("ueberzug", "ueberzug")
  python_module_check("PIL", "Pillow")
  python_module_check("cairosvg", "cairosvg")
  python_module_check("pnglatex", "pnglatex")
  python_module_check("plotly", "plotly")
  python_module_check("kaleido", "kaleido")
end

return M
