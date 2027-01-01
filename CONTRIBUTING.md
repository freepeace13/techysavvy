# Contributing to techysavvy

Thanks for considering a contribution! techysavvy is a Laravel monorepo made
of small, independent tool plugins hosted by a thin bootstrapper app
(`host/`). Most contributions fall into one of three shapes:

- **A new tool** — a new folder under `plugins/`.
- **A fix or enhancement to an existing tool** — changes scoped to that
  tool's `plugins/<name>/` folder.
- **A fix to the host bootstrapper** — changes to `host/` itself (routing,
  the tool registry mechanism, shared layout wiring). These should be rare;
  see the rules below for what does *not* belong here.

Before opening a PR, please read [`CLAUDE.md`](CLAUDE.md) — it documents the
architectural rules this repo enforces (plugin boundaries, where UI
components belong, where tests belong). Those rules apply to human and AI
contributors alike, and reviewers will ask for changes that violate them.

## Ground rules

- **Tool-specific logic never goes in `host/`.** If a change is about one
  tool's behavior, it belongs in that tool's `plugins/<name>/` folder.
- **A plugin's only public surface is its `ServiceProvider`** (routes,
  views, config, migrations it registers) and, if it's a tool, its
  `ToolContract` implementation. Don't reach into another plugin's `src/`
  directly, and don't let `host/` do so either.
- **New tools register themselves.** Implement
  `Techysavvy\Core\ToolContract` and call `ToolRegistry::register()` from
  your plugin's own `ServiceProvider::boot()` — never add a tool to a list
  inside `host/`.
- **Use `plugins/ui`'s Blade components** (`<x-ui::...>`) for
  branding/UI instead of duplicating markup or styles.
- **Tests live with what they test.** A plugin's own behavior is tested in
  `plugins/<name>/tests`; host-level seam tests (e.g. "the home page
  renders installed tools") live in `host/tests`.

## Adding a new tool

`plugins/hello-tool` is a working reference implementation — copy its shape
(`composer.json`, `ServiceProvider`, `ToolContract` implementation, routes,
views) when scaffolding a new tool. If you're using Claude Code, the
`plugin-dev` skills take a tool from idea to PR in four phases (spec, plan,
execute, review); start with `.claude/skills/plugin-dev/SKILL.md`.

If you're planning a substantial new tool, please open an issue first using
the "New tool proposal" template so the scope can be discussed before you
invest time in a PR.

## Plugin assets (CSS/JS)

If a tool needs its own CSS or JS, don't hand-write `<script>`/`<link>` tags and
don't `vendor:publish` files. Register them with core instead:

1. Build the assets inside the plugin (its own Vite config; `host/`'s build never
   learns about a tool), e.g. into `resources/dist/`.
2. In the plugin's `ServiceProvider::boot()`, declare them:

   ```php
   $this->app->make(AssetRegistry::class)->register('my-tool', new AssetBundle(
       directory: __DIR__.'/../resources/dist',
       scripts: ['my-tool.js'],                    // ['x.js' => ['module' => true]] for an ES module
       styles: ['my-tool.css'],
   ));
   ```

3. In the tool's view, request the bundle: `@pluginAssets('my-tool')`.

Core serves only declared files at `/_plugin-assets/{bundle}/{file}` with a
content fingerprint and long-lived caching, so a rebuild is picked up with no
publish step. Scripts are plain classic tags (not `defer`) so they run before the
layout starts Alpine. Details: the "Plugin assets" entry in
[`ARCHITECTURE.md`](ARCHITECTURE.md) and [`plugins/core/README.md`](plugins/core/README.md).

## Development setup

```sh
make setup     # first run: install everything, build assets, create .env, key and database
make serve     # http://localhost:8000
make test      # host tests, then every plugin's PHP and JS tests
make lint      # check code style; `make format` fixes it
```

You need PHP 8.4+ with the SQLite extension, Composer 2 and Node 24. After
pulling changes, `make install` refreshes dependencies and rebuilds assets. To
work on one plugin, `make test-plugin P=<name>` runs just its tests. `make`
alone lists every command.

Composer commands run with `host/` as the working directory
(`composer install --working-dir=host`, or `cd host && composer ...`).

## Submitting a change

1. Fork the repo and create a branch off `main`.
2. Make your change, following the ground rules above.
3. Add or update tests in the correct location (see "Ground rules").
4. Run `make test` and `make lint` locally — both must pass before you open a
   PR; CI runs the same checks. It finds plugins by their `phpunit.xml` and
   `vite.config.js`, so a new plugin needs no workflow or Makefile edit.
5. Open a PR against `main` and fill in the PR template. Keep PRs focused:
   one tool or one fix per PR is easier to review than a bundle of
   unrelated changes.

## Questions and bugs

Open an issue using the appropriate template (bug report or new tool
proposal). For anything that doesn't fit those, open a blank issue and
describe what you're trying to do.
