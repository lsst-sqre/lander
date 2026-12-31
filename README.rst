######
Lander
######

.. image:: https://img.shields.io/pypi/v/lander.svg
   :target: https://pypi.python.org/pypi/lander
   :alt: Python Package Index
.. image:: https://img.shields.io/travis/lsst-sqre/lander.svg
   :target: https://travis-ci.org/lsst-sqre/lander
   :alt: Travis CI build status

**HTML landing page generator for LSST PDF documentation deployed from Git to LSST the Docs.**

Installation
============

Lander works with Python 3.5 or above.
You can install it from PyPI::

  pip install lander

Run ``lander -h`` for command line help.

Usage
=====

Basic usage
-----------

To create a landing page website, run ``lander`` with the local PDF file's path::

  lander --pdf <path>

The built PDF landing page site is available, by default, from the ``_build`` directory.
View the site in a browser by running a Python web server::

   cd _build && python -m http.server 8000 --bind 127.0.0.1

Get metadata from an lsstdoc document
-------------------------------------

With the ``--lsstdoc <tex path>`` argument, Lander will attempt to scrape metadata from the source of a ``lsstdoc``-class LaTeX file, including:

- abstract
- authors
- document handle
- title

See https://lsst-texmf.lsst.io for information about the ``lsstdoc`` class.

Get metadata from the Travis environment
----------------------------------------

If you're running on Travis CI, set the ``--env=travis`` to get metadata from Travis's environment variables:

- ``$TRAVIS_COMMIT``
- ``$TRAVIS_BRANCH``
- ``$TRAVIS_TAG``
- ``$TRAVIS_REPO_SLUG``
- ``$TRAVIS_JOB_NUMBER``

Overriding metadata
-------------------

Lander tries to get as much metadata from the environment as possible (including from the Git repository and the LaTeX document itself), but sometimes this isn't possible.
In this case you can explicitly set metadata with these flags (see ``lander -h`` for more information):

- ``--abstract``
- ``--authors`` (see note)
- ``--title``
- ``--handle`` (such as ``LDM-151``)
- ``--repo-url`` (such as ``https://github.com/lsst/ldm-151``)
- ``--repo-branch`` (such as ``master``)
- ``--date`` (such as ``2017-05-22``)
- ``--docushare-url`` (prefer the multi-version form, ``https://ls.st/ldm-151*``)

``--authors`` should be a JSON-formatted array, even for a single author.
For example::

  --authors "[\"First Author\", \"Second Author\"]"

Distributing extra files from the landing page
----------------------------------------------

To include ancillary files with the main PDF document, provide their file paths with the ``--extra-download`` argument.
These extra files are listed in the **Downloads** section of the landing page.
The main PDF is always included first in this list.

For example::

   --extra-download demo.ipynb

Uploading to LSST the Docs
--------------------------

Lander works well with LSST the Docs.
Lander can upload pages directly to LSST the Docs for you with these configurations:

- ``--upload`` — provide this flag to indicate a build should be uploaded.
- ``--ltd-product`` — Name of the product on LSST the Docs.
- ``--keeper-url`` or ``$LTD_KEEPER_URL``.
- ``--keeper-user`` or ``$LTD_KEEPER_USER``.
- ``--keeper-password`` or ``$LTD_KEEPER_PASSWORD``.
- ``--aws-id`` or ``$LTD_AWS_ID``.
- ``--aws-secret`` or ``$LTD_AWS_SECRET``.

Note: these are advanced configurations and are typically added to a CI configuration automatically or by a Documentation Engineer.
Reach out to `#square-docs-support <https://rubin-obs.slack.com/messages/C07QK9N14BY/>`_ on Slack for help.

Development workflow
====================

You need uv_, `node.js`_ (the version in ``.nvmrc``) and Pandoc_ to develop Lander.
uv provides the Python interpreters.

Initial set up
--------------

Clone the repository, build the web assets, and install Lander with its development dependencies::

   git clone https://github.com/lsst-sqre/lander
   cd lander
   npm install -g gulp-cli
   npm install
   gulp assets
   make init

``make init`` runs ``uv sync``, which creates a virtual environment in ``.venv`` on the Python version in ``.python-version``.
The environment has Lander as an editable install, its ``dev`` extra, and the ``tox``, ``lint`` and ``typing`` dependency groups, all at the versions that ``uv.lock`` pins.
Run a command in the environment with ``uv run``, for example ``uv run lander -h``, or activate it with ``source .venv/bin/activate``.

Dependencies
------------

``uv.lock`` pins the Python packages used for development and in GitHub Actions: Lander's dependencies, the ``dev`` extra (the test dependencies), and the dependency groups in ``pyproject.toml``:

``tox``
   tox and tox-uv, which run the test, lint and type checking environments.
``lint``
   prek, which runs the hooks in ``.pre-commit-config.yaml``, and uv itself.
   GitHub Actions installs the uv version that ``uv.lock`` pins through this group.
``typing``
   mypy.
``coverage``
   coverage, for the ``coverage-report`` tox environment.
``build``
   The requirements of ``[build-system]`` in ``pyproject.toml`` (setuptools, setuptools_scm and wheel), repeated so that ``uv.lock`` pins them for the release build.
   See `Build and check the package`_.
``packaging``
   check-wheel-contents and twine, which check the built sdist and wheel.

After changing a dependency in ``pyproject.toml``, run ``uv lock`` and commit ``uv.lock``.
GitHub Actions stops with an error if ``uv.lock`` does not match ``pyproject.toml``.
Locally, ``uv run`` brings ``uv.lock`` up to date first, and that change then has to be committed.

Three things are installed outside ``uv.lock``.
prek installs the tools for the hooks in ``.pre-commit-config.yaml`` (see `Lint hooks`_), the npm packages are pinned by ``package-lock.json``, and the build requirements (setuptools, setuptools_scm and wheel) are resolved when uv installs Lander into a development or tox environment.
The build of the package for a release is different: it uses the pinned build requirements.

Lint hooks
----------

prek_ runs the hooks in ``.pre-commit-config.yaml``: Black, isort, Flake8, blacken-docs and a few file checks.
It reads the same configuration file as pre-commit and comes from the ``lint`` dependency group.
The ``lint`` tox environment runs every hook on every file (see `Run Python tests and linting`_).

Each hook repository is pinned to a commit, because a tag can be moved::

   rev: <commit SHA>  # frozen: <tag>

The comment names the tag of that commit.
``make update-deps`` and Dependabot update the commit and the comment together.
A pinned hook still installs its tool from PyPI, so the pin protects against a moved tag in the hook repository only.

Updating dependencies
---------------------

To move the pins to newer releases, run ``make update-deps`` and open a pull request with the result.
``make update`` does the same and then reinstalls the development environment.
``make update-deps`` updates every package in ``uv.lock`` and every hook in ``.pre-commit-config.yaml`` to the newest release that is at least seven days old:

- For ``uv.lock`` it runs ``uv lock --upgrade --exclude-newer "7 days"`` and then a plain ``uv lock``.
  The first command records the seven-day cutoff in ``uv.lock``, and with that record the ``--locked`` commands in tox and in GitHub Actions fail.
  The second command removes the record and keeps the versions.
- For the hooks it runs ``prek autoupdate --freeze --cooldown-days 7``.
  ``--freeze`` keeps the hooks pinned to commits; a plain ``prek autoupdate`` replaces the commits with tags.
  It also passes the tag patterns in ``PREK_EXCLUDE_TAGS`` in the ``Makefile`` as ``--exclude-tag`` options, so that a hook does not move to a pre-release tag.
  Without those options, prek takes a pre-release when it is the newest tag, such as ``10.0.0b4`` for isort.
  It does not change the versions under ``additional_dependencies`` (the Black that blacken-docs uses).

The packages that we publish ourselves are exempt from the wait, so a new release of them is taken right away.
They are listed in ``UV_COOLDOWN_EXEMPT`` in the ``Makefile``, which now holds ltd-conveyor.
To exempt another package that we publish, add its name to that variable, with a space between names.
For any other package, see `When the wait blocks a release you need`_.
Do not set ``exclude-newer`` in ``pyproject.toml``: it would apply to every uv command, including the ones that Dependabot runs.

Dependabot also proposes updates on this branch.
It is configured in ``.github/dependabot.yml`` on the ``main`` branch, which holds the entries and the schedule for the ``1.0`` branch, because Dependabot reads that file from the default branch only:

- The ``uv`` updates change ``pyproject.toml`` and ``uv.lock`` together, once a release is seven days old.
  They cover the dependencies named in ``pyproject.toml``, which include the build tools, the package check tools, prek and uv.
  A package that is only in ``uv.lock`` moves with ``make update-deps``.
  Dependabot opens security updates against the default branch only, so none reach this branch.
- The ``pre-commit`` updates change the hooks in ``.pre-commit-config.yaml``, also once a release is seven days old: the commit and the tag comment of each hook repository, and the versions under ``additional_dependencies``.
  The ``lint`` job runs every hook, so it tests the update.
  There are no security updates for the hooks.
- The ``github-actions`` updates change the action pins in the workflow, also once a release is seven days old.

There is no Dependabot entry for the npm packages on this branch, or for the Pandoc release that the workflow downloads.

When the wait blocks a release you need
---------------------------------------

``make update-deps`` cannot take a release that is less than seven days old unless the package is exempt.
You see that in two ways:

- ``pyproject.toml`` requires such a release, because you raised a requirement, for example to take a fix.
  ``make update-deps`` stops at the first ``uv lock`` with "No solution found" until the release is seven days old.
- ``uv.lock`` holds such a release and ``pyproject.toml`` does not require it, for example because ``uv lock --upgrade-package <name>`` took a fix in a package that only the lock names.
  ``make update-deps`` moves the package back to an older release.
  Running ``uv lock --upgrade-package <name>`` after it takes the newest release again, but only until the next ``make update-deps``.

To keep the release, exempt the package for now and pin it, in one commit:

1. In the ``Makefile``, below the ``UV_COOLDOWN_EXEMPT`` list::

      # Temporary: example-package 1.2.3 (released 2027-01-05).
      # Remove with its constraint in pyproject.toml after 2027-01-12:
      # https://github.com/lsst-sqre/lander/issues/<number>
      UV_COOLDOWN_EXEMPT += example-package

2. In ``pyproject.toml``, in a new ``[tool.uv]`` table (the file has none yet)::

      [tool.uv]
      # Temporary: see UV_COOLDOWN_EXEMPT in the Makefile.
      constraint-dependencies = ["example-package==1.2.3"]

   The pin is needed.
   An exempt package gets its newest release with no wait, so without the pin a later ``make update-deps`` could take a release that is newer than the one you checked.
   The constraint does not change the metadata of the published package.

3. Run ``uv lock`` and commit ``uv.lock`` with the two files.
   ``uv.lock`` records the constraint, and ``uv lock --check`` and ``uv sync --locked`` fail until it does.

4. Open an issue to remove both, and link it in the ``Makefile`` comment.

When the release is seven days old, delete the ``+=`` line with its comment, the constraint, and the ``[tool.uv]`` table if nothing else is in it, and run ``make update-deps``.

Run Python tests and linting
----------------------------

tox runs the tests, the linters and mypy.
tox-uv installs each tox environment from ``uv.lock`` (it runs ``uv sync --locked``), and tox itself comes from the ``tox`` dependency group::

   uv run --only-group=tox tox run -e py
   uv run --only-group=tox tox run -e py3.10
   uv run --only-group=tox tox run -e lint
   uv run --only-group=tox tox run -e typing

The ``py`` environment runs pytest on the Python version in ``.python-version``, and an environment such as ``py3.10`` runs it on that version (3.10 to 3.13 are supported).
``lint`` runs the hooks in ``.pre-commit-config.yaml`` with prek (Black, isort and Flake8) and ``typing`` runs mypy.
These are the commands that GitHub Actions runs.
The tests need the built assets (``gulp assets``) and Pandoc.

To run the tests, the coverage report, the linters and mypy together::

   make pytest

You can also run end-to-end trials of landing page builds::

   make test

These integration tests clone real LSST documents, compiles them with Docker, and builds landing pages to simulate continuous delivery workflows in production.
They call the ``lander`` command, so activate the ``.venv`` environment first.
Look for sites in ``_tests``.

Build and check the package
---------------------------

To build the sdist and wheel and check them, build the assets as they are released and run the ``packaging`` tox environment::

   gulp assets --env=deploy
   uv run --only-group=tox tox run -e packaging

It runs the build and the checks of the "Test packaging" job in GitHub Actions, which builds the distribution that a release uploads to PyPI:

- The build accepts only the build tools that ``uv.lock`` pins, with their hashes, through the ``build`` dependency group.
  It fails if it needs a package that is not pinned there.
  If you change ``requires`` under ``[build-system]`` in ``pyproject.toml``, make the same change in the ``build`` group and run ``uv lock``.
  The pins move with the rest of ``uv.lock``, through ``make update-deps``.
  Lander requires ``setuptools<81`` at run time and ``uv.lock`` holds one version of each package, so that is also the setuptools that builds the package.
- check-wheel-contents checks the files in the wheel, and ``twine check --strict`` checks that PyPI accepts the metadata and can render the README and change log.
  The job runs them after it has stored the distribution, and a failed check fails the job.
- ``SOURCE_DATE_EPOCH`` is the time of the last commit, so two builds of one commit with the same assets give the same wheel.
  Compare them with ``shasum -a 256 dist/*.whl``.
  The sdist differs from one build to the next.

The job also confirms that the wheel has the assets that gulp builds.

Build a development site
------------------------

The default gulp_ workflow creates website assets and generates a test website::

   gulp

This gulp task runs a browsersync_ server and refreshes the page whenever CSS, JavaScript, or HTML assets change.

Only build assets
-----------------

If you want to only build CSS, icon, and JavaScript assets, run this task::

   gulp assets --env=deploy

This is how assets are built on CI for releases of Lander.

Developing CSS/Sass with squared
--------------------------------

Lander uses squared_ for visual design.
All Lander CSS should be committed to the squared_ repo so that LSST SQuaRE web projects share a common visual language.

To make it easier to write Sass in squared_ while developing landing pages in Lander, we recommend linking a clone of squared_ to Lander's ``node_modules``.
Assuming you're starting from the ``lander/`` root directory::

  git clone https://github.com/lsst-sqre/squared ../squared
  npm link ../squared

Some patterns:

- If you're working on a branch in squared_, then update squared's version in ``package.json`` to that branch.
  For example: ``"squared": "lsst-sqre/squared#tickets/DM-10503"``.
  This allows Travis to install the development version of squared_ when testing Lander.
  Remember to make a release of squared_ before releasing a new version of Lander, see below.

- ``scss/app.scss`` in the lander repo imports Sass partials from squared_ and other packages (including inuitcss_).

Release workflow
================

1. If squared_ was modified, create a squared_ release first.
2. Update ``package.json`` with the released version of squared_.
   Using tagged npm releases is preferred to GitHub branches to make builds of releases repeatable.
3. Publish a GitHub release whose tag is the version, following the `PEP 440`_ schema (for example, ``1.2.2``).
   The tag has no ``v`` prefix.
   Releases of the 1.x series are made from the ``1.0`` branch.
4. The CI workflow runs for the release.
   Its "Test packaging" job builds the assets and the distribution, with the build tools that ``uv.lock`` pins, and then checks the distribution (see `Build and check the package`_).
   If the build or a check fails, nothing is uploaded.
   The same job runs for every pull request, so such a failure normally shows up before a release.
   Its "Upload release to PyPI" job then waits for a reviewer to approve the deployment to the ``pypi`` environment.
   Approve it from the workflow run's page to upload the release to PyPI.
5. Merge the development branch as necessary.

Version tags cannot be moved or deleted once they are pushed, and the tag and assets of a published GitHub release cannot be changed (its title and notes can).
If a release is tagged in error, fix the problem and release the next version.

License
=======

This project is open sourced under the MIT license.
See `LICENSE <./LICENSE>`_ for details.

.. _squared: https://github.com/lsst-sqre/squared
.. _`PEP 440`: https://www.python.org/dev/peps/pep-0440/
.. _inuitcss: https://github.com/inuitcss/inuitcss
.. _browsersync: https://browsersync.io
.. _gulp: http://gulpjs.com
.. _node.js: https://nodejs.org/en/
.. _uv: https://docs.astral.sh/uv/
.. _prek: https://prek.j178.dev
.. _Pandoc: https://pandoc.org
