# techysavvy

[![CI](https://github.com/freepeace13/techysavvy/actions/workflows/ci.yml/badge.svg)](https://github.com/freepeace13/techysavvy/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![PHP 8.4+](https://img.shields.io/badge/PHP-8.4%2B-777BB4?logo=php&logoColor=white)
![Laravel 13](https://img.shields.io/badge/Laravel-13-FF2D20?logo=laravel&logoColor=white)

Small, self-hosted web tools in one Laravel app. Each tool is its own plugin, so you can add, change or remove one without touching the rest.

![The techysavvy home page, listing the installed tools as cards](.github/assets/home.png)

## Tools

| Tool | What it does | Where your data goes |
|---|---|---|
| 📝 [Doc to Markdown](plugins/doc-to-markdown/README.md) | Converts a Word document or PDF to Markdown, with a live preview | Converted on the server, never stored |
| 📦 [Drop Share](plugins/drop-share/README.md) | Shares a file through a four-word phrase | Stored encrypted, expires after 24 hours by default |
| 🖼️ [Photo Tweaker](plugins/photo-tweaker/README.md) | Crops, rotates, flips and resizes an image, then exports PNG, JPEG or WebP | Stays in your browser |
| 🔳 [QR Forge](plugins/qr-forge/README.md) | Turns text or a URL into a QR code, as PNG or SVG | Stays in your browser |
| 🔍 [EnvDiff](plugins/env-diff/README.md) | Compares two `.env` files, flags likely secrets and generates a clean `.env.example` | Stays in your browser |
| 🪝 [Webhook Inspector](plugins/webhook-inspector/README.md) | Gives you a throwaway URL and shows each request sent to it, live | Stored on the server, expires after 24 hours by default |

[Hello Tool](plugins/hello-tool/README.md) is also installed. It does nothing useful: it's the smallest working plugin, there to copy from.

## Quick start

You need PHP 8.4+ with the SQLite extension, Composer 2, Node 24 and `make`.

```sh
git clone https://github.com/freepeace13/techysavvy.git
cd techysavvy
make setup     # installs everything, builds assets, creates .env, the app key and a SQLite database
make serve     # http://localhost:8000
```

Drop Share deletes expired files on a schedule, so keep `php artisan schedule:work` running in `host/` if you use it. Expired files can't be downloaded either way.

## Commands

| Command | What it does |
|---|---|
| `make setup` | First run: `install`, plus `.env`, app key and database |
| `make install` | Install dependencies and rebuild assets, for example after a pull |
| `make serve` | Serve the app locally |
| `make test` | Run the host tests, then every plugin's PHP and JS tests |
| `make test-plugin P=qr-forge` | Run one plugin's tests |
| `make lint` / `make format` | Check or fix PHP code style |

## How it works

```
techysavvy/
├── host/             # the only runnable Laravel app; knows nothing about individual tools
└── plugins/
    ├── core/         # tool registry and plugin asset registry
    ├── ui/           # shared layout, Blade components and design tokens
    └── <tool>/       # one Composer package per tool
```

- **Each tool is a Composer package** with its own routes, views, config, migrations and tests. `host/` requires it through a path repository.
- **Tools register themselves.** A tool implements `ToolContract` (icon, name, description, URL) and adds itself to the `ToolRegistry` when it boots. The home page shows a card for whatever is registered.
- **Tools own their front end.** A tool builds its own CSS and JS and declares the result to `core`, which serves it with cache-safe URLs.

[`ARCHITECTURE.md`](ARCHITECTURE.md) explains the reasoning behind these decisions.

## Add a tool

1. Copy the shape of [`plugins/hello-tool`](plugins/hello-tool), or [`plugins/qr-forge`](plugins/qr-forge) if you need JavaScript and tests.
2. Add `"techysavvy/<name>": "*"` to `require` in `host/composer.json`.
3. Run `composer update techysavvy/<name> --working-dir=host`.

The tool now has a card on the home page, and `make` and CI pick up its builds and tests without further edits. If you use Claude Code, the `plugin-dev` skill in this repo takes a tool from spec to review.

## Contributing

New tools, fixes and improvements are welcome. Read [`CONTRIBUTING.md`](CONTRIBUTING.md) first, and for a new tool, open a [proposal](https://github.com/freepeace13/techysavvy/issues/new?template=new_tool_proposal.md) so the scope can be discussed before you build it.

## License

[MIT](LICENSE)
