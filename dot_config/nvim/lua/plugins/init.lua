require 'plugins.vague'
require 'plugins.mini'
require 'plugins.arrow'
-- NVIM_COMPLETION=blink to use blink.cmp instead of mini.completion
if vim.env.NVIM_COMPLETION == 'blink' then
  require 'plugins.blink'
else
  require 'plugins.mini-completion'
end
require 'plugins.lazydev'
require 'plugins.lsp'
require 'plugins.snacks'
require 'plugins.treesitter'
require 'plugins.conform'
require 'plugins.git-conflict'
require 'plugins.dial'
require 'plugins.markdown'
require 'plugins.guess-indent'
require 'plugins.quicker'
require 'plugins.aerial'
require 'plugins.smart-indent'
