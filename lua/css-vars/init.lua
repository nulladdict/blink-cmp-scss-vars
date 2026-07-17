--- @class CssVarsOptions
--- @field include string[] List of file paths to scan for CSS custom properties
---
--- @class CssVariable
--- @field name string Variable name without the '--'
--- @field value string Variable value as a string
---
--- @module 'blink.cmp'
--- @class blink.cmp.Source
--- @field variables CssVariable[] List of CSS custom properties extracted from files
local source = {}

--- Resolve an include path relative to Vim's cwd
--- @param file_path string
--- @return string
local function resolve_file_path(file_path)
    return vim.fn.getcwd() .. '/' .. file_path
end

--- Extract CSS custom property names and values from file content
--- @param content string
--- @return CssVariable[]
local function extract_css_variables(content)
    --- @type CssVariable[]
    local variables = {}
    -- Match CSS custom properties: --variable-name: value;
    for var_name, var_value in content:gmatch('%-%-([%w_-]+)%s*:%s*([^;]+);') do
        local trimmed_value = var_value:match('^%s*(.-)%s*$')
        table.insert(variables, { name = var_name, value = trimmed_value })
    end
    return variables
end

--- Scan files and extract CSS custom properties
--- @param include string[]
--- @return CssVariable[]
local function scan_files(include)
    --- @type CssVariable[]
    local all_variables = {}
    local seen = {}

    for _, file_path in ipairs(include or {}) do
        local resolved_path = resolve_file_path(file_path)
        if vim.fn.filereadable(resolved_path) == 1 then
            local content = vim.fn.readfile(resolved_path)
            if content then
                local file_content = table.concat(content, '\n')
                local variables = extract_css_variables(file_content)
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
    --- @type CssVarsOptions
    local resolved = opts or { include = {} }

    self.variables = scan_files(resolved.include)

    return self
end

function source:enabled()
    return vim.bo.filetype == 'css' or vim.bo.filetype == 'scss'
end

-- blink.cmp trigger characters are one character long. Completions are
-- filtered in get_completions so that a single '-' does not return items.
function source:get_trigger_characters()
    return { '-' }
end

function source:get_completions(ctx, callback)
    --- @type lsp.CompletionItem[]
    local items = {}
    local line_to_cursor = ctx.line:sub(1, ctx.cursor[2])

    -- Match both the initial `--` and requests made while typing its name.
    local prefix_start = line_to_cursor:find('%-%-[%w_-]*$')
    if prefix_start then
        local line = ctx.cursor[1] - 1
        -- Preserve the `--` and replace any name already typed. An explicit edit
        -- also handles additional hyphens, which blink.cmp treats as triggers.
        local name_start = prefix_start + 1

        for _, var in ipairs(self.variables) do
            --- @type lsp.CompletionItem
            local item = {
                label = '--' .. var.name,
                kind = require('blink.cmp.types').CompletionItemKind.Variable,
                textEdit = {
                    newText = var.name,
                    range = {
                        start = { line = line, character = name_start },
                        ['end'] = { line = line, character = ctx.cursor[2] },
                    },
                },
                insertTextFormat = vim.lsp.protocol.InsertTextFormat.PlainText,
                labelDetails = {
                    description = var.value,
                },
                detail = var.value,
            }
            table.insert(items, item)
        end
    end

    callback({
        items = items,
        is_incomplete_backward = false,
        is_incomplete_forward = false,
    })

    return function() end
end

return source
