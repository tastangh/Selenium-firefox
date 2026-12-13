"""Static and structural validation tests for the Selenium-Firefox container."""
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parents[1]


def test_dockerfile_hardening_and_multistage() -> None:
    content = (ROOT / "Dockerfile").read_text(encoding="utf-8")
    assert "AS builder" in content
    assert "AS runtime" in content
    assert "USER tester" in content
    assert "HEALTHCHECK" in content
    assert "ENTRYPOINT [\"/app/scripts/run_tests.sh\"]" in content
    assert "slim-bookworm" in content

    # Verify every COPY source path exists in the repo (excluding --from=builder)
    for line in content.splitlines():
        stripped = line.strip()
        if stripped.startswith("COPY ") and "--from=" not in stripped:
            tokens = [t for t in stripped.split()[1:] if not t.startswith("--")]
            src = tokens[0]
            assert (ROOT / src).exists(), f"Missing COPY source in Dockerfile: {src}"


def test_entrypoint_script_syntax_and_strict_mode() -> None:
    script = ROOT / "scripts" / "run_tests.sh"
    assert script.exists()
    text = script.read_text(encoding="utf-8")
    assert "set -euo pipefail" in text
    assert "--server-args=\"-screen 0 ${XVFB_GEOMETRY}\"" in text
    res = subprocess.run(["bash", "-n", str(script)], capture_output=True, text=True, check=False)
    assert res.returncode == 0, res.stderr


def test_requirements_and_robot_suite_present() -> None:
    reqs = (ROOT / "requirements.txt").read_text(encoding="utf-8").splitlines()
    pinned = [r for r in reqs if "==" in r]
    assert len(pinned) >= 3
    assert any(r.startswith("robotframework==") for r in pinned)
    assert any(r.startswith("robotframework-seleniumlibrary==") for r in pinned)

    suite = (ROOT / "tests" / "robot" / "smoke.robot").read_text(encoding="utf-8")
    for section in ("*** Settings ***", "*** Variables ***", "*** Test Cases ***"):
        assert section in suite
    assert re.search(r"Open Browser\s+\$\{TARGET_URL\}", suite)
