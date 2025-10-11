# Automatic Locale Path Detection

One of the most powerful features of i18n-view.nvim is its ability to **automatically detect** where your translation files are located.

## Why Auto-Detection?

Different projects organize translation files differently:
- React projects: `public/locales/`
- Next.js projects: `locales/` or `public/locales/`
- Vue projects: `src/i18n/` or `locales/`
- Custom setups: Anywhere!

Instead of manually configuring the path for each project, the plugin automatically finds your translation files.

## How It Works

### 1. Directory Scanning

When enabled (default), the plugin scans your project for common locale directory patterns:

```
public/locales/      ← Most common for React
locales/             ← Common for Next.js
locale/              ← Alternative naming
translations/        ← Sometimes used
i18n/                ← Common abbreviation
lang/                ← Short form
languages/           ← Full form
src/locales/         ← Source directory variant
src/locale/          ← Source directory variant
src/i18n/            ← Source directory variant
src/translations/    ← Source directory variant
assets/i18n/         ← Assets directory
assets/locales/      ← Assets directory
resources/i18n/      ← Resources directory
resources/locales/   ← Resources directory
```

### 2. Validation

For each potential directory, the plugin:
1. Checks if the directory exists
2. Looks for language subdirectories (e.g., `en/`, `es/`, `fr/`)
3. Verifies those subdirectories contain `.json` files
4. Adds valid paths to the detected list

### 3. File Resolution

When loading a translation file:
1. Plugin tries each detected path in order
2. Returns the first file that exists
3. Caches the resolved path for performance

## Configuration

### Default (Auto-Detection Enabled)

```lua
require("i18n-view").setup({
  -- Auto-detection is enabled by default
  auto_detect_path = true,
  
  -- Optional: provide a fallback path
  path = "public/locales",
})
```

### Manual Path Only

```lua
require("i18n-view").setup({
  path = "my/custom/path",
  auto_detect_path = false,  -- Disable auto-detection
})
```

### Custom Search Paths

Add your own search patterns:

```lua
require("i18n-view").setup({
  auto_detect_path = true,
  search_paths = {
    "public/locales",
    "locales",
    "my/custom/i18n",      -- Add custom path
    "app/translations",    -- Add another custom path
    -- ... more paths
  },
})
```

## Checking Detected Paths

Use the `:I18nStatus` command to see what was detected:

```vim
:I18nStatus
```

Output:
```
i18n-view Status:
  Enabled: true
  Locale: en
  Configured Path: public/locales
  Auto-detect: true
  Cache entries: 5
  Resolved paths: 3
  Detected locale paths:
    1. public/locales
    2. src/i18n
```

## Use Cases

### Monorepo with Multiple Projects

If your monorepo has different locale structures:

```
monorepo/
├── frontend/
│   └── public/locales/     ← Detected when working here
├── backend/
│   └── i18n/               ← Detected when working here
└── mobile/
    └── translations/       ← Detected when working here
```

The plugin automatically adapts based on your current working directory.

### Multiple Locale Directories

Some projects split translations:

```
project/
├── public/locales/         ← Common translations
└── src/i18n/               ← Component-specific translations
```

Both are detected, and files are resolved from either location.

### Changing Project Structure

If you reorganize your project:

```bash
# Before
mv public/locales src/i18n

# After - no configuration change needed!
# Plugin automatically detects the new location
```

Just run `:I18nReload` and the plugin re-scans.

## Performance

Auto-detection is highly optimized:

1. **One-time scan**: Directories are scanned once, then cached
2. **Fast validation**: Uses async file system operations
3. **Path caching**: Resolved file paths are cached per locale
4. **Minimal overhead**: Only scans when first needed

## Troubleshooting

### No paths detected?

1. **Check your structure**:
   ```bash
   # Must have this structure:
   your-locale-dir/
   └── en/  (or any language code)
       └── common.json  (or any .json file)
   ```

2. **Enable verbose mode**:
   ```vim
   :I18nVerbose
   ```
   Then check for error messages.

3. **Verify working directory**:
   ```vim
   :pwd
   ```
   Make sure you're in the project root.

4. **Add custom search path**:
   ```lua
   require("i18n-view").setup({
     search_paths = {
       "your/actual/path",
     },
   })
   ```

### Wrong path detected?

If multiple paths are detected but you want to use a specific one:

```lua
require("i18n-view").setup({
  path = "preferred/path",
  auto_detect_path = false,  -- Disable auto-detection
})
```

### Path detection is slow?

1. Disable auto-detection and set path manually:
   ```lua
   require("i18n-view").setup({
     path = "known/path",
     auto_detect_path = false,
   })
   ```

2. Reduce search paths:
   ```lua
   require("i18n-view").setup({
     search_paths = {
       "public/locales",  -- Only search this one
     },
   })
   ```

## Examples

### Minimal Setup (Auto-Detection)

```lua
-- Zero configuration!
require("i18n-view").setup({
  locale = "en",
})
```

### Hybrid Approach

```lua
-- Fallback path with auto-detection
require("i18n-view").setup({
  locale = "en",
  path = "public/locales",     -- Used if auto-detection fails
  auto_detect_path = true,     -- Try auto-detection first
})
```

### Explicit Path

```lua
-- No auto-detection
require("i18n-view").setup({
  locale = "en",
  path = "locales",
  auto_detect_path = false,
})
```

## Advanced: How Detection Works Internally

```lua
-- Pseudo-code of the detection algorithm
function detect_locale_paths()
  local found_paths = {}
  
  for each search_path in config.search_paths do
    if directory_exists(search_path) then
      for each subdirectory in search_path do
        if contains_json_files(subdirectory) then
          add to found_paths
          break
        end
      end
    end
  end
  
  return found_paths
end

function resolve_file(namespace)
  for each detected_path in detected_paths do
    local file = detected_path / locale / namespace.json
    if file_exists(file) then
      cache and return file
    end
  end
  
  return first_detected_path / locale / namespace.json  -- fallback
end
```

## Benefits

✅ **Zero Configuration**: Works out of the box for most projects  
✅ **Flexible**: Adapts to different project structures  
✅ **Monorepo Friendly**: Works in complex multi-project setups  
✅ **Fast**: Cached results for optimal performance  
✅ **Reliable**: Falls back to manual path if needed  
✅ **Transparent**: Easy to check what was detected with `:I18nStatus`  

## Related Commands

- `:I18nStatus` - View detected paths
- `:I18nReload` - Re-scan for locale directories
- `:I18nClearCache` - Clear all caches including detected paths
- `:I18nVerbose` - Enable detailed logging for debugging

## See Also

- [README.md](README.md) - Main documentation
- [PATTERNS.md](PATTERNS.md) - Pattern reference
- [Configuration Options](README.md#configuration-options) - All config options

