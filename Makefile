.PHONY: help init update-deps update test pytest ldm151 dmtn070

help:
	@echo "Make command reference"
	@echo "  make init ........ (initialize for development)"
	@echo "  make update-deps . (update uv.lock and the pre-commit hooks)"
	@echo "  make update ...... (update dependencies and reinstall)"
	@echo "  make test ........ (run all unit and integration tests)"
	@echo "  make pytest ...... (run pytest unit tests)"
	@echo "  make ldm151 ...... (run LDM-151 integration test)"
	@echo "  make ldm070 ...... (run DMTN-070 integration test)"

init:
	uv sync --extra dev --group tox --group lint --group typing

update-deps:
	uv lock --upgrade
	uv run --only-group=lint pre-commit autoupdate

update: update-deps init

test: pytest ldm151 dmtn070

pytest:
	uv run --only-group=tox tox run

ldm151:
	# End-to-end smoke integration test with LDM-151
	bash integration-tests/test_ldm151.bash

dmtn070:
	# End-to-end smoke integration test with DMTN-070
	bash integration-tests/test_dmtn070.bash
