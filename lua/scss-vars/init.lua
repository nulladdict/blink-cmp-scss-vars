--- @class Options
--- @field include string[] List of file paths to scan for SCSS variables
---
--- @class Variable
--- @field name string Variable name without the '$'
--- @field value string Variable value as a string
---
--- @module 'blink.cmp'
--- @class blink.cmp.Source
--- @field variables Variable[] List of SCSS variables extracted from files
local source = {}

--- Resolve an include path relative to Vim's cwd
--- @param file_path string
--- @return string
local function resolve_file_path(file_path)
    return vim.fn.getcwd() .. '/' .. file_path
end

--- Extract SCSS variable names and values from file content
--- @param content string
--- @return Variable[]
local function extract_scss_variables(content)
    --- @type Variable[]
    local variables = {}
    -- Match SCSS variables: $variable-name: value;
    -- Variable names can contain letters, numbers, hyphens, and underscores
    -- Values can be anything until the semicolon (trimmed)
    for var_name, var_value in content:gmatch('%$([%w_-]+)%s*:%s*([^;]+);') do
        local trimmed_value = var_value:match('^%s*(.-)%s*$')
        table.insert(variables, { name = var_name, value = trimmed_value })
    end
    return variables
end

--- Scan files and extract SCSS variables
--- @param include string[]
--- @return Variable[]
local function scan_files(include)
    --- @type Variable[]
    local all_variables = {}
    local seen = {}

    for _, file_path in ipairs(include or {}) do
        local resolved_path = resolve_file_path(file_path)
        if vim.fn.filereadable(resolved_path) == 1 then
            local content = vim.fn.readfile(resolved_path)
            if content then
                local file_content = table.concat(content, '\n')
                local variables = extract_scss_variables(file_content)
                for _, var in ipairs(variables) do
                    if not seen[var.name] then
                        seen[var.name] = true
                        table.insert(all_variables, var)
                    end
                end
            end
        end
    end

    return all_variables
end

function source.new(opts)
    local self = setmetatable({}, { __index = source })
    --- @type Options
    local resolved = opts or { include = {} }

    -- Scan all files and extract SCSS variables on initialization
    self.variables = scan_files(resolved.include)

    return self
end

-- Enable the source in specific contexts only
function source:enabled()
    return vim.bo.filetype == 'scss'
end

-- Non-alphanumeric characters that trigger the source
function source:get_trigger_characters()
    return { '$' }
end

function source:get_completions(_, callback)
    --- @type lsp.CompletionItem[]
    local items = {}

    for _, var in ipairs(self.variables) do
        --- @type lsp.CompletionItem
        local item = {
            label = '$' .. var.name,
            kind = require('blink.cmp.types').CompletionItemKind.Variable,
            insertText = '$' .. var.name,
            insertTextFormat = vim.lsp.protocol.InsertTextFormat.PlainText,
            labelDetails = {
                description = var.value,
            },
            detail = var.value,
        }
        table.insert(items, item)
    end

    callback({
        items = items,
        is_incomplete_backward = false,
        is_incomplete_forward = false,
    })

    return function() end
end

return source
