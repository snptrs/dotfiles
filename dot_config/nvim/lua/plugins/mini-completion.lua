vim.o.completeopt = 'menuone,noselect,fuzzy'
-- Info window only goes left/right of the menu, so cap menu width to leave room
vim.o.pummaxwidth = 60
vim.o.pumborder = 'rounded'
require('mini.completion').setup()
