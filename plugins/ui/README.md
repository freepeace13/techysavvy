# techysavvy/ui

The shared look of techysavvy: the page layout, generic Blade components and
design tokens used by the host and every tool plugin. Contains no tool-specific
markup.

## Components

Used as `<x-ui::name>`. Each file in `resources/views/components/` declares its
props at the top.

| Component | Use |
|---|---|
| `layout` | Page shell; also emits the plugin assets a page requested |
| `page-header` | Page title with an optional eyebrow |
| `panel` | Bordered content section |
| `button` | `primary`, `secondary` or `ghost` |
| `input` | Labelled text input with an error message |
| `alert` | `notice` or `error` message |
| `dropzone` | File picker with drag and drop |
| `tabs` | Segmented switch bound to an Alpine value |
| `logo` | Brand mark |
| `tool-grid`, `tool-card` | The tool listing on the home page |

## Styles and scripts

`resources/css/theme.css` holds the Tailwind tokens (`text-ink`, `bg-surface`,
`rounded-brand`, ...) and `resources/js/index.js` holds the shared JavaScript.
This package has no build of its own: `host/`'s Vite build compiles both, and
scans every plugin's Blade views for Tailwind classes.

The layout loads the Vite entries listed in `config/ui.php`. To override them,
publish the config with `php artisan vendor:publish --tag=ui-config`.
