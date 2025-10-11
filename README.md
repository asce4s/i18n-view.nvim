# i18n-view.nvim

[![GitHub release](https://img.shields.io/github/release/asce4s/i18n-view.nvim.svg)](https://github.com/asce4s/i18n-view.nvim/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

A Neovim plugin that displays inline translations for React i18n keys using virtual text overlays.

## Demo

<img width="1149" height="521" alt="image" src="https://github.com/user-attachments/assets/e829a909-2aea-4464-a6a5-7395c2ea1bb2" />


## Features

- 🌐 **Inline Translation Preview**: See translations directly in your code
- 🚀 **High Performance**: JSON caching, debounced updates, visible-lines-only processing
- 🎨 **Customizable**: Colors, prefix, patterns, debounce timing
- 🔄 **Dynamic Locale Switching**: Change locales on the fly
- 📦 **React i18n Support**: Supports multiple patterns (t(), i18n.t(), JSX, template literals)
- 🎯 **Smart Truncation**: Handles long translations and Unicode properly

## Installation

### Using [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
-- In your plugins directory (e.g., ~/.config/nvim/lua/plugins/i18n-view.lua)
return {
    "asce4s/i18n-view.nvim",
    config = function()
        require("i18n-view").setup({
            locale = "en",              -- default locale
            path = "public/locales",    -- path to locale files (relative to cwd)
            verbose = false,            -- show error messages
            prefix = "🌐 ",            -- prefix for virtual text
            debounce_ms = 150,         -- debounce delay
            max_text_length = 80,      -- truncate long translations
            highlight = {
                fg = "#a9b1d6",
                bg = "#1a1b26",
            },
        })
    end,
}
```

### Using [packer.nvim](https://github.com/wbthomason/packer.nvim):

```lua
use {
    "asce4s/i18n-view.nvim",
    config = function()
        require("i18n-view").setup({
            locale = "en",
            path = "public/locales",
        })
    end
}
```

> **Note**: Replace `asce4s` with your GitHub username once published.

## File Structure

Your translation files should be structured like this:

```
project/
├── public/
│   └── locales/
│       ├── en/
│       │   ├── common.json
│       │   ├── home.json
│       │   └── auth.json
│       ├── es/
│       │   ├── common.json
│       │   ├── home.json
│       │   └── auth.json
│       └── fr/
│           └── ...
```

Example translation file (`public/locales/en/common.json`):

```json
{
  "welcome": "Welcome to our app",
  "buttons": {
    "submit": "Submit",
    "cancel": "Cancel"
  },
  "user": {
    "profile": {
      "name": "Name"
    }
  }
}
```

## Supported Patterns

The plugin automatically detects these React i18n patterns:

```typescript
// Standard function call
t("common:welcome");
t("common:buttons.submit");

// Template literals
t(`common:welcome`);

// i18n object
i18n.t("common:welcome");
i18n.t(`common:welcome`);

// JSX expressions
{
  t("common:welcome");
}
{
  t(`common:welcome`);
}
```

## Usage

### Basic Example

```tsx
// Your React component
import { useTranslation } from "react-i18next";

export function HomePage() {
  const { t } = useTranslation();

  return (
    <div>
      <h1>{t("home:title")}</h1> {/* Shows: 🌐 Home Page */}
      <p>{t("home:description")}</p> {/* Shows: 🌐 Welcome to... */}
      <button>{t("common:buttons.submit")}</button> {/* Shows: 🌐 Submit */}
    </div>
  );
}
```

When you hover (cursor hold) over these lines, the translation keys will be replaced with the actual translations from your JSON files.

### Commands

| Command                | Description                                           |
| ---------------------- | ----------------------------------------------------- |
| `:I18nToggle`          | Enable/disable the plugin                             |
| `:I18nLocale <locale>` | Switch to a different locale (e.g., `:I18nLocale es`) |
| `:I18nReload`          | Reload translations (clears cache)                    |
| `:I18nClearCache`      | Clear the translation cache                           |
| `:I18nStatus`          | Show current configuration and stats                  |
| `:I18nVerbose`         | Toggle verbose error messages                         |

### Keybindings Example

Add these to your `keymaps.lua`:

```lua
vim.keymap.set("n", "<leader>it", ":I18nToggle<CR>", { desc = "Toggle i18n view" })
vim.keymap.set("n", "<leader>ir", ":I18nReload<CR>", { desc = "Reload i18n" })
vim.keymap.set("n", "<leader>is", ":I18nStatus<CR>", { desc = "i18n status" })
```

## Configuration Options

```lua
{
    enabled = true,              -- Enable plugin on startup
    locale = "en",               -- Default locale
    path = "public/locales",     -- Base path to locale files
    prefix = "🌐 ",             -- Prefix for virtual text
    verbose = false,             -- Show error messages
    debounce_ms = 150,          -- Debounce delay (ms)
    max_text_length = 80,       -- Max translation length before truncation
    cache_enabled = true,        -- Enable JSON caching
    highlight = {
        fg = "#a9b1d6",         -- Foreground color
        bg = "#1a1b26",         -- Background color
    },
    patterns = {                 -- Custom patterns (Lua patterns)
        "t%(['\"]([%w_-]+):([%w%._-]+)['\"]%)",
        "t%(`([%w_-]+):([%w%._-]+)`%)",
        -- Add your own patterns here
    },
}
```

## How It Works

1. **On CursorHold**: Scans visible lines for i18n patterns
2. **Pattern Matching**: Extracts file name and key path (e.g., `common:buttons.submit`)
3. **JSON Loading**: Loads translation file from `{path}/{locale}/{file}.json`
4. **Caching**: Caches loaded JSON files for performance
5. **Virtual Text**: Displays translation as virtual text overlay
6. **On CursorMove**: Clears overlays to avoid clutter

## Performance

- **Caching**: JSON files are cached after first load (10-100x faster)
- **Visible Lines Only**: Only processes lines currently visible in window
- **Debouncing**: Prevents excessive redraws (configurable)
- **Lazy Loading**: Files loaded on-demand, not all at once

## Troubleshooting

### Virtual text not showing?

1. **Enable verbose mode**: `:I18nVerbose` to see error messages
2. **Check status**: `:I18nStatus` to verify configuration
3. **Verify file path**: Make sure `path` points to your locale folder
4. **Check locale**: `:I18nLocale en` to set correct locale
5. **Test pattern**: Make sure your code matches a supported pattern
6. **Hover longer**: Wait for `updatetime` (default 4000ms = 4s)
   - Reduce it: `:set updatetime=500` in your config

### Translations not updating?

- Clear cache: `:I18nClearCache`
- Reload: `:I18nReload`

### Wrong locale showing?

- Check current locale: `:I18nStatus`
- Switch locale: `:I18nLocale <locale>`

### Customize updatetime

Add to your `options.lua`:

```lua
vim.opt.updatetime = 500  -- Trigger CursorHold after 500ms (default: 4000ms)
```

## Contributing

Feel free to submit issues and enhancement requests!

## License

MIT
