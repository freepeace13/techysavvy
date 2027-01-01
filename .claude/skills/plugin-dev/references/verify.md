# Verify

Run these and read the output before claiming any task, plan, or plugin is done. "Should pass" is not evidence.

Fresh checkout/worktree first (otherwise tests fail on `APP_KEY` / `ViteManifestNotFoundException` for reasons unrelated to the plugin):
```
make setup                                                   # installs, builds, creates .env/key/database; keeps an existing .env
```

Per plugin, from repo root:
```
composer update techysavvy/<kebab> --working-dir=host        # symlink + package:discover
cd host && php artisan route:list --name=<kebab>             # routes registered
cd host && php artisan test                                  # host suite incl. ToolListingTest
make test-plugin P=<kebab>                                   # the plugin's PHP and JS tests, as CI runs them
make lint                                                    # CI lint gate, covers plugins/ too
```
If the plugin owns assets:
```
npm install --prefix plugins/<kebab> && npm run build --prefix plugins/<kebab>
make test-plugin P=<kebab>                                   # again: bundle tests need the build output
```
If a dev server is running (`make serve`), load `/`: the card shows the right icon/name/description and clicking it lands on the tool's page.
