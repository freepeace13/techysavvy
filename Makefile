# Plugins are discovered from the files they ship, so adding one needs no edit here:
#   package.json   -> npm ci during install, and JS tests if it has a test script
#   vite.config.js -> asset build during install
#   phpunit.xml    -> PHP tests, run from the plugin's own vendor/
JS_PLUGINS    := $(patsubst plugins/%/package.json,%,$(wildcard plugins/*/package.json))
BUILD_PLUGINS := $(patsubst plugins/%/vite.config.js,%,$(wildcard plugins/*/vite.config.js))
PHP_PLUGINS   := $(patsubst plugins/%/phpunit.xml,%,$(wildcard plugins/*/phpunit.xml))

.DEFAULT_GOAL := help
.PHONY: help setup install serve test test-host test-plugin lint format artisan

help: ## List the available commands
	@grep -hE '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F ':.*## ' '{printf "  make %-12s %s\n", $$1, $$2}'

setup: install ## First run: install, then create .env, the app key and the SQLite database
	@test -f host/.env || cp host/.env.example host/.env
	@grep -q '^APP_KEY=.' host/.env || (cd host && php artisan key:generate)
	@test -f host/database/database.sqlite || touch host/database/database.sqlite
	cd host && php artisan migrate --force

install: ## Install dependencies and build the assets of host/ and every plugin
	composer install --working-dir=host
	@set -e; for p in $(JS_PLUGINS); do echo "> npm ci: $$p"; npm ci --prefix plugins/$$p; done
	@set -e; for p in $(BUILD_PLUGINS); do echo "> build: $$p"; npm run build --prefix plugins/$$p; done
	npm ci --prefix host
	npm run build --prefix host

serve: ## Serve the app at http://localhost:8000
	cd host && php artisan serve

test: test-host ## Run the host tests and every plugin's PHP and JS tests
	@set -e; for p in $(sort $(PHP_PLUGINS) $(BUILD_PLUGINS)); do $(MAKE) --no-print-directory test-plugin P=$$p; done

test-host: ## Run only the host tests
	cd host && php artisan test

test-plugin: ## Run one plugin's tests, e.g. make test-plugin P=qr-forge
	@test -n "$(P)" && test -d "plugins/$(P)" || { echo "Usage: make test-plugin P=<plugin folder>"; exit 1; }
	@echo "> test: $(P)"
	@if [ -f plugins/$(P)/phpunit.xml ]; then \
		composer install --working-dir=plugins/$(P) --no-interaction --no-progress --quiet && \
		(cd plugins/$(P) && vendor/bin/phpunit); \
	fi
	@if [ -f plugins/$(P)/package.json ]; then npm test --prefix plugins/$(P) --if-present; fi

lint: ## Check PHP code style in host/ and plugins/
	cd host && ./vendor/bin/pint --test . ../plugins

format: ## Fix PHP code style in host/ and plugins/
	cd host && ./vendor/bin/pint . ../plugins

artisan: ## Run an artisan command, e.g. make artisan route:list
	cd host && php artisan $(filter-out $@,$(MAKECMDGOALS))

# Swallow artisan's arguments, and only those, so a mistyped target still fails.
ifeq ($(firstword $(MAKECMDGOALS)),artisan)
%:
	@:
endif
