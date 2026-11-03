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
