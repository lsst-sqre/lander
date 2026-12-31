.PHONY: help init update-deps update test pytest ldm151 dmtn070

help:
	@echo "Make command reference"
	@echo "  make init ........ (initialize for development)"
	@echo "  make update-deps . (update uv.lock and the hooks that prek runs)"
	@echo "  make update ...... (update dependencies and reinstall)"
	@echo "  make test ........ (run all unit and integration tests)"
	@echo "  make pytest ...... (run pytest unit tests)"
	@echo "  make ldm151 ...... (run LDM-151 integration test)"
	@echo "  make ldm070 ...... (run DMTN-070 integration test)"

init:
	uv sync --extra dev --group tox --group lint --group typing

# Packages that we publish ourselves. "make update-deps" takes a new release
# of these right away, without the seven-day wait.
#
# Another package can be exempted for a short time with a
# "UV_COOLDOWN_EXEMPT += <name>" line below this list, together with a pin in
# pyproject.toml. README.rst has the steps, under "When the wait blocks a
# release you need".
UV_COOLDOWN_EXEMPT = ltd-conveyor

# Tag patterns for pre-releases, such as v4.0.0-alpha.8, 10.0.0b4, 1.0rc1 and
# 1.0.dev1. "make update-deps" does not move a prek hook to a tag that
# matches one of these patterns.
PREK_EXCLUDE_TAGS = '*-{alpha,beta,rc}*' '*[0-9]{a,b,rc}[0-9]*' '*.dev[0-9]*'

# Updates every package in uv.lock and every prek hook to the newest release
# that is at least seven days old. This is the same wait as the Dependabot
# cooldown for this branch, in .github/dependabot.yml on the main branch.
#
# The first "uv lock" records the seven-day cutoff in uv.lock. With that
# record, "uv lock --check", "uv sync --locked" and "uv export --locked" fail
# unless they get the same cutoff. The second "uv lock" removes the record
# and keeps the versions.
#
# A package in uv.lock that is not in UV_COOLDOWN_EXEMPT, and whose locked
# release is less than seven days old, moves back to an older release. To
# take a newer release of one package, run "uv lock --upgrade-package <name>"
# after this target.
#
# "--freeze" keeps each prek hook pinned to a commit in
# .pre-commit-config.yaml. Without it, "prek autoupdate" replaces the commits
# with tags.
#
# The "--exclude-tag" options keep the hooks off pre-release tags. Without
# them, "prek autoupdate" takes a pre-release when it is the newest tag.
update-deps:
	uv lock --upgrade --exclude-newer "7 days" \
	    $(foreach pkg,$(UV_COOLDOWN_EXEMPT),--exclude-newer-package $(pkg)=false)
	uv lock
	uv run --only-group=lint prek autoupdate --freeze --cooldown-days 7 \
	    $(foreach tag,$(PREK_EXCLUDE_TAGS),--exclude-tag $(tag))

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
