# Selenium Firefox Robot Framework Container

[![Docker](https://img.shields.io/badge/Docker-Multi--Stage-2496ED.svg)](Dockerfile)
[![Python 3.12](https://img.shields.io/badge/Python-3.12-blue.svg)](requirements.txt)
[![Robot Framework](https://img.shields.io/badge/Robot%20Framework-7.1.1-000000.svg)](tests/robot/smoke.robot)
[![CI](https://img.shields.io/badge/CI-GitHub%20Actions-2088FF.svg)](.github/workflows/ci.yml)

Hardened, multi-stage Docker runtime for headless Firefox browser automation using Robot Framework, SeleniumLibrary, Geckodriver, and Xvfb.

## Visual Proof

![Container Hardening Audit](docs/assets/container-audit-comparison.png)

*Direct static comparison between the legacy `python:3.7-alpine3.15` Dockerfile (`15 RUN` layers, musl/glibc geckodriver mismatch, root execution) and the refactored `python:3.12-slim-bookworm` multi-stage build (`5 RUN` layers, 6/6 hardening checks).*

## System Architecture

```mermaid
flowchart LR
    REQ["requirements.txt (Pinned)"] --> BUILDER["Stage 1: Wheel Builder (python:3.12-slim)"]
    BUILDER --> RUNTIME["Stage 2: Runtime (firefox-esr + geckodriver + xvfb)"]
    SCRIPT["scripts/run_tests.sh"] --> RUNTIME
    ROBOT["tests/robot/smoke.robot"] --> RUNTIME
    RUNTIME --> OUT["results/YYYYMMDD_HHMMSS/ (log.html, report.html, output.xml)"]
```

## Repository Structure

```text
Selenium-firefox/
├── Dockerfile                      # Multi-stage glibc-native Firefox + Geckodriver image
├── requirements.txt                # Pinned Robot Framework & SeleniumLibrary versions
├── scripts/run_tests.sh            # Strict-mode Xvfb + Robot Framework entrypoint
├── scripts/generate_plots.py       # Reproducible Dockerfile audit figure generator
├── tests/robot/smoke.robot         # Headless Firefox smoke test suite
├── tests/test_container_config.py  # Pytest static/syntax/hardening validation suite
├── docs/assets/                    # Generated audit chart
├── .dockerignore                   # Excludes git metadata and test results from build context
└── .github/workflows/ci.yml        # Automated pytest + README link check
```

## Quick Start

### Build and Run the Container

```bash
docker build -t selenium-firefox-robot .
docker run --rm \
  -e TARGET_URL="https://example.com" \
  -e EXPECTED_TEXT="Example Domain" \
  -v "$(pwd)/results:/app/results" \
  selenium-firefox-robot
```

### Run Local Configuration & Syntax Validation

```bash
pytest -v
```

## Verified Results & Benchmarks

| Check | Legacy Image | Refactored Image | Verification |
| :--- | :---: | :---: | :--- |
| Base Image | `python:3.7-alpine3.15` (EOL) | `python:3.12-slim-bookworm` | `test_dockerfile_hardening_and_multistage` |
| `RUN` Layers | `15` | `5` (multi-stage) | `scripts/generate_plots.py` |
| Geckodriver ABI | glibc binary on musl Alpine | glibc binary on Debian | `Dockerfile` |
| Execution User | `root` | Non-root `tester` | `USER tester` |
| Entrypoint Script | Unchecked bash, unused `GEOMETRY` | `set -euo pipefail`, `xvfb-run` geometry | `bash -n` (`pytest` 3/3 passed) |

## Limitations

- CI validates Dockerfile structure, copy paths, dependency pins, shell syntax (`bash -n`), and Robot Framework test structure without pulling the full browser image on every commit.
- Live browser execution requires Docker with outbound network access to `TARGET_URL` (or a local container network).

## License

No explicit `LICENSE` file is committed in this repository. All rights reserved by the author unless otherwise specified.
