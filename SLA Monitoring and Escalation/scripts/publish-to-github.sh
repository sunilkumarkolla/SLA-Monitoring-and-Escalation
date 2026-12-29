#!/usr/bin/env bash
# Optional student helper. Publishes THIS folder to the student's own GitHub account.
# Never asks for a password. Never prints or stores an access token.
# Never uses a faculty account.

set -euo pipefail

REPO_NAME="${REPO_NAME:-servicenow-project-03-sla-monitoring}"
STUDENT_SLOT="${STUDENT_SLOT:-03}"

echo "ServiceNow student publishing helper"
echo "Student slot: ${STUDENT_SLOT}"
echo "Suggested repository: ${REPO_NAME}"
echo

if ! command -v git >/dev/null 2>&1; then
  echo "Git is not installed. Install Git from https://git-scm.com/downloads and run this script again."
  exit 1
fi
echo "Git found: $(git --version)"

AUTH_OK=0
if command -v gh >/dev/null 2>&1; then
  if gh auth status >/dev/null 2>&1; then
    AUTH_OK=1
    echo "GitHub CLI is authenticated."
    echo "Signed-in account: $(gh api user --jq .login 2>/dev/null || echo unknown)"
  else
    echo "GitHub CLI is installed but not authenticated."
    echo "Run the official login flow yourself:"
    echo "  gh auth login"
    echo "Then run this helper again."
  fi
else
  echo "GitHub CLI was not found. You can still publish with Git after you sign in through your credential manager,"
  echo "or install GitHub CLI from https://cli.github.com and run: gh auth login"
fi

if [ "${AUTH_OK}" -ne 1 ]; then
  echo
  echo "Authentication is not confirmed in this terminal."
  echo "Use the official GitHub login flow, then rerun this helper."
  echo "This helper will not ask for a password or token."
  exit 2
fi

ACCOUNT="$(gh api user --jq .login)"
echo
echo "This helper will publish to the signed-in account: ${ACCOUNT}"
echo "If this is a faculty account, stop now. Students must publish to their own accounts."
printf "Type your GitHub username to confirm it is yours: "
read -r CONFIRM
if [ "${CONFIRM}" != "${ACCOUNT}" ]; then
  echo "Username did not match the signed-in account. Nothing was published."
  exit 1
fi

printf "Repository name [%s]: " "${REPO_NAME}"
read -r INPUT_NAME
if [ -n "${INPUT_NAME}" ]; then
  REPO_NAME="${INPUT_NAME}"
fi

if gh repo view "${ACCOUNT}/${REPO_NAME}" >/dev/null 2>&1; then
  echo "Repository ${ACCOUNT}/${REPO_NAME} already exists. This helper will not overwrite it."
  echo "Choose a different name, or push manually after you review the existing repository."
  exit 1
fi

if [ ! -d .git ]; then
  git init
  git branch -M main
fi

git add .
if git diff --cached --quiet; then
  echo "Nothing new to commit."
else
  git commit -m "Add assigned ServiceNow project package"
fi

echo "Creating repository ${ACCOUNT}/${REPO_NAME} in your account..."
gh repo create "${REPO_NAME}" --private --source=. --remote=origin --push

echo
echo "Published to https://github.com/${ACCOUNT}/${REPO_NAME}"
echo "Make the repository public only when your faculty asks for a public link."
echo "Add your own screenshots and test results, then commit and push again."
