-- scanner.lua: Comment scanning logic for TODO/FIXME/BUG/HACK/WONTFIX/XXX/NOTE

local M = {}

-- Annotation tags to search for (case-insensitive)
local tags = {"TODO", "FIXME", "BUG", "HACK", "WONTFIX", "XXX", "NOTE"}

-- Single-line comment prefixes for various languages
local comment_prefixes = {"//", "#", "%-%-", ";"}

-- Build a pattern that matches any tag
-- Pattern: (TAG)[:%s]*(.*)
local function build_tag_pattern()
  local parts = {}
  for _, tag in ipairs(tags) do
    -- Build case-insensitive pattern for each character
    local pat = ""
    for i = 1, #tag do
      local c = tag:sub(i, i)
      pat = pat .. "[" .. c:lower() .. c:upper() .. "]"
    end
    parts[#parts + 1] = pat
  end
  return "(" .. table.concat(parts, "|") .. ")[:%s]*(.*)"
end

-- Check if text contains an annotation tag, return tag and description or nil
local function match_tag(text)
  local text_upper = text:upper()
  for _, tag in ipairs(tags) do
    -- Find the tag with simple find (plain text search)
    local pos = text_upper:find(tag, 1, true)
    if pos then
      -- Check it's at a word boundary (not preceded by a letter)
      local before = pos > 1 and text_upper:sub(pos - 1, pos - 1) or " "
      if not before:match("[A-Z]") then
        -- Extract the description after the tag
        local after = text:sub(pos + #tag)
        -- Strip leading colons and whitespace
        local desc = after:match("^[:%s]*(.*)")
        if desc then
          desc = desc:match("^%s*(.-)%s*$") -- trim
        end
        return tag, desc or ""
      end
    end
  end
  return nil, nil
end

-- Scan content string for annotation tags in comments.
-- Returns a list of {file=, line=, tag=, text=} tables.
function M.scan(content, filepath)
  local results = {}
  local line_num = 0
  local in_block_comment = false

  -- Use a simple basename for display
  local basename = filepath:match("[^/\\]+$") or filepath

  for line in (content .. "\n"):gmatch("([^\n]*)\n") do
    line_num = line_num + 1
    local trimmed = line:match("^%s*(.-)%s*$")

    if in_block_comment then
      -- Check for end of block comment
      local end_pos = trimmed:find("%*/")
      if end_pos then
        local inside = trimmed:sub(1, end_pos - 1)
        local tag, desc = match_tag(inside)
        if tag then
          results[#results + 1] = {file = basename, line = line_num, tag = tag, text = desc}
        end
        in_block_comment = false
        -- Check remainder after */
        local remainder = trimmed:sub(end_pos + 2)
        tag, desc = match_tag(remainder)
        if tag then
          -- Only if remainder starts with a comment prefix
          for _, prefix in ipairs({"//", "#", "%-%-", ";"}) do
            if remainder:match("^%s*" .. prefix) then
              results[#results + 1] = {file = basename, line = line_num, tag = tag, text = desc}
              break
            end
          end
        end
      else
        -- Entire line is inside block comment
        local tag, desc = match_tag(trimmed)
        if tag then
          results[#results + 1] = {file = basename, line = line_num, tag = tag, text = desc}
        end
      end
    else
      -- Check for block comment start
      local block_start = trimmed:find("/%*")
      if block_start then
        local after = trimmed:sub(block_start + 2)
        local block_end = after:find("%*/")
        if block_end then
          -- Single-line block comment
          local inside = after:sub(1, block_end - 1)
          local tag, desc = match_tag(inside)
          if tag then
            results[#results + 1] = {file = basename, line = line_num, tag = tag, text = desc}
          end
        else
          -- Multi-line block comment starts
          in_block_comment = true
          local tag, desc = match_tag(after)
          if tag then
            results[#results + 1] = {file = basename, line = line_num, tag = tag, text = desc}
          end
        end
      else
        -- Check single-line comments
        local found = false
        for _, prefix in ipairs(comment_prefixes) do
          -- Check if line starts with a comment prefix
          local comment_start = trimmed:find("^" .. prefix)
          if comment_start then
            local comment_text = trimmed:sub(#prefix + 1)
            -- Handle Lua -- prefix (stored as %-%-): actual prefix length is 2
            if prefix == "%-%-" then
              comment_text = trimmed:sub(3)
            end
            local tag, desc = match_tag(comment_text)
            if tag then
              results[#results + 1] = {file = basename, line = line_num, tag = tag, text = desc}
              found = true
              break
            end
          end
        end
        -- Check for inline comments (comment prefix after code)
        if not found then
          for _, prefix in ipairs(comment_prefixes) do
            local raw_prefix = prefix
            if prefix == "%-%-" then raw_prefix = "--" end
            local idx = line:find(raw_prefix, 1, true)
            if idx and idx > 1 then
              local comment_text = line:sub(idx + #raw_prefix)
              local tag, desc = match_tag(comment_text)
              if tag then
                results[#results + 1] = {file = basename, line = line_num, tag = tag, text = desc}
                break
              end
            end
          end
        end
      end
    end
  end

  return results
end

return M
