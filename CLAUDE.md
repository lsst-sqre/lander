# Claude Configuration for Lander

This is an HTML landing page generator for LSST PDF documentation. It's a Python project with Node.js/Webpack for frontend asset building.

## Commands

Build frontend assets:

```bash
npm run build
```

Install the development environment from `uv.lock`:

```bash
make init
```

Run tests:

```bash
uv run --only-group=tox tox run -e py
```

Run linting/formatting (prek runs the hooks in `.pre-commit-config.yaml`):

```bash
uv run --only-group=tox tox run -e lint
```

Run type checking:

```bash
uv run --only-group=tox tox run -e typing
```

Build the sdist and wheel and check them, as the release build in CI does (build the assets with `gulp assets --env=deploy` first):

```bash
uv run --only-group=tox tox run -e packaging
```

Update `uv.lock` and the hooks to the newest releases that are at least seven days old:

```bash
make update-deps
```

If that wait blocks a release that is needed, follow "When the wait blocks a release you need" in `README.rst`.

Run end-to-end integration tests:

```bash
make test
```

## Project Structure

- `src/lander/` - Python source code
- `tests/` - Python unit tests
- `integration-tests/` - End-to-end integration tests
- `js/`, `scss/` - Frontend source files
- `gulpfile.js`, `webpack.config.js` - Build configuration

## Development Notes

- Python package managed with setuptools
- Python dependencies are pinned in `uv.lock`; tox installs its environments from it (tox-uv)
- The hooks in `.pre-commit-config.yaml` are pinned to commits (`rev: <commit SHA>  # frozen: <tag>`); update them with `make update-deps`, never with a plain `prek autoupdate`, which replaces the commits with tags and takes pre-release tags
- Frontend assets built with Webpack and Gulp
- Uses pytest for unit testing
- Integration tests in bash scripts
- Code formatting with black (79 char line length)
- Import sorting with isort
