local generation = 0
local commands = {}

local function showError(query, title)
  launcher.setResults(query, { { id = "error", title = title } })
end

function onQuery(query)
  generation += 1
  local request = generation
  commands = {}

  local executable = noctalia.getConfig("search_command")
  if not executable or executable == "" then
    showError(query, "Snippet search is not configured")
    return
  end

  local launched = noctalia.runAsync({ executable, query }, function(response)
    if request ~= generation then return end
    if response.exitCode ~= 0 or response.timedOut or response.stdoutTruncated then
      showError(query, "Could not read snippets")
      return
    end

    local entries = noctalia.json.decode(response.stdout)
    if not entries then
      showError(query, "Could not read snippet results")
      return
    end

    local results = {}
    for index, entry in ipairs(entries) do
      local id = request .. ":" .. index
      commands[id] = entry.command
      local tags = table.concat(entry.tags, " ")
      local commandLine = entry.command:gsub("[\r\n\t]", " ")
      if tags ~= "" then
        commandLine ..= "   " .. tags
      end
      results[index] = {
        id = id,
        title = entry.description ~= "" and entry.description or commandLine,
        subtitle = entry.description ~= "" and commandLine or nil,
      }
    end
    launcher.setResults(query, results)
  end)

  if not launched then
    showError(query, "Could not start snippet search")
  end
end

function onActivate(id)
  local command = commands[id]
  if command and not noctalia.copyToClipboard(command, "text/plain") then
    noctalia.notifyError("Snippets", "Could not copy the snippet to the clipboard")
  end
end
