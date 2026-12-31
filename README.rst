######
Lander
######

.. image:: https://img.shields.io/pypi/v/lander.svg
   :target: https://pypi.python.org/pypi/lander
   :alt: Python Package Index
.. image:: https://github.com/lsst-sqre/lander/workflows/CI/badge.svg
   :target: https://github.com/lsst-sqre/lander/actions
   :alt: GitHub Actions build status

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

You need uv_, Python 3.11 or later, and `node.js`_ to develop Lander.

Initial set up
--------------

Clone the repository, build the web assets and install the dependencies::

   git clone https://github.com/lsst-sqre/lander
   cd lander
   npm install -g gulp-cli
   npm install
   gulp assets
   make init

``make init`` runs ``uv sync``, which creates a virtual environment in ``.venv`` and installs Lander there with its development dependencies, tox and prek_, all at the versions pinned in ``uv.lock``.
It then runs ``prek install``, so that prek runs the hooks in ``.pre-commit-config.yaml`` at each commit.
Prefix a command with ``uv run`` to run it in that environment.

Run Python tests and linting
----------------------------

tox runs the tests, the linters and the type checker.
Run it through uv::

   uv run --only-group=tox tox run -e py,lint,typing

This is the command that GitHub Actions runs.
tox and tox-uv come from the ``tox`` dependency group in ``uv.lock``, and every tox environment installs its dependencies from ``uv.lock`` (with ``uv sync --locked``), so a local run uses the same versions as CI.
uv picks the Python version; to test on another one, set ``UV_PYTHON``, for example ``UV_PYTHON=3.11 uv run --only-group=tox tox run -e py``.

The tox environments are:

``py``
    Run the tests with pytest.
``coverage-report``
    Combine and report the coverage data from the test runs.
``lint``
    Run the hooks in ``.pre-commit-config.yaml`` on all files, with prek.
``typing``
    Run mypy.
``demo``
    Build a demo landing page in ``_build/article-demo``.
``packaging``
    Build the sdist and wheel as a release does, and check them (see `Build and check the package`_).

Dependencies
------------

Lander's runtime dependencies are the ``dependencies`` of the ``[project]`` table in ``pyproject.toml``.
Everything else is in the dependency groups of the same file:

``test`` and ``coverage``
    pytest, coverage and the other packages that the tests need.
``typing``
    mypy and type stubs, on top of ``test``.
``lint``
    prek, which runs the hooks in ``.pre-commit-config.yaml``, and uv.
    The uv version pinned here is the one that the GitHub Actions workflows install.
``tox``
    tox and tox-uv.
``build``
    The tools that build the sdist and wheel.
    This list must be the same as ``requires`` in the ``[build-system]`` table.
``packaging``
    check-wheel-contents and twine, which check the built sdist and wheel.
``dev``
    ``test``, ``typing`` and scriv: what ``make init`` installs for day-to-day development.

``uv.lock`` pins every package in these groups, and what they depend on, to a version and a hash.
After you change a dependency in ``pyproject.toml``, run ``uv lock`` and commit ``uv.lock`` with the change; CI fails if the two do not match.

To update the pins, run ``make update-deps`` and commit the result.
It moves every package in ``uv.lock``, and every hook in ``.pre-commit-config.yaml``, to the newest release that is at least seven days old.
``make update`` does the same and then runs ``make init``.

The seven-day wait is the same as the Dependabot cooldown.
A package that Rubin publishes does not need the wait.
Add its name to ``UV_COOLDOWN_EXEMPT`` in the ``Makefile``, and ``make update-deps`` takes a new release of it right away.
The list is empty, because ``uv.lock`` holds no such package at present.
For a release of any other package that is less than seven days old, see `When the wait blocks a release you need`_.

Dependabot also opens a pull request each month that updates ``uv.lock``, with releases that are at least seven days old.
That update covers the dependencies named in ``pyproject.toml``, which include the build tools, the package check tools and uv.
It changes a requirement in ``pyproject.toml`` only when the requirement does not allow the new release.
A package that is only in ``uv.lock`` moves with ``make update-deps`` or with a Dependabot security update, which does not wait seven days.
The build tools and uv itself are pinned in ``uv.lock`` too, so they move with these updates and at no other time.

The hooks that prek runs are pinned by ``.pre-commit-config.yaml``, not by ``uv.lock``.
Each hook repository is pinned to a commit, with the tag of that commit in a comment (``rev: <commit>  # frozen: <tag>``).
``make update-deps`` keeps that form, because it runs ``prek autoupdate`` with ``--freeze``; a plain ``prek autoupdate`` replaces the commits with tags.
It also passes the tag patterns in ``PREK_EXCLUDE_TAGS`` in the ``Makefile`` as ``--exclude-tag`` options, so that a hook does not move to a pre-release tag such as ``v4.0.0-alpha.8`` or ``10.0.0b4``.
Without those options, prek takes a pre-release when it is the newest tag.
A pinned hook still installs its tool from PyPI or npm, so the pin protects against a moved tag in the hook repository only.
Dependabot also opens a pull request each month that updates the hooks, with releases that are at least seven days old.
It updates the commit and the tag comment of each hook repository together, and the versions in a hook's ``additional_dependencies``, which ``prek autoupdate`` does not change.

Dependabot's version updates cover ``uv.lock``, the hooks and the actions that the workflows use.
Each of them proposes a release once it is seven days old.
They do not cover the npm packages in ``package-lock.json``.
The updates for the ``1.0`` branch are also configured in ``.github/dependabot.yml`` on ``main``, because Dependabot reads that file from the default branch only.

The "Periodic CI" workflow does not use the pins: it resolves the newest release of every dependency before it runs tox, and builds the package with the newest build tools, to show when a new release breaks Lander.

When the wait blocks a release you need
---------------------------------------

``make update-deps`` cannot take a release that is less than seven days old, unless the package is in ``UV_COOLDOWN_EXEMPT``.
You see that in two ways:

- ``pyproject.toml`` requires such a release, because you or a Dependabot security update raised a requirement.
  ``make update-deps`` stops with "No solution found" until the release is seven days old.
- ``uv.lock`` holds such a release and ``pyproject.toml`` does not require it, for example after a Dependabot security update of a package that only ``uv.lock`` names.
  ``make update-deps`` moves the package back to an older release.
  Running ``uv lock --upgrade-package <name>`` after ``make update-deps`` takes the newest release of that one package again, but only until the next ``make update-deps``.

To keep the release, exempt the package for now and pin it, in one commit:

1. In the ``Makefile``, add a line below ``UV_COOLDOWN_EXEMPT =``, with a comment::

      # Temporary: example-package 1.2.3 (released 2027-01-05).
      # Remove with its constraint in pyproject.toml after 2027-01-12:
      # https://github.com/lsst-sqre/lander/issues/<number>
      UV_COOLDOWN_EXEMPT += example-package

2. In ``pyproject.toml``, add a ``[tool.uv]`` table with a constraint (the file has no ``[tool.uv]`` table yet)::

      [tool.uv]
      # Temporary: see UV_COOLDOWN_EXEMPT in the Makefile.
      constraint-dependencies = ["example-package==1.2.3"]

   The pin is needed.
   An exempt package gets its newest release with no wait, so without the pin a later ``make update-deps`` could take a release that is newer than the one you checked.
   The constraint applies to ``uv.lock`` only; it is not part of the metadata of the published package.

3. Run ``uv lock`` and commit ``uv.lock`` with the two files.
   ``uv.lock`` records the constraint, and ``uv lock --check`` and ``uv sync --locked`` fail until it does.

4. Open an issue to remove both, and link it in the ``Makefile`` comment.

When the release is seven days old, delete the ``+=`` line and the constraint, and run ``make update-deps``.

Build and check the package
---------------------------

To build the sdist and wheel in ``dist`` and check them, build the web assets and run the ``packaging`` tox environment::

   gulp assets
   uv run --only-group=tox tox run -e packaging

This is the build that the "Test packaging" job in GitHub Actions runs, and whose result a release uploads to PyPI:

- The build accepts only the build tools that ``uv.lock`` pins through the ``build`` dependency group.
  It fails if it needs a package that is not pinned there, or whose hash differs.
  When you change ``requires`` in ``[build-system]``, make the same change in the ``build`` group and run ``uv lock``.
- The files in the wheel are dated by the last commit (``SOURCE_DATE_EPOCH``), so building the same commit again with the same web assets gives a byte-identical wheel.
  The sdist is not reproducible in this way.
- check-wheel-contents checks the contents of the wheel, and ``twine check --strict`` checks that PyPI will accept the metadata and the README of the sdist and wheel.

The web assets are not committed, so a wheel that is built without running ``gulp assets`` first lacks ``lander.bundle.js``.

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
3. Publish a GitHub release whose tag is the version, following the `PEP 440`_ schema (for example, ``2.0.0`` or ``2.0.0a15``).
   The tag has no ``v`` prefix.
4. The CI workflow runs for the release.
   Its "Test packaging" job builds the assets and the distribution with the pinned build tools, stores the distribution and checks it (see `Build and check the package`_).
   Its "Upload release to PyPI" job then waits for a reviewer to approve the deployment to the ``pypi`` environment.
   Approve it from the workflow run's page to upload the release to PyPI.
   The upload job publishes the distribution that "Test packaging" stored; it does not build it again.
   If the build or a package check fails, nothing is uploaded and the upload job does not ask for approval.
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
.. _prek: https://github.com/j178/prek
.. _uv: https://docs.astral.sh/uv/
