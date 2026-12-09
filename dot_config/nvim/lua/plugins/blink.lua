require('blink.cmp').setup {
  completion = {
    trigger = { prefetch_on_insert = false },
    documentation = {
      auto_show = true,
      auto_show_delay_ms = 250,
    },
    menu = {
      draw = {
        columns = {
          { 'kind_icon' },
          { 'label', 'label_description', gap = 1 },
          { 'kind' },
        },
      },
    },
    list = {
      selection = { auto_insert = false },
    },
  },
  signature = { enabled = true },
}
