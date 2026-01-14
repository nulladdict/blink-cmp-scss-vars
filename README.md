# Scss vars source for [blink.cmp](https://github.com/saghen/blink.cmp)

Plugin will try to search for SCSS variable definitions in the specified files and provide them as completion items.

Supports both local and files inside node_modules but path resolution is very basic at the moment.
Nested node_modules are not supported.

Scans on setup so restart is required to pick up changes.

## Usage

```lua
{
    'Saghen/blink.cmp',
    dependencies = {
        'nulladdict/blink-cmp-scss-vars',
    },
    opts = {
        sources = {
            defualt = {
                'scss-vars',
            },
        },
        providers = {
            ['scss-vars'] = {
                name = 'scss-vars',
                module = 'scss-vars',
                opts = {
                    include = {
                        -- Local file from vim's current working directory
                        'path/to/local/file.scss',
                        -- File inside node_modules, relative to git root or cwd
                        '@your-company/ui/colors.scss',
                    },
                },
            },
        },
    },
}

```
