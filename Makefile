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

# Packages that we publish ourselves. "make update-deps" takes a new release
# of these right away, without the seven-day wait. Separate the names with
# spaces. uv.lock holds no such package at present, so the list is empty.
#
# Any other package can be exempted for a short time with a
# "UV_COOLDOWN_EXEMPT += <name>" line below the list, together with a pin in
# pyproject.toml. "When the wait blocks a release you need" in README.rst
# describes the steps.
UV_COOLDOWN_EXEMPT =

# Tag patterns for pre-releases, such as v4.0.0-alpha.8, 10.0.0b4, 1.0rc1 and
# 1.0.dev1. "make update-deps" does not move a prek hook to a tag that
# matches one of these patterns.
PREK_EXCLUDE_TAGS = '*-{alpha,beta,rc}*' '*[0-9]{a,b,rc}[0-9]*' '*.dev[0-9]*'

# Updates every package in uv.lock and every prek hook to the newest release
# that is at least seven days old. This is the same wait as the Dependabot
# cooldown in .github/dependabot.yml. Commit the changes to uv.lock and
# .pre-commit-config.yaml that this makes.
#
# The first "uv lock" records the seven-day cutoff in uv.lock. With that
# record, "uv lock --check", "uv sync --locked" and "uv export --locked" fail
# unless they get the same cutoff. The second "uv lock" removes the record
# and keeps the versions.
#
# A package in uv.lock that is not in UV_COOLDOWN_EXEMPT, and whose locked
# release is less than seven days old, moves back to an older release. To
# take a newer release of one package, run "uv lock --upgrade-package <name>"
# after this target. If pyproject.toml requires a release of such a package
# that is less than seven days old, the first "uv lock" stops with "No
# solution found". The comment above UV_COOLDOWN_EXEMPT names the way to keep
# a release in both cases.
#
# "--freeze" keeps each prek hook pinned to a commit in
# .pre-commit-config.yaml. Without it, "prek autoupdate" replaces the commits
# with tags.
#
# The "--exclude-tag" options keep the hooks off pre-release tags. Without
# them, "prek autoupdate" takes a pre-release when it is the newest tag.
.PHONY: update-deps
update-deps:
	uv lock --upgrade --exclude-newer "7 days" \
	    $(foreach pkg,$(UV_COOLDOWN_EXEMPT),--exclude-newer-package $(pkg)=false)
	uv lock
	uv run --only-group=lint prek autoupdate --freeze --cooldown-days 7 \
	    $(foreach tag,$(PREK_EXCLUDE_TAGS),--exclude-tag $(tag))
