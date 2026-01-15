# Scss vars source for [blink.cmp](https://github.com/saghen/blink.cmp)

Plugin will try to search for SCSS variable definitions in the specified files and provide them as completion items.

All paths are resolved relative to Vim's current working directory.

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
                        -- Resolved from Vim's current working directory
                        'path/to/local/file.scss',
                        -- Can point to node_modules as well
                        'node_modules/@your-company/ui/colors.scss',
                    },
                },
            },
        },
    },
}

```
