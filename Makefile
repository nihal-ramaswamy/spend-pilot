# Everything runs in Docker, so the only thing you need installed is Docker.
# Run `make` to list the commands.

.DEFAULT_GOAL := help

URL     := http://localhost:3000
COMPOSE := docker compose
RUN     := $(COMPOSE) run --rm web

.PHONY: help docker up down restart build bundle logs ps shell console db-prepare db-migrate db-console test lint ci

help: ## List the available commands
	@awk -F ':.*## ' '/^[a-z-]+:.*## / { printf "  %-12s %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

docker: ## Start Docker Desktop if it is not running (macOS)
	@docker info >/dev/null 2>&1 && exit 0; \
	if [ "$$(uname)" != "Darwin" ]; then echo "Docker is not running. Start it and try again."; exit 1; fi; \
	echo "Starting Docker Desktop..."; open -a Docker || exit 1; \
	for i in $$(seq 60); do docker info >/dev/null 2>&1 && exit 0; sleep 2; done; \
	echo "Docker did not start within 2 minutes."; exit 1

up: docker ## Build and start the app and database, then wait until ready
	$(COMPOSE) up -d --build
	@echo "Waiting for $(URL)/up ..."
	@for i in $$(seq 60); do \
		curl -fsS -o /dev/null $(URL)/up 2>/dev/null && { echo "Spend Pilot is running at $(URL)"; exit 0; }; \
		sleep 2; \
	done; \
	echo "The app did not become ready. Recent logs:"; $(COMPOSE) logs --tail 40 web; exit 1

down: ## Stop the app and database (keeps the data)
	$(COMPOSE) down

restart: ## Restart the app
	$(COMPOSE) restart web

build: docker ## Rebuild the development image
	$(COMPOSE) build

bundle: docker ## Install gems after changing the Gemfile
	$(RUN) bundle install

logs: ## Follow the app logs
	$(COMPOSE) logs -f web

ps: ## Show container status
	$(COMPOSE) ps

shell: docker ## Open a shell in the app container
	$(RUN) bash

console: docker ## Open a Rails console
	$(RUN) bin/rails console

db-prepare: docker ## Create the databases and run pending migrations
	$(RUN) bin/rails db:prepare

db-migrate: docker ## Run migrations
	$(RUN) bin/rails db:migrate

db-console: docker ## Open psql on the development database
	$(COMPOSE) up -d --wait db
	$(COMPOSE) exec db psql -U postgres spendpilot_development

test: docker ## Run the test suite
	$(RUN) bundle exec rspec

lint: docker ## Check code style
	$(RUN) bin/rubocop

ci: docker ## Run every CI check: setup, style, security and tests
	$(RUN) bin/ci
