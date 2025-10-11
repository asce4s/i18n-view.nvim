-- i18n-view.nvim - Inline i18n translation preview
-- This file ensures the plugin is loaded only once

if vim.g.loaded_i18n_view then
	return
end
vim.g.loaded_i18n_view = true

-- Plugin will be loaded via require('i18n-view') when setup is called

