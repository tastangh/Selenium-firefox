*** Settings ***
Documentation     Headless Firefox smoke test suite for Robot Framework + SeleniumLibrary.
Library           SeleniumLibrary

*** Variables ***
${TARGET_URL}     %{TARGET_URL=https://example.com}
${BROWSER}        headlessfirefox
${EXPECTED_TEXT}  %{EXPECTED_TEXT=Example Domain}

*** Test Cases ***
Verify Page Loads In Headless Firefox
    [Documentation]    Opens TARGET_URL in headless Firefox and verifies expected content.
    Open Browser    ${TARGET_URL}    ${BROWSER}
    Wait Until Page Contains    ${EXPECTED_TEXT}    timeout=15s
    Title Should Not Be Empty
    [Teardown]    Close All Browsers
