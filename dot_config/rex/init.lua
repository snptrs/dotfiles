-- Rex config

rex.action{
  name  = "project_picker",
  title = "Open Project…",
  run   = function(ctx)
    local _, err = rex.session.new_layer{
      bounds = { 0.2, 0.15, 0.6, 0.6 },
      focus  = true,
      layout = rex.layout.block{
        flavor  = "com.superlogical.terminal.shell",
        options = { command = { "fish", os.getenv("HOME") .. "/.config/rex/project-picker.fish" } },
      },
    }
    if err ~= nil then error(err, 0) end
  end,
}

rex.bind("ctrl+cmd+n", "project_picker")

-- Focused pane's directory. Foreground process cwd first, since it follows
-- programs like nvim; the shell's reported pwd is a file://host/path URL.
local function block_dir(block_id)
  local terminal = "com.superlogical.terminal"
  local p = rex.block.call(terminal, "process", { block_id = block_id })
  if p and p.foreground and p.foreground.cwd then return p.foreground.cwd end
  local w = rex.block.call(terminal, "pwd", { block_id = block_id })
  if w and w.pwd then return (w.pwd:gsub("^file://[^/]*", "")) end
end

local function repo_root(dir)
  local r = rex.exec({ "git", "rev-parse", "--show-toplevel" }, { cwd = dir })
  if r and r.code == 0 then return (r.stdout:gsub("%s+$", "")) end
end

-- Floating lazygit layer already open for this repo, if any
local function find_lazygit_layer(root)
  local view = rex.session.view{}
  for _, win in ipairs(view and view.windows or {}) do
    for _, layer in ipairs(win.layers) do
      local b = layer.kind == "floating" and layer.blocks[1]
      if b and b.label == "lazygit" then
        local dir = block_dir(b.block_id)
        if dir and repo_root(dir) == root then return layer end
      end
    end
  end
end

-- Toggles: opens lazygit for the focused pane's repo, or minimizes/restores
-- the layer already open for it
rex.action{
  name  = "lazygit",
  title = "Lazygit",
  run   = function(ctx)
    local dir = block_dir(ctx.block_id)
    if dir == nil then error("Couldn't find the focused pane's directory", 0) end
    local root = repo_root(dir)
    if root == nil then error(dir .. " isn't in a git repo", 0) end

    local layer = find_lazygit_layer(root)
    if layer then
      local minimized = layer.state == "minimized"
      local _, err = rex.session.set_layer_state{
        layer_id = layer.layer_id,
        state    = minimized and "normal" or "minimized",
        focus    = minimized,
      }
      if err ~= nil then error(err, 0) end
      return
    end

    local _, err = rex.session.new_layer{
      bounds = { 0.05, 0.05, 0.9, 0.9 },
      focus  = true,
      layout = rex.layout.block{
        flavor  = "com.superlogical.terminal.shell",
        label   = "lazygit",
        options = { command = { "lazygit" }, cwd = dir },
      },
    }
    if err ~= nil then error(err, 0) end
  end,
}

rex.bind("ctrl+cmd+g", "lazygit")
