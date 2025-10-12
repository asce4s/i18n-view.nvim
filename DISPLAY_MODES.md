# Display Modes & Auto-Command Configuration

This guide explains the flexible display modes and auto-command customization options in i18n-view.nvim.

## Display Modes

Choose how translations are displayed in your code.

### Quick Command Reference

```vim
:I18nDisplayMode           " Toggle between overlay and eol
:I18nDisplayMode overlay   " Set to overlay mode
:I18nDisplayMode eol       " Set to end-of-line mode
```

### Overlay Mode (Default)

**Description**: Replaces the translation key with the actual translation inline.

**Visual Example**:
```typescript
// Your code:
const message = t('common:welcome');

// With overlay mode, you see:
const message = 🌐 Welcome to our app ;
```

**Pros**:
- ✅ Clean, minimal visual
- ✅ Text width matches original key
- ✅ Looks like actual code output

**Cons**:
- ❌ Original key is hidden
- ❌ Can be confusing if you need to edit the key

**Configuration**:
```lua
require("i18n-view").setup({
  display_mode = "overlay",
})
```

**Switch on-the-fly**:
```vim
:I18nDisplayMode overlay
```

### End-of-Line (EOL) Mode

**Description**: Shows translation at the end of the current line.

**Visual Example**:
```typescript
// Your code:
const message = t('common:welcome');

// With EOL mode, you see:
const message = t('common:welcome');  🌐 Welcome to our app
```

**Pros**:
- ✅ Original code remains visible
- ✅ Easy to edit keys
- ✅ Clear separation between code and translation
- ✅ Works well with long translations

**Cons**:
- ❌ Can make lines very long
- ❌ May wrap on narrow screens

**Configuration**:
```lua
require("i18n-view").setup({
  display_mode = "eol",
})
```

**Switch on-the-fly**:
```vim
:I18nDisplayMode eol
```

### Choosing the Right Mode

| Use Case | Recommended Mode |
|----------|------------------|
| Reviewing translations | Overlay |
| Editing translation keys | EOL |
| Long translations | EOL |
| Minimal visual clutter | Overlay |
| Working on small screen | Overlay |
| Side-by-side comparison | EOL |

### Dynamic Switching Workflow

You can switch modes during your work session based on your current task:

**Example workflow**:
```vim
" Start in overlay mode for clean code view
:I18nDisplayMode overlay

" Need to edit some translation keys? Switch to EOL
:I18nDisplayMode eol

" Done editing? Back to overlay
:I18nDisplayMode overlay

" Or just toggle
:I18nDisplayMode
```

**Keybinding for quick toggle**:
```lua
-- Add to your keymaps
vim.keymap.set("n", "<leader>im", ":I18nDisplayMode<CR>", { desc = "Toggle display mode" })
```

Now you can press `<leader>im` to quickly switch between modes!

## Auto-Command Customization

Control when and how translations appear by customizing the auto-commands.

### Understanding Auto-Commands

The plugin uses Neovim auto-commands to:
1. **Show translations** when certain events occur
2. **Clear translations** when other events occur
3. **Watch specific file types** only

### Show Events

Events that trigger displaying translations.

#### CursorHold (Default)

Shows translations when the cursor stops moving (waits for `updatetime`).

```lua
auto_commands = {
  show_events = { "CursorHold" },
}
```

**Best for**: Minimal distraction, only shows when you pause

**updatetime tip**: Default is 4000ms (4 seconds). Reduce it:
```vim
:set updatetime=500  " 500ms
```

#### CursorMoved

Shows translations immediately when you move the cursor.

```lua
auto_commands = {
  show_events = { "CursorMoved" },
}
```

**Best for**: Always seeing translations as you navigate
**Warning**: Can be CPU-intensive on large files

#### CursorMovedI

Shows translations when moving cursor in insert mode.

```lua
auto_commands = {
  show_events = { "CursorMovedI" },
}
```

**Best for**: Seeing translations while typing
**Note**: Usually combined with other events

#### BufEnter / BufWinEnter

Shows translations when opening or switching to a buffer.

```lua
auto_commands = {
  show_events = { "BufEnter" },
}
```

**Best for**: Initial overview when opening files

#### Multiple Events

Combine events for more aggressive display:

```lua
auto_commands = {
  show_events = { "CursorHold", "CursorMoved", "BufEnter" },
}
```

### Clear Events

Events that trigger clearing translations.

#### InsertEnter (Default)

Clears translations when entering insert mode.

```lua
auto_commands = {
  clear_events = { "InsertEnter" },
}
```

**Why**: Prevents visual clutter while typing

#### BufLeave

Clears translations when leaving a buffer.

```lua
auto_commands = {
  clear_events = { "BufLeave" },
}
```

**Why**: Clean slate for each buffer

#### CursorMoved

Clears translations when cursor moves.

```lua
auto_commands = {
  clear_events = { "CursorMoved" },
}
```

**Why**: Only show translation at current position

#### TextChanged / TextChangedI

Clears translations when text changes.

```lua
auto_commands = {
  clear_events = { "TextChanged", "TextChangedI" },
}
```

**Why**: Re-parse after edits
**Note**: Plugin already handles this internally

#### Never Clear

Don't clear translations automatically:

```lua
auto_commands = {
  show_events = { "BufEnter" },
  clear_events = {},  -- Empty array
}
```

**Why**: Keep translations visible always
**Note**: Can cause visual clutter

### File Patterns

Control which files the plugin watches.

#### Default

```lua
auto_commands = {
  file_patterns = { "*.tsx", "*.ts", "*.jsx", "*.js", "*.vue", "*.svelte" },
}
```

#### TypeScript Only

```lua
auto_commands = {
  file_patterns = { "*.tsx", "*.ts" },
}
```

#### Add Custom Extensions

```lua
auto_commands = {
  file_patterns = { "*.tsx", "*.ts", "*.jsx", "*.js", "*.vue", "*.svelte", "*.astro", "*.mjs" },
}
```

## Preset Configurations

### Ultra Minimal

**Goal**: Maximum performance, minimal distraction

```lua
require("i18n-view").setup({
  display_mode = "overlay",
  debounce_ms = 500,  -- Wait longer before showing
  auto_commands = {
    show_events = { "CursorHold" },
    clear_events = { "InsertEnter", "CursorMoved" },
  },
})
```

Pair with:
```vim
:set updatetime=2000  " Wait 2 seconds before showing
```

### Always Visible

**Goal**: See translations constantly

```lua
require("i18n-view").setup({
  display_mode = "eol",
  debounce_ms = 0,  -- No delay
  auto_commands = {
    show_events = { "CursorMoved", "CursorMovedI", "BufEnter", "CursorHold" },
    clear_events = {},  -- Never clear
  },
})
```

**Warning**: High CPU usage on large files

### Balanced (Recommended)

**Goal**: Good performance with useful feedback

```lua
require("i18n-view").setup({
  display_mode = "overlay",
  debounce_ms = 150,
  auto_commands = {
    show_events = { "CursorHold" },
    clear_events = { "InsertEnter", "BufLeave" },
  },
})
```

Pair with:
```vim
:set updatetime=500  " Show after 500ms of no movement
```

### Translation Editing

**Goal**: Keep keys visible while seeing translations

```lua
require("i18n-view").setup({
  display_mode = "eol",
  debounce_ms = 100,
  auto_commands = {
    show_events = { "CursorHold", "CursorMoved" },
    clear_events = { "InsertEnter" },
  },
})
```

### Presentation Mode

**Goal**: Clean display for demos/presentations

```lua
require("i18n-view").setup({
  display_mode = "overlay",
  prefix = "",  -- No prefix
  debounce_ms = 0,
  auto_commands = {
    show_events = { "BufEnter", "CursorHold" },
    clear_events = { "InsertEnter" },
  },
})
```

## Performance Considerations

### High-Performance Settings

For large files or slower machines:

```lua
require("i18n-view").setup({
  display_mode = "overlay",
  debounce_ms = 300,  -- Longer debounce
  auto_commands = {
    show_events = { "CursorHold" },  -- Only on hold
    clear_events = { "InsertEnter", "BufLeave" },
  },
})
```

### Aggressive Settings

For powerful machines and fast feedback:

```lua
require("i18n-view").setup({
  display_mode = "eol",
  debounce_ms = 50,  -- Quick response
  auto_commands = {
    show_events = { "CursorMoved", "CursorHold", "BufEnter" },
    clear_events = { "InsertEnter" },
  },
})
```

## Troubleshooting

### Translations Not Showing

1. **Check your updatetime**:
   ```vim
   :set updatetime?
   ```
   If it's high (like 4000), reduce it:
   ```vim
   :set updatetime=500
   ```

2. **Check show events**:
   ```vim
   :I18nStatus
   ```
   Look for "Show events:" in the output

3. **Force immediate display**:
   ```vim
   :I18nShow
   ```

### Translations Showing Too Often

Increase debounce:
```lua
debounce_ms = 500,  -- Half second delay
```

Or reduce show events:
```lua
auto_commands = {
  show_events = { "CursorHold" },  -- Only on hold
}
```

### Translations Not Clearing

Check clear events:
```lua
auto_commands = {
  clear_events = { "InsertEnter", "BufLeave", "CursorMoved" },
}
```

### Performance Issues

1. Use fewer show events
2. Increase debounce
3. Use overlay mode instead of EOL
4. Limit file patterns

## Examples

### My Personal Setup (Author)

```lua
require("i18n-view").setup({
  locale = "en",
  display_mode = "overlay",
  prefix = "💬 ",
  debounce_ms = 100,
  auto_commands = {
    show_events = { "CursorHold" },
    clear_events = { "InsertEnter", "BufLeave" },
  },
})

vim.opt.updatetime = 300  -- Show after 300ms
```

### For Team Lead (Review Mode)

```lua
require("i18n-view").setup({
  locale = "en",
  display_mode = "eol",
  prefix = "📝 ",
  debounce_ms = 0,
  auto_commands = {
    show_events = { "BufEnter", "CursorHold", "CursorMoved" },
    clear_events = { "InsertEnter" },
  },
})
```

### For Quick Edits

```lua
require("i18n-view").setup({
  locale = "en",
  display_mode = "eol",
  auto_commands = {
    show_events = { "CursorHold" },
    clear_events = { "InsertEnter", "CursorMoved" },
  },
})
```

## See Also

- [README.md](README.md) - Main documentation
- [PATTERNS.md](PATTERNS.md) - Supported i18n patterns
- [AUTO_DETECTION.md](AUTO_DETECTION.md) - Path auto-detection guide

