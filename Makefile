.PHONY: help
help:
	@echo "Make targets for lander:"
	@echo "make clean - Remove generated files"
	@echo "make init - Set up dev environment (install uv.lock and the prek hooks)"
	@echo "make update - Update dependencies and run make init"
	@echo "make update-deps - Update uv.lock and the prek hooks"

.PHONY: clean
clean:
	rm -rf .tox

# Installs lander and its development dependencies into .venv at the
# versions pinned in uv.lock, with tox and prek. prek runs the hooks in
# .pre-commit-config.yaml.
.PHONY: init
init:
	uv sync --group dev --group lint --group tox
	uv run --group lint prek install
	rm -rf .tox

.PHONY: update
update: update-deps init

# Moves every pin in uv.lock to its newest release and updates the prek
# hooks. Commit the changes to uv.lock and .pre-commit-config.yaml that this
# makes.
.PHONY: update-deps
update-deps:
	uv lock --upgrade
	uv run --only-group=lint prek autoupdate
