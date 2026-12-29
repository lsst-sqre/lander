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

Run linting/formatting:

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
- Frontend assets built with Webpack and Gulp
- Uses pytest for unit testing
- Integration tests in bash scripts
- Code formatting with black (79 char line length)
- Import sorting with isort
