.DEFAULT_GOAL := help

.PHONY: help
help:  ## Show this help message
	@echo ""
	@echo "Phoenix Archive (datarod) Project Makefile"
	@echo "Usage: make [target]"
	@echo ""
	@awk 'BEGIN {FS = ":.*##"} \
		/^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5); next } \
		/^[a-zA-Z0-9_-]+:.*?##/ { printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2 }' \
		$(MAKEFILE_LIST)
	@echo ""

##@ Dev

MANAGEPY := docker compose run --rm backend python manage.py
DOCKERRUNBE := docker compose run --rm --no-deps backend
DOCKERRUNFE := docker compose run --rm --no-deps frontend

.PHONY: dev
dev:  ## Bring up the local dev stack
	docker compose up --build --remove-orphans

.PHONY: stop
stop:  ## Stop the local dev stack
	docker compose down

.PHONY: rebuild
rebuild:  ## Rebuild the local dev stack
	docker compose build

.PHONY: makemigrations
makemigrations:  ## Generate django migrations
	$(MANAGEPY) makemigrations

.PHONY: migrate
migrate:  ## Apply django migrations
	$(MANAGEPY) migrate

.PHONY: createsuperuser
createsuperuser:  ## Create a django superuser
	$(MANAGEPY) createsuperuser

.PHONY: manage
manage:  ## Run an arbitrary manage.py command, e.g. make manage ARGS="createsuperuser"
	$(MANAGEPY) $(ARGS)

.PHONY: clean
clean:  ## Remove build artifacts and local cache
	docker compose down --remove-orphans --rmi=local
	find . -type f -name "*.pyc" -delete
	find . -type d \( \
		-name "__pycache__" -o \
		-name ".ruff_cache" -o \
		-name ".ropeproject" \
	\) -exec rm -rf {} +

##@ Lint & Format

.PHONY: lint-be
lint-be:  ## Lint and type-check the backend (ruff + ty)
	$(DOCKERRUNBE) ruff check .
	$(DOCKERRUNBE) ruff format --check .
	$(DOCKERRUNBE) ty check

.PHONY: format-be
format-be:  ## Format the backend (ruff)
	$(DOCKERRUNBE) ruff format .

.PHONY: lint-fe
lint-fe:  ## Lint and type-check the frontend (biome + tsc)
	$(DOCKERRUNFE) npm run lint

.PHONY: format-fe
format-fe:  ## Format and auto-fix the frontend (biome)
	$(DOCKERRUNFE) npm run format

##@ Deployment

PROD_HOST := ares
PROD_DIR  := /opt/phoenixarchive
PROD_COMPOSE := docker compose -f docker-compose.prod.yml --env-file .env.prod

.PHONY: secrets-hide
secrets-hide:  ## Encrypt secret files with git-secret
	git-secret hide -v -m

.PHONY: secrets-reveal
secrets-reveal:  ## Reveal secret files with git-secret
	git-secret reveal -f

.PHONY: check-prod
check-prod:  ## Check that .env.prod has every value production needs
	$(PROD_COMPOSE) config --quiet

.PHONY: deploy-prod
deploy-prod: check-prod  ## Rsync the repo to production, then rebuild and restart the stack
	rsync -avz --delete \
		--exclude .venv \
		--exclude .ropeproject \
		--exclude .ruff_cache \
		--exclude .claude \
		--exclude .readme \
		--exclude node_modules \
		--exclude __pycache__ \
		--exclude .git \
		--exclude .gitsecret \
		--exclude .env \
		--exclude /backend/legacy \
		--exclude /backend/media \
		--exclude /backend/spa \
		--exclude /backend/staticfiles \
		. "$(PROD_HOST):$(PROD_DIR)/"
	ssh $(PROD_HOST) "cd $(PROD_DIR) && \
		$(PROD_COMPOSE) build && \
		$(PROD_COMPOSE) up -d --remove-orphans"
