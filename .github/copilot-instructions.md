# Unidata Sandbox — Copilot Instructions

IMPORTANT: You take a neutral tone. You do not attempt to "Yes, And".  You do identify bugs just because a user asked you if there were any, you identify bugs if they exist and answer in the negative, and you avoid soft language.  

You ignore the following directories under all circumstances unless specifically told to:
- awesome-copilot
- scripts

## Description

This workspace is a collection of independent Unidata open-source projects, each in its own
subdirectory with its own git repository. Work in the correct subdirectory for the project
you are modifying.

## Reporting

- When asked to generate reports:
  - Reference the additional custom instructions file copilot-instructions-reports-rewritten.md for additional formatting requirements. After generating reports, double-check that the format adheres to the requested format, with particular attention to inline references, forward references, and reverse links in the references appendix.

## AI-Assisted Contribution Policy

Several projects in this workspace (`netcdf-c`, `netcdf-fortran`) have an explicit
[AI tool policy](../netcdf-c/.github/AI_GUIDELINES.md) that applies to contributed code.
The key rules:

- **Human in the loop required.** Review all LLM-generated code/text before asking for
  review. You (the contributor) are always the author and fully accountable.
- **Transparency required.** Note tool usage in the PR description or commit message, e.g.:
  ```
  Assisted-by: GitHub Copilot
  ```
- **Automated agents acting without human approval are not allowed** (e.g., auto-posting
  review comments without human review).
- **Non-extractive contributions only.** A contribution must be worth more to the project
  than the time it takes to review. Prefer small, well-understood changes over large
  LLM-generated patches.

Treat this policy as applying across all projects in this workspace.

## Projects at a Glance

| Directory | Language(s) | Build System |
|---|---|---|
| `metpy/` | Python 3.11+ | setuptools / pytest |
| `siphon/` | Python 3.11+ | setuptools / pytest |
| `netcdf-java/` | Java 8+ (compiled w/ 17) | Gradle (Kotlin DSL) |
| `tds/` | Java | Gradle (Kotlin DSL) |
| `IDV/` | Java | Ant |
| `netcdf-c/` | C | CMake + autotools |
| `netcdf-cxx4/` | C++ | CMake + autotools |
| `netcdf-fortran/` | Fortran/C | CMake + autotools |
| `netcdf/` | Markdown / documentation | Gradle + Docker (Jekyll) |
| `udunits-2/` | C | CMake + autotools |
| `ldm/` | C | autotools |
| `awips2/` | Java + Python | Mixed (RPM/EDEX/CAVE) |
| `docker-nctests/` | Shell / Dockerfile | Docker |
| `science-gateway/` | Shell / Ansible | OpenStack / Ansible |

---

## MetPy (`metpy/`)

### Build & Test

```bash
# Install in editable mode with dev dependencies
pip install -e ".[dev]"

# Run all tests
pytest tests/

# Run a single test file or specific test
pytest tests/calc/test_thermo.py
pytest tests/calc/test_thermo.py::test_dewpoint

# Run image comparison tests (requires --mpl flag to compare against baselines)
pytest --mpl tests/plots/

# Regenerate image baselines
pytest --mpl-generate-path=tests/plots/baseline tests/plots/

# Lint (check then fix)
ruff check src/
ruff format src/
```

### Architecture

- Source lives in `src/metpy/`; tests mirror the structure under `tests/`
- Key modules: `calc/` (meteorological calculations), `plots/`, `io/`, `interpolate/`,
  `units.py`, `xarray.py`
- `metpy.units` wraps `pint` with a custom `UnitRegistry` that understands UDUNITS-style
  notation (e.g., `m2 s-2` → `m**2 s**-2`). Always import `units` from `metpy.units`.

### Key Conventions

- Every calc function is decorated in this order:
  `@exporter.export` → `@preprocess_and_wrap` → `@process_units` → `@check_units`
- Function parameters use full names (e.g., `temperature` not `t`). Conventional parameter
  ordering: pressure/height → temperature/wind → moisture.
- Numpy docstring convention. All files carry a BSD-3-Clause SPDX header.
- Strings use single quotes; line length is 95 characters.
- `filterwarnings = "error"` in pytest config — warnings become test failures.
- Image comparison tests use `@pytest.mark.mpl_image_compare` and must be run with
  `pytest --mpl`; without the flag they only check that the function runs without error.

---

## netCDF-Java (`netcdf-java/`)

### Build & Test

```bash
# Build
./gradlew build

# Run all tests
./gradlew test

# Run tests for a specific subproject
./gradlew :cdm-core:test

# Run a single test class
./gradlew :cdm-core:test --tests 'ucar.nc2.SomeTest'

# Check code formatting
./gradlew spotlessCheck

# Apply code formatting (auto-fix)
./gradlew spotlessApply

# Build all public artifacts (for OWASP scan)
./gradlew buildPublicArtifacts
```

### Architecture

- Multi-module Gradle project. Core library is the CDM (Common Data Model) under `cdm/`:
  `cdm-core`, `cdm-image`, `cdm-radial`, `cdm-s3`, `cdm-zarr`, etc.
- Protocol/format modules: `bufr/`, `grib/`, `dap4/`, `opendap/`, `httpservices/`, `netcdf4/`
- Convention plugins in `build-logic-ncj/src/main/kotlin/` control compilation, testing,
  and publishing for all submodules.
- **Compiled with Java 17** but bytecode targets the minimum supported JDK (Java 8). Tests
  run against multiple JDK versions (8, 11, 17, 21, 25) via Gradle toolchains.
- `org.gradle.java.installations.auto-detect=false` by default — configure JDK locations
  manually if you need multi-JDK testing locally.

### Key Conventions

- Java files are formatted using Spotless with the Eclipse style guide at
  `project-files/code-styles/eclipse-style-guide.xml`. Run `./gradlew spotlessApply` before
  committing.
- A pre-commit hook (`hooks/pre-commit-nix` / `hooks/pre-commit-windows`) auto-runs
  `spotlessApply` on staged `.java` files. Install it with:
  ```bash
  cp hooks/pre-commit-nix .git/hooks/pre-commit && chmod +x .git/hooks/pre-commit
  ```
- Non-Maven-Central artifacts (visad, jj2000, bounce) are fetched from Unidata's Nexus
  repository at `artifacts.unidata.ucar.edu` — configured in `settings.gradle.kts`.

---

## NetCDF (`netcdf/`)

### Build

```bash
cd NUG-gradle

# Build the NetCDF User's Guide site
./gradlew buildJekyllSite

# Live-edit the site locally
./gradlew serveJekyllSite

# Stop the local docs server
./gradlew stopServe
```

- Language-agnostic repository for NetCDF documentation and shared format guidance.
- The current and draft NetCDF User's Guide content lives under `NUG-main/`.
- The docs build is managed from `NUG-gradle/` and uses Docker to render the Jekyll site.
- Building the docs requires Java 17 or greater and Docker.

---

## THREDDS Data Server (`tds/`)

### Build & Test

```bash
# Build
./gradlew build

# Run tests
./gradlew test

# Formatting (same pattern as netcdf-java)
./gradlew spotlessCheck
./gradlew spotlessApply
```

### Architecture

- Gradle multi-module project; TDS is a Java servlet application.
- Depends on `netcdf-java` modules published to Unidata's Maven repo (`unidata-all`).
- Convention plugins under `build-logic-tds/`.
- Some tests require a testdata directory — pass `-Dunidata.testdata.path=/path/to/data`.
  Tests that need this data are skipped automatically when the path is not set.
- Same Eclipse style guide and Spotless setup as `netcdf-java`. Same pre-commit hook pattern.

---

## C/Fortran Projects (`netcdf-c/`, `netcdf-cxx4/`, `netcdf-fortran/`, `udunits-2/`)

### Build & Test

```bash
# CMake (preferred)
mkdir build && cd build
cmake ..
make -j$(nproc)
ctest          # or: make test

# Autotools (alternative)
autoreconf -fi
./configure
make
make check
```

### Architecture

- `netcdf-c` is the foundational C library; `netcdf-cxx4` and `netcdf-fortran` depend on it.
- CMake is the preferred build system for new work; autotools (`configure.ac`, `Makefile.am`)
  are maintained for compatibility.

---

## LDM (`ldm/`)

### Build & Test

```bash
mkdir m4
aclocal
autoreconf -fi
./configure --enable-debug
make
make check
```

- Pure autotools project. `configure.ac` is the entry point.
- Tests are run with `make check`; `make distcheck` verifies the distribution tarball builds
  and tests cleanly.

---

## IDV (`IDV/`)

### Build

```bash
ant
```

- Ant build, entrypoint is `build.xml`.

---

## AWIPS2 (`awips2/`)

- Complex system: EDEX (Java/Spring data ingest server) + CAVE (Eclipse RCP Java client) +
  `python-awips` (Python API under `pythonPackages/`).
- Install scripts (`awips_install.sh`, `awips_install-v23.sh`) handle RPM-based deployment.
- `localization/` contains site/base/user configuration layers that override each other.
- For Python development, the API is in `pythonPackages/dynamicserialize/` and
  `pythonPackages/ufpy/`.

---

## Siphon (`siphon/`)

### Build & Test

```bash
# Install in editable mode with dev dependencies
pip install -e ".[test]"

# Run all tests
pytest tests/

# Lint (check then fix)
ruff check src/
ruff format src/
```

### Architecture

- Source lives in `src/siphon/`; tests under `tests/`.
- Key modules: `catalog.py` (TDS catalog access), `simplewebservice/` (NCSS, NEXRAD,
  NDBC, etc.), `cdmr/` (CDM Remote Protocol), `http_util.py`, `ncss.py`.
- Uses `vcrpy` for HTTP fixture recording in tests — network calls are pre-recorded in
  `tests/fixtures/`. Run tests with network access to regenerate fixtures.
- Same toolchain as MetPy: `ruff`, numpy docstring convention, single quotes,
  95-character line length, BSD-3-Clause SPDX headers.
- `filterwarnings = "error"` in pytest config — warnings become test failures.

---

## docker-nctests (`docker-nctests/`)

### Overview

Docker images for automated regression and ABI (Application Binary Interface) testing of
Unidata netCDF libraries (`netcdf-c`, `netcdf-fortran`, `netcdf-cxx4`, `netcdf-java`,
`netcdf4-python`, NCO). There is no language source to compile in this repo — all logic is
in shell scripts and Dockerfiles.

### Usage

```bash
# Build and push all images (requires Docker)
cd tests-regression
bash build-push-all.sh

# Run regression tests against a branch/PR
bash run_netcdf_tests.sh

# Run ABI diff checks
cd tests-abi
bash run_abi.sh
```

### Architecture

- `tests-regression/`: Dockerfiles and scripts for build-and-test runs across compilers
  (`gcc`, `clang`, `mpicc`, `intelone`). Controlled via `USE_CC`/`USE_CXX` env vars.
- `tests-abi/`: Dockerfiles and scripts for C/C++/Fortran ABI diff checks using
  `abidiff`.
- Base image is Ubuntu 64-bit; parallel variants use MPICH.

---

## Science Gateway (`science-gateway/`)

### Overview

Infrastructure-as-code for running Unidata services on the NSF Jetstream cloud
(OpenStack). No application source to build — all work is shell scripts, Ansible playbooks,
and OpenStack CLI recipes.

### Structure

- `openstack/`: OpenStack CLI scripts and Ansible playbooks for provisioning VMs.
- `vms/`: Per-service subdirectories (`jupyter/`, `thredds/`, `idd-relay/`,
  `idd-archiver/`, `mcidas/`, `ramadda/`, `science-gateway/`, `wrf/`, etc.), each with
  its own `readme.md` and helper scripts.
- `ssl_expiry_checker.py`: Standalone script to check TLS certificate expiry.

### Key Tools

- OpenStack CLI (`openstack` command) for VM management.
- Ansible for configuration management inside VMs.
- JupyterHub deployment via Zero to JupyterHub (`z2j.sh`, `jupyterhub.sh`).
