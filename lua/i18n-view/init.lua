local M = {}

-- Namespace for virtual text overlays
local ns = vim.api.nvim_create_namespace("i18nview")
local uv = vim.loop

-- Default config
M.config = {
	enabled = true,
	locale = "en",
	path = "public/locales", -- base folder relative to cwd or absolute (can be nil for auto-detection)
	auto_detect_path = true, -- automatically detect locale paths if path is not set
	search_paths = { -- common locale directory patterns to search (used when auto_detect_path is true)
		"public/locales",
		"locales",
		"locale",
		"translations",
		"i18n",
		"lang",
		"languages",
		"src/locales",
		"src/locale",
		"src/i18n",
		"src/translations",
		"assets/i18n",
		"assets/locales",
		"resources/i18n",
		"resources/locales",
	},
	highlight = {
		fg = "#a9b1d6",
		bg = "#1a1b26",
	},
	prefix = "🌐 ",
	verbose = false, -- show error messages
	debounce_ms = 150,
	max_text_length = 80, -- truncate long translations
	cache_enabled = true,
	default_namespace = "common", -- default namespace when not specified
	display_mode = "overlay", -- "overlay" or "eol" (end-of-line)
	-- Auto-command configuration
	auto_commands = {
		-- Events that trigger showing translations
		show_events = { "CursorHold" }, -- Can also include: "CursorMoved", "CursorHoldI", "BufEnter", etc.
		-- Events that trigger clearing translations
		clear_events = { "InsertEnter", "BufLeave" }, -- Can also include: "CursorMoved", "TextChanged", etc.
		-- File patterns to watch
		file_patterns = { "*.tsx", "*.ts", "*.jsx", "*.js", "*.vue", "*.svelte" },
	},
	-- React i18n patterns (with namespace:key format)
	patterns = {
		-- Standard t() function with namespace
		"t%(['\"]([%w_-]+):([%w%.%d_-]+)['\"]", -- t('file:key') - allows numbers in keys
		"t%(`([%w_-]+):([%w%.%d_-]+)`", -- t(`file:key`)
		
		-- i18n object methods with namespace
		"i18n%.t%(['\"]([%w_-]+):([%w%.%d_-]+)['\"]", -- i18n.t('file:key')
		"i18n%.t%(`([%w_-]+):([%w%.%d_-]+)`", -- i18n.t(`file:key`)
		
		-- i18next object methods with namespace
		"i18next%.t%(['\"]([%w_-]+):([%w%.%d_-]+)['\"]", -- i18next.t('file:key')
		"i18next%.t%(`([%w_-]+):([%w%.%d_-]+)`", -- i18next.t(`file:key`)
		
		-- JSX expressions with namespace
		"{%s*t%(['\"]([%w_-]+):([%w%.%d_-]+)['\"]", -- {t('file:key')}
		"{%s*t%(`([%w_-]+):([%w%.%d_-]+)`", -- {t(`file:key`)}
		
		-- Vue i18n patterns with namespace
		"%$t%(['\"]([%w_-]+):([%w%.%d_-]+)['\"]", -- $t('file:key')
		"%$t%(`([%w_-]+):([%w%.%d_-]+)`", -- $t(`file:key`)
		"%$tc%(['\"]([%w_-]+):([%w%.%d_-]+)['\"]", -- $tc('file:key') - pluralization
		"%$tc%(`([%w_-]+):([%w%.%d_-]+)`", -- $tc(`file:key`)
		
		-- Svelte i18n patterns with namespace
		"{%$_%(['\"]([%w_-]+):([%w%.%d_-]+)['\"]", -- {$_('file:key')}
		"{%$_%(`([%w_-]+):([%w%.%d_-]+)`", -- {$_(`file:key`)}
		
		-- Translation functions with options object (extract key before comma)
		"t%(['\"]([%w_-]+):([%w%.%d_-]+)['\"]%s*,", -- t('file:key', {...})
		"t%(`([%w_-]+):([%w%.%d_-]+)`%s*,", -- t(`file:key`, {...})
		"i18n%.t%(['\"]([%w_-]+):([%w%.%d_-]+)['\"]%s*,", -- i18n.t('file:key', {...})
		"i18next%.t%(['\"]([%w_-]+):([%w%.%d_-]+)['\"]%s*,", -- i18next.t('file:key', {...})
		
		-- Gettext-style with namespace (underscore function)
		"_%(['\"]([%w_-]+):([%w%.%d_-]+)['\"]%)", -- _('file:key')
		"_%(`([%w_-]+):([%w%.%d_-]+)`%)", -- _(`file:key`)
	},
	-- Patterns without namespace (use default_namespace)
	patterns_no_namespace = {
		-- Standard t() function without namespace
		"t%(['\"]([%w%.%d_-]+)['\"]%)", -- t('key')
		"t%(`([%w%.%d_-]+)`%)", -- t(`key`)
		
		-- i18n object methods without namespace
		"i18n%.t%(['\"]([%w%.%d_-]+)['\"]%)", -- i18n.t('key')
		"i18n%.t%(`([%w%.%d_-]+)`%)", -- i18n.t(`key`)
		
		-- i18next object methods without namespace
		"i18next%.t%(['\"]([%w%.%d_-]+)['\"]%)", -- i18next.t('key')
		"i18next%.t%(`([%w%.%d_-]+)`%)", -- i18next.t(`key`)
		
		-- JSX expressions without namespace
		"{%s*t%(['\"]([%w%.%d_-]+)['\"]%)%s*}", -- {t('key')}
		"{%s*t%(`([%w%.%d_-]+)`%)%s*}", -- {t(`key`)}
		
		-- Vue i18n patterns without namespace
		"%$t%(['\"]([%w%.%d_-]+)['\"]%)", -- $t('key')
		"%$t%(`([%w%.%d_-]+)`%)", -- $t(`key`)
		"%$tc%(['\"]([%w%.%d_-]+)['\"]", -- $tc('key', count)
		"%$tc%(`([%w%.%d_-]+)`", -- $tc(`key`, count)
		
		-- Svelte i18n patterns without namespace
		"{%$_%(['\"]([%w%.%d_-]+)['\"]%)%s*}", -- {$_('key')}
		"{%$_%(`([%w%.%d_-]+)`%)%s*}", -- {$_(`key`)}
		
		-- Translation with options (extract key before comma)
		"t%(['\"]([%w%.%d_-]+)['\"]%s*,", -- t('key', {...})
		"t%(`([%w%.%d_-]+)`%s*,", -- t(`key`, {...})
		"i18n%.t%(['\"]([%w%.%d_-]+)['\"]%s*,", -- i18n.t('key', {...})
		"i18next%.t%(['\"]([%w%.%d_-]+)['\"]%s*,", -- i18next.t('key', {...})
		
		-- Gettext-style without namespace (underscore function)
		"_%(['\"]([%w%.%d_-]+)['\"]%)", -- _('key')
		"_%(`([%w%.%d_-]+)`%)", -- _(`key`)
	},
	-- Trans component patterns (JSX)
	trans_patterns = {
		'i18nKey%s*=%s*["\']([%w_-]+):([%w%.%d_-]+)["\']', -- i18nKey="file:key"
		'i18nKey%s*=%s*{["\']([%w_-]+):([%w%.%d_-]+)["\']', -- i18nKey={"file:key"}
	},
	trans_patterns_no_namespace = {
		'i18nKey%s*=%s*["\']([%w%.%d_-]+)["\']', -- i18nKey="key"
		'i18nKey%s*=%s*{["\']([%w%.%d_-]+)["\']', -- i18nKey={"key"}
	},
}

-- Cache for loaded JSON files
M.cache = {}
M.timer = nil
M.last_draw = { bufnr = nil, line = nil, tick = nil } -- Track last draw to avoid redundant redraws
M.detected_paths = nil -- Cache for detected locale paths
M.resolved_file_paths = {} -- Cache for resolved file paths

-- ========== Helper functions ========== --

local function log_error(message)
	if M.config.verbose then
		vim.notify("i18n-view: " .. message, vim.log.levels.WARN)
	end
end

local function log_debug(message)
	if M.config.verbose then
		vim.notify("i18n-view: " .. message, vim.log.levels.INFO)
	end
end

-- Detect available locale paths in the project
local function detect_locale_paths()
	if M.detected_paths then
		return M.detected_paths
	end
	
	local cwd = vim.fn.getcwd()
	local found_paths = {}
	
	for _, search_path in ipairs(M.config.search_paths) do
		local full_path = cwd .. "/" .. search_path
		-- Check if directory exists by trying to read it
		local handle = uv.fs_scandir(full_path)
		if handle then
			-- Check if it has locale subdirectories
			while true do
				local name, type = uv.fs_scandir_next(handle)
				if not name then break end
				
				if type == "directory" then
					-- Check if this subdirectory contains .json files
					local locale_handle = uv.fs_scandir(full_path .. "/" .. name)
					if locale_handle then
						while true do
							local file_name, file_type = uv.fs_scandir_next(locale_handle)
							if not file_name then break end
							
							if file_name:match("%.json$") then
								-- Found a valid locale directory structure
								table.insert(found_paths, search_path)
								log_debug(string.format("Detected locale path: %s", search_path))
								break
							end
						end
					end
					
					if #found_paths > 0 and found_paths[#found_paths] == search_path then
						break -- Already added this path
					end
				end
			end
		end
	end
	
	if #found_paths == 0 then
		log_error("No locale paths detected. Using configured path.")
		found_paths = { M.config.path }
	end
	
	M.detected_paths = found_paths
	return found_paths
end

-- Resolve file path by trying multiple locale directories
local function resolve_file_path(file)
	local cache_key = M.config.locale .. ":" .. file
	
	-- Check cache first
	if M.resolved_file_paths[cache_key] then
		return M.resolved_file_paths[cache_key]
	end
	
	local paths_to_try = {}
	
	-- If auto_detect_path is enabled and path is not explicitly set, detect paths
	if M.config.auto_detect_path and (not M.config.path or M.config.path == "") then
		paths_to_try = detect_locale_paths()
	else
		-- Use configured path
		paths_to_try = { M.config.path }
	end
	
	-- Try each path
	for _, base_path in ipairs(paths_to_try) do
		local locale_path = string.format("%s/%s/%s.json", base_path, M.config.locale, file)
		
		-- Check if file exists
		local stat = uv.fs_stat(locale_path)
		if stat and stat.type == "file" then
			M.resolved_file_paths[cache_key] = locale_path
			log_debug(string.format("Resolved %s to %s", file, locale_path))
			return locale_path
		end
	end
	
	-- File not found in any path
	local locale_path = string.format("%s/%s/%s.json", paths_to_try[1] or M.config.path, M.config.locale, file)
	log_debug(string.format("File not found: %s", locale_path))
	return locale_path -- Return first path even if not found (for error messages)
end

-- Synchronous JSON reader with error handling
local function read_json_sync(path)
	local f, err = io.open(path, "r")
	if not f then
		log_error(string.format("Could not open %s: %s", path, err or "unknown error"))
		return nil
	end
	local content = f:read("*a")
	f:close()

	if not content or content == "" then
		log_error(string.format("Empty file: %s", path))
		return nil
	end

	local ok, data = pcall(vim.fn.json_decode, content)
	if not ok then
		log_error(string.format("Invalid JSON in %s: %s", path, data))
		return nil
	end
	return data
end

-- Async JSON reader (non-blocking)
local function read_json_async(path, callback)
	uv.fs_open(path, "r", 438, function(err, fd)
		if err then
			log_error(string.format("Could not open %s: %s", path, err))
			callback(nil)
			return
		end

		uv.fs_fstat(fd, function(err, stat)
			if err then
				uv.fs_close(fd)
				log_error(string.format("Could not stat %s: %s", path, err))
				callback(nil)
				return
			end

			uv.fs_read(fd, stat.size, 0, function(err, data)
				uv.fs_close(fd)
				if err then
					log_error(string.format("Could not read %s: %s", path, err))
					callback(nil)
					return
				end

				local ok, decoded = pcall(vim.fn.json_decode, data)
				if not ok then
					log_error(string.format("Invalid JSON in %s: %s", path, decoded))
					callback(nil)
					return
				end

				callback(decoded)
			end)
		end)
	end)
end

-- Get translation data with caching (sync version)
local function get_translation_data_sync(file)
	local cache_key = M.config.locale .. ":" .. file

	-- Return cached data if available
	if M.config.cache_enabled and M.cache[cache_key] then
		return M.cache[cache_key]
	end

	-- Resolve the file path (may try multiple locations)
	local locale_path = resolve_file_path(file)

	-- Load and cache
	local data = read_json_sync(locale_path)
	if data and M.config.cache_enabled then
		M.cache[cache_key] = data
	end
	return data
end

-- Get translation data with caching (async version)
local function get_translation_data_async(file, callback)
	local cache_key = M.config.locale .. ":" .. file

	-- Return cached data if available
	if M.config.cache_enabled and M.cache[cache_key] then
		vim.schedule(function()
			callback(M.cache[cache_key])
		end)
		return
	end

	-- Resolve the file path (may try multiple locations)
	local locale_path = resolve_file_path(file)

	-- Async loading with vim.schedule for safety
	read_json_async(locale_path, function(data)
		if data and M.config.cache_enabled then
			M.cache[cache_key] = data
		end
		vim.schedule(function()
			callback(data)
		end)
	end)
end

-- Resolve nested keys (e.g., "user.profile.name")
local function resolve_key(tbl, keypath)
	if not tbl or type(tbl) ~= "table" then
		return nil
	end

	local cur = tbl
	for key in string.gmatch(keypath, "([^.]+)") do
		cur = cur and cur[key]
		if not cur then
			return nil
		end
	end
	return cur
end

-- Calculate display width (handles Unicode properly)
local function str_width(str)
	return vim.fn.strdisplaywidth(str)
end

-- Truncate string safely with Unicode support
local function truncate_string(str, max_width)
	local width = str_width(str)
	if width <= max_width then
		return str
	end

	-- Binary search for the right character count
	local char_count = vim.fn.strchars(str)
	local low, high = 1, char_count

	while low < high do
		local mid = math.floor((low + high + 1) / 2)
		local substr = vim.fn.strcharpart(str, 0, mid)
		if str_width(substr) + 1 <= max_width then -- +1 for ellipsis
			low = mid
		else
			high = mid - 1
		end
	end

	return vim.fn.strcharpart(str, 0, low) .. "…"
end

-- Pad string to match original width
local function pad_string(str, target_width)
	local current_width = str_width(str)
	if current_width >= target_width then
		return str
	end
	return str .. string.rep(" ", target_width - current_width)
end

-- Create extmark based on display mode
local function create_extmark(bufnr, lnum, col, virt_text, orig_width)
	local display_mode = M.config.display_mode or "overlay"
	
	if display_mode == "eol" then
		-- End-of-line mode: show translation at the end of the line
		-- First clear any existing overlay at this position
		pcall(function()
			vim.api.nvim_buf_clear_namespace(bufnr, ns, lnum, lnum + 1)
			vim.api.nvim_buf_set_extmark(bufnr, ns, lnum, 0, {
				virt_text = { { virt_text, "I18nOverlay" } },
				virt_text_pos = "eol",
				hl_mode = "combine",
				priority = 100,
			})
		end)
	else
		-- Overlay mode: replace the translation key with the translation
		-- First clear any existing EOL extmarks on this line
		pcall(function()
			vim.api.nvim_buf_clear_namespace(bufnr, ns, lnum, lnum + 1)
		end)
		
		-- Match width of original text for overlay mode
		local virt_width = str_width(virt_text)
		if virt_width > orig_width then
			virt_text = truncate_string(virt_text, orig_width)
		elseif virt_width < orig_width then
			virt_text = pad_string(virt_text, orig_width)
		end
		
		pcall(function()
			vim.api.nvim_buf_set_extmark(bufnr, ns, lnum, col, {
				virt_text = { { virt_text, "I18nOverlay" } },
				virt_text_pos = "overlay",
				hl_mode = "combine",
				priority = 100,
			})
		end)
	end
end

-- Helper to find the quote/backtick positions for overlay
local function find_quote_positions(line, file, key, search_start)
	local full_key = file .. ":" .. key
	
	-- Search for the full key with different quote styles
	local quote_styles = {
		{ open = "'", close = "'" },
		{ open = '"', close = '"' },
		{ open = "`", close = "`" },
	}
	
	for _, style in ipairs(quote_styles) do
		local search_pattern = style.open .. full_key .. style.close
		local q_start, q_end = string.find(line, search_pattern, search_start, true)
		if q_start then
			-- Return position of opening quote and closing quote (0-indexed for extmark)
			return q_start - 1, q_end - q_start + 1
		end
	end
	
	return nil, nil
end

-- Helper to find quote positions for keys without namespace
local function find_quote_positions_no_namespace(line, key, search_start)
	-- Search for the key with different quote styles
	local quote_styles = {
		{ open = "'", close = "'" },
		{ open = '"', close = '"' },
		{ open = "`", close = "`" },
	}
	
	for _, style in ipairs(quote_styles) do
		local search_pattern = style.open .. key .. style.close
		local q_start, q_end = string.find(line, search_pattern, search_start, true)
		if q_start then
			-- Return position of opening quote and closing quote (0-indexed for extmark)
			return q_start - 1, q_end - q_start + 1
		end
	end
	
	return nil, nil
end

-- Helper to find quote positions in Trans component with namespace
local function find_trans_quote_positions(line, file, key, search_start)
	local full_key = file .. ":" .. key
	
	-- Search for the full key in Trans component i18nKey attribute
	local quote_styles = {
		{ open = '"', close = '"' },
		{ open = "'", close = "'" },
	}
	
	for _, style in ipairs(quote_styles) do
		-- Try direct attribute value: i18nKey="key"
		local search_pattern = "i18nKey%s*=%s*" .. style.open .. full_key .. style.close
		local attr_start, attr_end = string.find(line, search_pattern, search_start)
		if attr_start then
			-- Find the quote positions within the match
			local q_start = string.find(line, style.open .. full_key, search_start, true)
			if q_start then
				return q_start - 1, #full_key + 2 -- +2 for quotes
			end
		end
		
		-- Try JSX expression: i18nKey={"key"}
		search_pattern = "i18nKey%s*=%s*{" .. style.open .. full_key .. style.close
		attr_start, attr_end = string.find(line, search_pattern, search_start)
		if attr_start then
			-- Find the quote positions within the match
			local q_start = string.find(line, style.open .. full_key, search_start, true)
			if q_start then
				return q_start - 1, #full_key + 2 -- +2 for quotes
			end
		end
	end
	
	return nil, nil
end

-- Helper to find quote positions in Trans component without namespace
local function find_trans_quote_positions_no_namespace(line, key, search_start)
	-- Search for the key in Trans component i18nKey attribute
	local quote_styles = {
		{ open = '"', close = '"' },
		{ open = "'", close = "'" },
	}
	
	for _, style in ipairs(quote_styles) do
		-- Try direct attribute value: i18nKey="key"
		local search_pattern = "i18nKey%s*=%s*" .. style.open .. key .. style.close
		local attr_start, attr_end = string.find(line, search_pattern, search_start)
		if attr_start then
			-- Find the quote positions within the match
			local q_start = string.find(line, style.open .. key, search_start, true)
			if q_start then
				return q_start - 1, #key + 2 -- +2 for quotes
			end
		end
		
		-- Try JSX expression: i18nKey={"key"}
		search_pattern = "i18nKey%s*=%s*{" .. style.open .. key .. style.close
		attr_start, attr_end = string.find(line, search_pattern, search_start)
		if attr_start then
			-- Find the quote positions within the match
			local q_start = string.find(line, style.open .. key, search_start, true)
			if q_start then
				return q_start - 1, #key + 2 -- +2 for quotes
			end
		end
	end
	
	return nil, nil
end

-- Find multi-line translation keys
local function find_multiline_keys(bufnr, start_line, end_line)
	local results = {}
	local lines = vim.api.nvim_buf_get_lines(bufnr, start_line, end_line, false)
	
	-- Multi-line patterns: t( or i18n.t( or i18next.t( or $t( or $_( or _( followed by key on next line(s)
	local open_patterns = {
		"t%s*%(",
		"i18n%.t%s*%(",
		"i18next%.t%s*%(",
		"{%s*t%s*%(",
		"%$t%s*%(",
		"%$tc%s*%(",
		"{%$_%s*%(",  -- Svelte {$_(...)}
		"_%s*%(",      -- Gettext-style _()
	}
	
	for i, line in ipairs(lines) do
		local lnum = start_line + i - 1
		
		-- Check if line has opening pattern
		for _, open_pattern in ipairs(open_patterns) do
			local open_pos = line:find(open_pattern)
			if open_pos then
				-- Check if the key is on the same line or next lines
				local search_start = open_pos
				
				-- Look for the quoted key (might be on this line or next few lines)
				for j = 0, 3 do -- Look ahead up to 3 lines
					if i + j > #lines then break end
					
					local search_line = lines[i + j]
					local search_lnum = lnum + j
					
					-- Try to find quoted key with namespace on this line
					local quote_patterns_with_namespace = {
						"['\"]([%w_-]+):([%w%.%d_-]+)['\"]",
						"`([%w_-]+):([%w%.%d_-]+)`",
					}
					
					local found = false
					for _, quote_pattern in ipairs(quote_patterns_with_namespace) do
						local file, key = search_line:match(quote_pattern)
						if file and key then
							-- Found it! Now find the exact quote positions
							local quote_col, quote_width = find_quote_positions(search_line, file, key, 1)
							if quote_col and quote_width then
								table.insert(results, {
									lnum = search_lnum,
									col = quote_col,
									width = quote_width,
									file = file,
									key = key,
									line = search_line,
									has_namespace = true,
								})
								found = true
							end
							break
						end
					end
					
					-- If not found with namespace, try without namespace
					if not found then
						local quote_patterns_no_namespace = {
							"['\"]([%w%.%d_-]+)['\"]",
							"`([%w%.%d_-]+)`",
						}
						
						for _, quote_pattern in ipairs(quote_patterns_no_namespace) do
							local key = search_line:match(quote_pattern)
							if key and not key:match(":") then -- Make sure it's not a namespace:key pattern
								-- Use default namespace
								local file = M.config.default_namespace
								
								-- Found it! Now find the exact quote positions
								local quote_col, quote_width = find_quote_positions_no_namespace(search_line, key, 1)
								if quote_col and quote_width then
									table.insert(results, {
										lnum = search_lnum,
										col = quote_col,
										width = quote_width,
										file = file,
										key = key,
										line = search_line,
										has_namespace = false,
									})
									found = true
								end
								break
							end
						end
					end
					
					if found then
						break
					end
				end
			end
		end
	end
	
	return results
end

-- Draw overlays for a specific buffer (synchronous version)
local function draw_overlay(bufnr)
	if not M.config.enabled then
		return
	end
	
	-- Get current cursor position and buffer change tick
	local cursor_line = vim.api.nvim_win_get_cursor(0)[1]
	local changedtick = vim.api.nvim_buf_get_var(bufnr, "changedtick")
	
	-- Skip if we've already drawn for this exact position and buffer state
	if M.last_draw.bufnr == bufnr 
		and M.last_draw.line == cursor_line 
		and M.last_draw.tick == changedtick then
		return
	end
	
	-- Update last draw info
	M.last_draw.bufnr = bufnr
	M.last_draw.line = cursor_line
	M.last_draw.tick = changedtick
	
	vim.api.nvim_buf_clear_namespace(bufnr, ns, 0, -1)

	-- Only process visible lines for performance
	local start_line = vim.fn.line("w0") - 1
	local end_line = vim.fn.line("w$")

	local lines = vim.api.nvim_buf_get_lines(bufnr, start_line, end_line, false)
	local processed = {} -- Track processed positions to avoid duplicates

	-- First, handle single-line patterns with namespace
	for i, line in ipairs(lines) do
		local lnum = start_line + i - 1

		-- Try all configured patterns (with namespace)
		for _, pattern in ipairs(M.config.patterns) do
			local init = 1

			while true do
				local match_start, match_end, file, key = string.find(line, pattern, init)
				if not match_start then
					break
				end

				-- Get translation data (synchronous)
				local data = get_translation_data_sync(file)
				if data then
					local text = resolve_key(data, key)
					if type(text) == "string" then
						-- Find the exact quote positions to overlay
						local quote_col, quote_width = find_quote_positions(line, file, key, init)
						
						if quote_col and quote_width then
							local pos_key = string.format("%d:%d", lnum, quote_col)
							processed[pos_key] = true
							
							-- Prepare virtual text
							local virt_text = M.config.prefix .. text

							-- Truncate if too long globally
							if M.config.max_text_length > 0 and #text > M.config.max_text_length then
								virt_text = M.config.prefix
									.. truncate_string(text, M.config.max_text_length - str_width(M.config.prefix))
							end

							-- Get the original text width (including quotes)
							local original_text = line:sub(quote_col + 1, quote_col + quote_width)
							local orig_width = str_width(original_text)

							-- Create extmark based on display mode
							create_extmark(bufnr, lnum, quote_col, virt_text, orig_width)
						end
					end
				end

				init = match_end + 1
			end
		end
		
		-- Handle patterns without namespace (use default namespace)
		for _, pattern in ipairs(M.config.patterns_no_namespace) do
			local init = 1

			while true do
				local match_start, match_end, key = string.find(line, pattern, init)
				if not match_start then
					break
				end

				-- Use default namespace
				local file = M.config.default_namespace
				
				-- Get translation data (synchronous)
				local data = get_translation_data_sync(file)
				if data then
					local text = resolve_key(data, key)
					if type(text) == "string" then
						-- Find the exact quote positions to overlay (without namespace)
						local quote_col, quote_width = find_quote_positions_no_namespace(line, key, init)
						
						if quote_col and quote_width then
							local pos_key = string.format("%d:%d", lnum, quote_col)
							
							-- Skip if already processed by namespace pattern
							if not processed[pos_key] then
							processed[pos_key] = true
							
							-- Prepare virtual text
							local virt_text = M.config.prefix .. text

							-- Truncate if too long globally
							if M.config.max_text_length > 0 and #text > M.config.max_text_length then
								virt_text = M.config.prefix
									.. truncate_string(text, M.config.max_text_length - str_width(M.config.prefix))
							end

							-- Get the original text width (including quotes)
							local original_text = line:sub(quote_col + 1, quote_col + quote_width)
							local orig_width = str_width(original_text)

							-- Create extmark based on display mode
							create_extmark(bufnr, lnum, quote_col, virt_text, orig_width)
							end
						end
					end
				end

				init = match_end + 1
			end
		end
		
		-- Handle Trans component patterns with namespace
		for _, pattern in ipairs(M.config.trans_patterns) do
			local init = 1

			while true do
				local match_start, match_end, file, key = string.find(line, pattern, init)
				if not match_start then
					break
				end

				-- Get translation data (synchronous)
				local data = get_translation_data_sync(file)
				if data then
					local text = resolve_key(data, key)
					if type(text) == "string" then
						-- Find the exact quote positions to overlay in Trans component
						local quote_col, quote_width = find_trans_quote_positions(line, file, key, init)
						
						if quote_col and quote_width then
							local pos_key = string.format("%d:%d", lnum, quote_col)
							
							-- Skip if already processed
		if not processed[pos_key] then
							processed[pos_key] = true
							
							-- Prepare virtual text
							local virt_text = M.config.prefix .. text

							-- Truncate if too long globally
							if M.config.max_text_length > 0 and #text > M.config.max_text_length then
								virt_text = M.config.prefix
									.. truncate_string(text, M.config.max_text_length - str_width(M.config.prefix))
							end

							-- Get the original text width (including quotes)
							local original_text = line:sub(quote_col + 1, quote_col + quote_width)
							local orig_width = str_width(original_text)
							local virt_width = str_width(virt_text)

							-- Match width of original text (with quotes)
							if virt_width > orig_width then
								virt_text = truncate_string(virt_text, orig_width)
							elseif virt_width < orig_width then
								virt_text = pad_string(virt_text, orig_width)
							end

							-- Set extmark with overlay at the opening quote position
							pcall(function()
								vim.api.nvim_buf_set_extmark(bufnr, ns, lnum, quote_col, {
									virt_text = { { virt_text, "I18nOverlay" } },
									virt_text_pos = "overlay",
									hl_mode = "combine",
									priority = 100,
								})
							end)
							end
						end
					end
				end

				init = match_end + 1
			end
		end
		
		-- Handle Trans component patterns without namespace
		for _, pattern in ipairs(M.config.trans_patterns_no_namespace) do
			local init = 1

			while true do
				local match_start, match_end, key = string.find(line, pattern, init)
				if not match_start then
					break
				end

				-- Use default namespace
				local file = M.config.default_namespace
				
				-- Get translation data (synchronous)
				local data = get_translation_data_sync(file)
			if data then
					local text = resolve_key(data, key)
				if type(text) == "string" then
						-- Find the exact quote positions to overlay in Trans component (no namespace)
						local quote_col, quote_width = find_trans_quote_positions_no_namespace(line, key, init)
						
						if quote_col and quote_width then
							local pos_key = string.format("%d:%d", lnum, quote_col)
							
							-- Skip if already processed
							if not processed[pos_key] then
								processed[pos_key] = true
								
					-- Prepare virtual text
					local virt_text = M.config.prefix .. text

					-- Truncate if too long globally
					if M.config.max_text_length > 0 and #text > M.config.max_text_length then
						virt_text = M.config.prefix
							.. truncate_string(text, M.config.max_text_length - str_width(M.config.prefix))
					end

					-- Get the original text width (including quotes)
								local original_text = line:sub(quote_col + 1, quote_col + quote_width)
					local orig_width = str_width(original_text)
					local virt_width = str_width(virt_text)

					-- Match width of original text (with quotes)
					if virt_width > orig_width then
						virt_text = truncate_string(virt_text, orig_width)
					elseif virt_width < orig_width then
						virt_text = pad_string(virt_text, orig_width)
					end

					-- Set extmark with overlay at the opening quote position
					pcall(function()
									vim.api.nvim_buf_set_extmark(bufnr, ns, lnum, quote_col, {
							virt_text = { { virt_text, "I18nOverlay" } },
							virt_text_pos = "overlay",
							hl_mode = "combine",
							priority = 100,
						})
					end)
							end
						end
					end
				end

				init = match_end + 1
			end
		end
	end
	
	-- Then, handle multi-line patterns
	local multiline_matches = find_multiline_keys(bufnr, start_line, end_line)
	for _, match in ipairs(multiline_matches) do
		local pos_key = string.format("%d:%d", match.lnum, match.col)
		
		-- Skip if already processed by single-line pattern
		if not processed[pos_key] then
			local data = get_translation_data_sync(match.file)
			if data then
				local text = resolve_key(data, match.key)
				if type(text) == "string" then
					-- Prepare virtual text
					local virt_text = M.config.prefix .. text

					-- Truncate if too long globally
					if M.config.max_text_length > 0 and #text > M.config.max_text_length then
						virt_text = M.config.prefix
							.. truncate_string(text, M.config.max_text_length - str_width(M.config.prefix))
					end

					-- Get the original text width (including quotes)
					local original_text = match.line:sub(match.col + 1, match.col + match.width)
					local orig_width = str_width(original_text)

					-- Create extmark based on display mode
					create_extmark(bufnr, match.lnum, match.col, virt_text, orig_width)
				end
			end
		end
	end
end

-- Debounced overlay drawing
local function draw_overlay_debounced(bufnr)
	if M.timer then
		M.timer:stop()
	end

	M.timer = vim.defer_fn(function()
		draw_overlay(bufnr)
		M.timer = nil
	end, M.config.debounce_ms)
end

-- ========== Treesitter Integration ========== --

local function draw_overlay_with_treesitter(bufnr)
	vim.api.nvim_buf_clear_namespace(bufnr, ns, 0, -1)
	if not M.config.enabled then
		return
	end

	-- Check if treesitter is available
	local has_parser, parser = pcall(vim.treesitter.get_parser, bufnr)
	if not has_parser then
		-- Fallback to regex matching
		draw_overlay(bufnr)
		return
	end

	local lang = parser:lang()
	if not (lang == "typescript" or lang == "tsx" or lang == "javascript" or lang == "jsx") then
		return
	end

	-- Get the tree
	local trees = parser:parse()
	if not trees or #trees == 0 then
		draw_overlay(bufnr)
		return
	end

	local root = trees[1]:root()

	-- Query for t() function calls
	local query_string = [[
    (call_expression
      function: [
        (identifier) @func
        (member_expression
          object: (identifier)
          property: (property_identifier) @method)
      ]
      arguments: (arguments
        (string) @key))
  ]]

	local ok, query = pcall(vim.treesitter.query.parse, lang, query_string)
	if not ok then
		-- Fallback to regex if query fails
		draw_overlay(bufnr)
		return
	end

	for pattern, match, metadata in query:iter_matches(root, bufnr, 0, -1) do
		for id, node in pairs(match) do
			local capture_name = query.captures[id]

			if capture_name == "key" then
				local start_row, start_col, end_row, end_col = node:range()
				local full_text = vim.treesitter.get_node_text(node, bufnr)

				-- Get text without quotes for parsing
				local text = full_text:gsub("^['\"`]", ""):gsub("['\"`]$", "")

				-- Parse file:key format
				local file, key = text:match("^([%w_-]+):([%w%._-]+)$")
				if file and key then
					local data = get_translation_data_sync(file)
					if data then
						local translation = resolve_key(data, key)
						if type(translation) == "string" then
							local virt_text = M.config.prefix .. translation

							if M.config.max_text_length > 0 and #translation > M.config.max_text_length then
								virt_text = M.config.prefix
									.. truncate_string(
										translation,
										M.config.max_text_length - str_width(M.config.prefix)
									)
							end

							-- Use the full text width (including quotes) for overlay
							local orig_width = str_width(full_text)
							local virt_width = str_width(virt_text)

							-- Match width of original text (with quotes)
							if virt_width > orig_width then
								virt_text = truncate_string(virt_text, orig_width)
							elseif virt_width < orig_width then
								virt_text = pad_string(virt_text, orig_width)
							end

							-- Create extmark based on display mode
							create_extmark(bufnr, start_row, start_col, virt_text, orig_width)
						end
					end
				end
			end
		end
	end
end

-- ========== Autocommands ========== --

function M.attach_autocmds()
	local group = vim.api.nvim_create_augroup("I18nView", { clear = true })
	
	local show_events = M.config.auto_commands.show_events or { "CursorHold" }
	local clear_events = M.config.auto_commands.clear_events or { "InsertEnter", "BufLeave" }
	local file_patterns = M.config.auto_commands.file_patterns or { "*.tsx", "*.ts", "*.jsx", "*.js", "*.vue", "*.svelte" }

	-- Create autocmds for show events
	if #show_events > 0 then
		vim.api.nvim_create_autocmd(show_events, {
			group = group,
			pattern = file_patterns,
			callback = function(ev)
				if M.config.enabled then
					draw_overlay_debounced(ev.buf)
				end
			end,
		})
	end

	-- Create autocmds for clear events
	if #clear_events > 0 then
		vim.api.nvim_create_autocmd(clear_events, {
			group = group,
			pattern = file_patterns,
			callback = function(ev)
				vim.api.nvim_buf_clear_namespace(ev.buf, ns, 0, -1)
				M.last_draw = { bufnr = nil, line = nil, tick = nil }
			end,
		})
	end
	
	-- Always clear on insert leave to prepare for next trigger
	vim.api.nvim_create_autocmd("InsertLeave", {
		group = group,
		pattern = file_patterns,
		callback = function(ev)
			M.last_draw = { bufnr = nil, line = nil, tick = nil }
		end,
	})
	
	-- Always clear on text change
	vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI" }, {
		group = group,
		pattern = file_patterns,
		callback = function(ev)
			vim.api.nvim_buf_clear_namespace(ev.buf, ns, 0, -1)
			M.last_draw = { bufnr = nil, line = nil, tick = nil }
		end,
	})
end

-- ========== User Commands ========== --

function M.toggle()
	M.config.enabled = not M.config.enabled
	local status = M.config.enabled and "enabled" or "disabled"
	vim.notify("i18n-view: " .. status, vim.log.levels.INFO)
	vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
	M.last_draw = { bufnr = nil, line = nil, tick = nil }
end

function M.set_locale(locale)
	M.config.locale = locale
	M.cache = {} -- Clear cache when locale changes
	M.resolved_file_paths = {} -- Clear resolved paths when locale changes
	M.last_draw = { bufnr = nil, line = nil, tick = nil }
	vim.notify("i18n-view locale: " .. locale, vim.log.levels.INFO)
	if M.config.enabled then
		draw_overlay_debounced(0)
	end
end

function M.reload()
	M.cache = {} -- Clear cache
	M.detected_paths = nil -- Clear detected paths cache
	M.resolved_file_paths = {} -- Clear resolved file paths cache
	M.last_draw = { bufnr = nil, line = nil, tick = nil }
	if M.config.enabled then
		draw_overlay_debounced(0)
	else
		vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
	end
end

function M.show()
	-- Force show overlay immediately (for testing)
	M.last_draw = { bufnr = nil, line = nil, tick = nil } -- Reset to force redraw
	if M.config.enabled then
		draw_overlay(vim.api.nvim_get_current_buf())
	else
		vim.notify("i18n-view is disabled. Run :I18nToggle to enable", vim.log.levels.WARN)
	end
end

function M.clear_cache()
	M.cache = {}
	M.detected_paths = nil
	M.resolved_file_paths = {}
	M.last_draw = { bufnr = nil, line = nil, tick = nil }
	vim.notify("i18n-view: Cache cleared", vim.log.levels.INFO)
end

function M.toggle_verbose()
	M.config.verbose = not M.config.verbose
	local status = M.config.verbose and "enabled" or "disabled"
	vim.notify("i18n-view verbose mode: " .. status, vim.log.levels.INFO)
end

function M.status()
	local cache_size = 0
	for _ in pairs(M.cache) do
		cache_size = cache_size + 1
	end
	
	local resolved_paths_count = 0
	for _ in pairs(M.resolved_file_paths) do
		resolved_paths_count = resolved_paths_count + 1
	end

	local lines = {
		"i18n-view Status:",
		"  Enabled: " .. tostring(M.config.enabled),
		"  Locale: " .. M.config.locale,
		"  Display mode: " .. M.config.display_mode,
		"  Configured Path: " .. (M.config.path or "not set"),
		"  Auto-detect: " .. tostring(M.config.auto_detect_path),
		"  Cache entries: " .. cache_size,
		"  Resolved paths: " .. resolved_paths_count,
		"  Verbose: " .. tostring(M.config.verbose),
		"  Debounce: " .. M.config.debounce_ms .. "ms",
		"  Max text length: " .. M.config.max_text_length,
		"  Default namespace: " .. M.config.default_namespace,
		"  Show events: " .. table.concat(M.config.auto_commands.show_events, ", "),
		"  Clear events: " .. table.concat(M.config.auto_commands.clear_events, ", "),
	}
	
	-- Show detected paths if available
	if M.detected_paths and #M.detected_paths > 0 then
		table.insert(lines, "  Detected locale paths:")
		for i, path in ipairs(M.detected_paths) do
			table.insert(lines, "    " .. i .. ". " .. path)
		end
	elseif M.config.auto_detect_path then
		table.insert(lines, "  Detected paths: (not yet scanned)")
	end

	vim.notify(table.concat(lines, "\n"), vim.log.levels.INFO)
end

function M.toggle_display_mode()
	if M.config.display_mode == "overlay" then
		M.config.display_mode = "eol"
	else
		M.config.display_mode = "overlay"
	end
	
	vim.notify("i18n-view display mode: " .. M.config.display_mode, vim.log.levels.INFO)
	
	-- Clear all existing overlays and refresh with new mode
	if M.config.enabled then
		local bufnr = vim.api.nvim_get_current_buf()
		vim.api.nvim_buf_clear_namespace(bufnr, ns, 0, -1)
		M.last_draw = { bufnr = nil, line = nil, tick = nil }
		draw_overlay_debounced(bufnr)
	end
end

function M.set_display_mode(mode)
	if mode ~= "overlay" and mode ~= "eol" then
		vim.notify("i18n-view: Invalid display mode. Use 'overlay' or 'eol'", vim.log.levels.ERROR)
		return
	end
	
	M.config.display_mode = mode
	vim.notify("i18n-view display mode: " .. mode, vim.log.levels.INFO)
	
	-- Clear all existing overlays and refresh with new mode
	if M.config.enabled then
		local bufnr = vim.api.nvim_get_current_buf()
		vim.api.nvim_buf_clear_namespace(bufnr, ns, 0, -1)
		M.last_draw = { bufnr = nil, line = nil, tick = nil }
		draw_overlay_debounced(bufnr)
	end
end

-- ========== Setup ========== --

function M.setup(opts)
	M.config = vim.tbl_deep_extend("force", M.config, opts or {})

	-- Set highlight
	vim.api.nvim_set_hl(0, "I18nOverlay", M.config.highlight)

	-- Attach autocommands
	M.attach_autocmds()

	-- Register user commands
	vim.api.nvim_create_user_command("I18nToggle", M.toggle, { desc = "Toggle i18n-view" })

	vim.api.nvim_create_user_command("I18nLocale", function(args)
		M.set_locale(args.args)
	end, { nargs = 1, desc = "Set i18n locale" })

	vim.api.nvim_create_user_command("I18nReload", M.reload, { desc = "Reload i18n translations" })

	vim.api.nvim_create_user_command("I18nClearCache", M.clear_cache, { desc = "Clear i18n cache" })

	vim.api.nvim_create_user_command("I18nStatus", M.status, { desc = "Show i18n-view status" })

	vim.api.nvim_create_user_command("I18nVerbose", M.toggle_verbose, { desc = "Toggle verbose mode" })

	vim.api.nvim_create_user_command("I18nShow", M.show, { desc = "Force show i18n overlay (for testing)" })

	vim.api.nvim_create_user_command("I18nDisplayMode", function(args)
		if args.args == "" then
			-- No argument: toggle between modes
			M.toggle_display_mode()
		else
			-- Argument provided: set specific mode
			M.set_display_mode(args.args)
		end
	end, {
		nargs = "?",
		complete = function()
			return { "overlay", "eol" }
		end,
		desc = "Toggle or set display mode (overlay/eol)",
	})

	log_debug("i18n-view initialized with locale: " .. M.config.locale)
end

return M

