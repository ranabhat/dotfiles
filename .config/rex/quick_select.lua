-- Quick select, modelled on WezTerm's QuickSelect (ctrl+shift+space).
-- Rex can't draw labels over the terminal, so the labeled matches are shown
-- in a floating pane and the helper script copies the one whose label you type.
local M = {}

local terminal = "com.superlogical.terminal"
local helper = os.getenv("HOME") .. "/.config/rex/bin/quick-select"

-- Same label alphabet as WezTerm's quick_select_alphabet default.
local alphabet = "asdfqwerzxcvjklmiuopghtybn"
local max_matches = 60

local uuid_pat = "^" .. string.rep("%x", 8) .. "%-" .. string.rep("%x", 4) .. "%-"
	.. string.rep("%x", 4) .. "%-" .. string.rep("%x", 4) .. "%-" .. string.rep("%x", 12) .. "$"

-- Ported from WezTerm's quick_select_patterns. Lua patterns have no {n}
-- quantifier, so repeats are spelled out. Like WezTerm, these are searched
-- anywhere in a line, not only as whole words.
M.patterns = {
	{ kind = "csid", pattern = string.rep("[A-Z2-7]", 10) }, -- [A-Z2-7]{10}
	{ kind = "csid", pattern = "tolppa40A36BxC4_%d%d%d%d%d" }, -- tolppa40A36BxC4_\d{5}
}

local function classify(tok)
	if tok:match("^%a[%w+.-]*://.+") then
		return "url", tok
	end
	if tok:match(uuid_pat) then
		return "uuid", tok
	end
	if tok:match("^%d+%.%d+%.%d+%.%d+$") or tok:match("^%d+%.%d+%.%d+%.%d+:%d+$") then
		return "ip", tok
	end
	-- WezTerm's [0-9a-f]{7,40}
	if #tok >= 7 and #tok <= 40 and tok:match("^[0-9a-f]+$") then
		return "sha", tok
	end
	local path = (tok:gsub(":%d+.*$", ""))
	if path:find("/", 1, true) and path:match("^[~%w%._%-/]+$") and path:match("%w") then
		return "path", path
	end
end

-- Returns matches nearest the bottom of the screen first, like WezTerm.
function M.find_matches(text, max_lines)
	local lines = {}
	for line in (text .. "\n"):gmatch("(.-)\n") do
		lines[#lines + 1] = line
	end
	local first = 1
	if max_lines and #lines > max_lines then
		first = #lines - max_lines + 1
	end

	local matches, seen = {}, {}
	for i = #lines, first, -1 do
		local found = {}
		for pos, tok in lines[i]:gmatch('()([^%s"\'`<>%(%)%[%]{}|,;]+)') do
			tok = (tok:gsub("^[:.]+", ""))
			tok = (tok:gsub("[:.!?]+$", ""))
			local kind, value = classify(tok)
			if kind then
				found[#found + 1] = { pos = pos, kind = kind, value = value }
			end
		end
		for _, p in ipairs(M.patterns) do
			for pos, value in lines[i]:gmatch("()(" .. p.pattern .. ")") do
				found[#found + 1] = { pos = pos, kind = p.kind, value = value }
			end
		end
		table.sort(found, function(a, b)
			return a.pos < b.pos
		end)
		for _, m in ipairs(found) do
			if not seen[m.value] then
				seen[m.value] = true
				matches[#matches + 1] = { kind = m.kind, value = m.value }
				if #matches >= max_matches then
					return matches
				end
			end
		end
	end
	return matches
end

-- Single letters while they last, otherwise two letters for every match,
-- so no label is a prefix of another.
function M.labels(n)
	local letters = {}
	for c in alphabet:gmatch(".") do
		letters[#letters + 1] = c
	end
	local out = {}
	if n <= #letters then
		for i = 1, n do
			out[i] = letters[i]
		end
		return out
	end
	for _, a in ipairs(letters) do
		for _, b in ipairs(letters) do
			out[#out + 1] = a .. b
			if #out == n then
				return out
			end
		end
	end
	return out
end

-- More than any screen holds, but small enough to keep the read cheap.
local tail_bytes = 256 * 1024

-- Returns the end of the terminal's text. format can't return only the screen
-- on this server and fails outright when the scrollback is over 960 KiB, so
-- ask for a capped reply and, when there is more, read just the tail.
function M.read_screen(tail)
	tail = tail or tail_bytes
	local first, err = rex.block.call(terminal, "format", { trim = true, unwrap = true, max_bytes = tail })
	if first == nil then
		return nil, err
	end
	if first.id == nil then
		return first.content
	end

	local parts, offset, cut = {}, #first.content, false
	if first.total and first.total - tail > offset then
		offset = first.total - tail
		cut = true
	else
		parts[1] = first.content
	end
	while true do
		-- Ask for the most the server allows, so the tail normally arrives in one
		-- read. A read that starts mid-character comes back with replacement
		-- characters, so #r.data is only a safe step from the second read on.
		local r, rerr = rex.block.call(terminal, "blob_read", { id = first.id, offset = offset, max_bytes = 983040 })
		if r == nil then
			return nil, rerr
		end
		parts[#parts + 1] = r.data
		offset = offset + #r.data
		if r.eof or #r.data == 0 then
			break
		end
	end

	local text = table.concat(parts)
	if cut then
		-- The offset can land mid-line, or mid-character.
		local nl = text:find("\n", 1, true)
		text = nl and text:sub(nl + 1) or ""
	end
	return text
end

if rex then
	rex.action({
		name = "quick_select",
		title = "Quick Select",
		category = "Terminal",
		keywords = "copy url path hash hint label wezterm",
		run = function(ctx, args)
			local screen, err = M.read_screen()
			if screen == nil then
				error(err, 0)
			end
			local size = rex.block.call(terminal, "size", {})
			local rows = size and size.rows or nil

			local matches = M.find_matches(screen, rows)
			if #matches == 0 then
				return { matches = 0 }
			end
			local labels = M.labels(#matches)

			local file = string.format("/tmp/rex-quick-select-%d-%d.tsv", os.time(), math.random(1, 1000000))
			local f = assert(io.open(file, "w"))
			for i, m in ipairs(matches) do
				f:write(labels[i], "\t", m.kind, "\t", m.value, "\n")
			end
			f:close()

			local _, lerr = rex.session.new_layer({
				bounds = { 0.15, 0.15, 0.7, 0.6 },
				focus = true,
				layout = rex.layout.block({
					flavor = "com.superlogical.terminal.shell",
					options = {
						command = { helper, file, ctx.session_id or "", ctx.block_id or "" },
						shell = "none",
					},
				}),
			})
			if lerr ~= nil then
				os.remove(file)
				error(lerr, 0)
			end
		end,
	})

	rex.bind("ctrl+shift+space", "quick_select")
end

return M
