# Shortcuts for ESPHome in Docker. Run `make help` for the list.
# Put the node address in local.mk (ignored by git): DEVICE = <node-ip>
# Or override per call, e.g. make upload DEVICE=d1mini-ina219.local
-include local.mk
ESPHOME ?= docker compose run --rm esphome
CONFIG  ?= d1mini-ina219.yaml
DEVICE  ?=
# Short commit hash, with -dirty if config/ has uncommitted changes
GIT_REV ?= $(shell r=$$(git rev-parse --short HEAD 2>/dev/null) || r=unknown; [ -z "$$(git status --porcelain -- config 2>/dev/null)" ] || r=$$r-dirty; echo $$r)
FIRMWARE = $(ESPHOME) -s git_rev $(GIT_REV)

.DEFAULT_GOAL := help
.PHONY: help device config compile upload run logs clean version dashboard down

help: ## Show this help
	@awk -F':.*## ' '/^[a-z]+:.*## / {printf "  make %-10s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

device:
	@test -n "$(DEVICE)" || { echo "Set DEVICE in local.mk or pass DEVICE=<node-ip>"; exit 1; }

config: ## Validate the config (hides the output, which holds secrets)
	$(FIRMWARE) config $(CONFIG) > /dev/null

compile: ## Build the firmware
	$(FIRMWARE) compile $(CONFIG)

upload: device ## Upload the last build over the network
	$(FIRMWARE) upload $(CONFIG) --device $(DEVICE)

run: device ## Build, upload and follow logs
	$(FIRMWARE) run $(CONFIG) --device $(DEVICE)

logs: device ## Follow device logs
	$(FIRMWARE) logs $(CONFIG) --device $(DEVICE)

clean: ## Delete build files
	$(ESPHOME) clean $(CONFIG)

version: ## Show the ESPHome version in the image
	$(ESPHOME) version

dashboard: ## Start the dashboard on http://localhost:6052
	docker compose up -d

down: ## Stop the dashboard
	docker compose down
