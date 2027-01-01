# techysavvy host

The Laravel app that runs techysavvy. It discovers the installed tool plugins
and lists them on its home page, and holds no tool-specific code: that lives in
[`../plugins`](../plugins).

Run it from the repo root with `make setup` and `make serve`. See the
[root README](../README.md) for setup and [`ARCHITECTURE.md`](../ARCHITECTURE.md)
for what belongs here.
