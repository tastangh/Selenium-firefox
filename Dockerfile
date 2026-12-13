# syntax=docker/dockerfile:1

ARG PYTHON_VERSION=3.12
ARG GECKODRIVER_VERSION=0.35.0

FROM python:${PYTHON_VERSION}-slim-bookworm AS builder

WORKDIR /build
COPY requirements.txt .
RUN pip wheel --no-cache-dir --wheel-dir /wheels -r requirements.txt

FROM python:${PYTHON_VERSION}-slim-bookworm AS runtime

ARG GECKODRIVER_VERSION=0.35.0

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    MOZ_HEADLESS=1 \
    XVFB_GEOMETRY=1280x1024x24 \
    TEST_DIR=/app/tests/robot \
    RESULTS_DIR=/app/results

RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        dbus \
        firefox-esr \
        fonts-liberation \
        xvfb \
    && curl -fsSL "https://github.com/mozilla/geckodriver/releases/download/v${GECKODRIVER_VERSION}/geckodriver-v${GECKODRIVER_VERSION}-linux64.tar.gz" \
        -o /tmp/geckodriver.tar.gz \
    && tar -C /usr/local/bin -xzf /tmp/geckodriver.tar.gz \
    && chmod +x /usr/local/bin/geckodriver \
    && rm -rf /tmp/geckodriver.tar.gz /var/lib/apt/lists/*

COPY --from=builder /wheels /wheels
RUN pip install --no-cache-dir /wheels/* && rm -rf /wheels

RUN useradd --create-home --shell /bin/bash tester
WORKDIR /app

COPY --chown=tester:tester scripts/run_tests.sh /app/scripts/run_tests.sh
COPY --chown=tester:tester tests/robot /app/tests/robot
RUN chmod +x /app/scripts/run_tests.sh && mkdir -p /app/results && chown -R tester:tester /app

USER tester

HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD firefox-esr --version && geckodriver --version && robot --version

ENTRYPOINT ["/app/scripts/run_tests.sh"]
