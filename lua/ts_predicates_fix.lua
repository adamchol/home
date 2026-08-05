local query = vim.treesitter.query

local function first_node(match, id)
	local nodes = match[id]
	if type(nodes) == "table" then
		return nodes[#nodes]
	end
	return nodes
end

local html_script_type_languages = {
	["importmap"] = "json",
	["module"] = "javascript",
	["application/ecmascript"] = "javascript",
	["text/ecmascript"] = "javascript",
}

local non_filetype_match_injection_language_aliases = {
	ex = "elixir",
	pl = "perl",
	sh = "bash",
	uxn = "uxntal",
	ts = "typescript",
}

local function lang_from_info_string(alias)
	local match = vim.filetype.match({ filename = "a." .. alias })
	return match or non_filetype_match_injection_language_aliases[alias] or alias
end

query.add_predicate("nth?", function(match, _, _, pred)
	local node = first_node(match, pred[2])
	local n = tonumber(pred[3])
	if node and node:parent() and node:parent():named_child_count() > n then
		return node:parent():named_child(n) == node
	end
	return false
end, { force = true })

query.add_predicate("is?", function(match, _, bufnr, pred)
	local locals = require("nvim-treesitter.locals")
	local node = first_node(match, pred[2])
	if not node then
		return true
	end
	local _, _, kind = locals.find_definition(node, bufnr)
	return vim.tbl_contains({ unpack(pred, 3) }, kind)
end, { force = true })

query.add_predicate("kind-eq?", function(match, _, _, pred)
	local node = first_node(match, pred[2])
	if not node then
		return true
	end
	return vim.tbl_contains({ unpack(pred, 3) }, node:type())
end, { force = true })

query.add_directive("set-lang-from-mimetype!", function(match, _, bufnr, pred, metadata)
	local node = first_node(match, pred[2])
	if not node then
		return
	end
	local type_attr_value = vim.treesitter.get_node_text(node, bufnr)
	local configured = html_script_type_languages[type_attr_value]
	if configured then
		metadata["injection.language"] = configured
	else
		local parts = vim.split(type_attr_value, "/", {})
		metadata["injection.language"] = parts[#parts]
	end
end, { force = true })

query.add_directive("set-lang-from-info-string!", function(match, _, bufnr, pred, metadata)
	local node = first_node(match, pred[2])
	if not node then
		return
	end
	local injection_alias = vim.treesitter.get_node_text(node, bufnr):lower()
	metadata["injection.language"] = lang_from_info_string(injection_alias)
end, { force = true })

query.add_directive("downcase!", function(match, _, bufnr, pred, metadata)
	local id = pred[2]
	local node = first_node(match, id)
	if not node then
		return
	end
	local text = vim.treesitter.get_node_text(node, bufnr, { metadata = metadata[id] }) or ""
	if not metadata[id] then
		metadata[id] = {}
	end
	metadata[id].text = string.lower(text)
end, { force = true })
