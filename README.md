# SCSS and CSS vars sources for [blink.cmp](https://github.com/saghen/blink.cmp)

The plugin provides two completion sources:

- `scss-vars` searches for SCSS variables and triggers on `$`.
- `css-vars` searches for CSS custom properties and triggers after `--`.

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
            default = {
                'scss-vars',
                'css-vars',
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
                ['css-vars'] = {
                    name = 'css-vars',
                    module = 'css-vars',
                    opts = {
                        include = {
                            'path/to/local/file.css',
                            'node_modules/@your-company/ui/custom-properties.css',
                        },
                    },
                },
            },
        },
    },
}

```
