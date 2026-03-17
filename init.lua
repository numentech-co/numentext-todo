-- numentext-todo: TODO/FIXME/BUG annotation scanner for NumenText
local scanner = require("scanner")

local function scan_and_display()
  local content = numen.active_content()
  local filepath = numen.active_file()
  if content == "" and filepath == "" then
    numen.status_message("No file open")
    return
  end

  local annotations = scanner.scan(content, filepath)
  if #annotations == 0 then
    numen.panel_set_content("annotations", "No annotations found.")
    numen.status_message("No annotations found")
    return
  end

  local lines = "File:Line       Tag       Description\n"
  lines = lines .. string.rep("-", 60) .. "\n"
  for _, ann in ipairs(annotations) do
    local location = ann.file .. ":" .. tostring(ann.line)
    -- Pad location to 16 chars
    location = location .. string.rep(" ", math.max(1, 16 - #location))
    -- Pad tag to 10 chars
    local tag = ann.tag .. string.rep(" ", math.max(1, 10 - #ann.tag))
    lines = lines .. location .. tag .. ann.text .. "\n"
  end

  numen.panel_set_content("annotations", lines)
  numen.panel_show("annotations")
  numen.status_message(tostring(#annotations) .. " annotation(s) found")
end

local function setup()
  -- Register the annotations panel
  numen.register_panel("annotations", "bottom")

  -- Register scan command
  numen.register_command("todo.scan", "Scan Annotations", scan_and_display)

  -- Register Tools menu item
  numen.register_menu_item("Tools", "Annotations", scan_and_display)

  -- Register keyboard shortcut Ctrl+Shift+A
  numen.register_shortcut("Ctrl+Shift+A", scan_and_display)

  -- Auto-scan on file save
  numen.on("file_save", function(path)
    -- Re-scan when a file is saved
    scan_and_display()
  end)
end

setup()
