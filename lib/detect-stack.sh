#!/bin/bash
# compound-engineering plugin — project stack detection
#
# Outputs JSON describing the project's language(s), framework(s),
# package manager, test runner, linter, and formatter.
#
# Usage: bash detect-stack.sh [project_dir]
# Output: JSON to stdout

PROJECT_DIR="${1:-${CLAUDE_PROJECT_DIR:-.}}"

HAS_JQ=false
command -v jq &>/dev/null && HAS_JQ=true

LANGUAGES=()
FRAMEWORKS=()
PROJECT_FILES=()
PACKAGE_MANAGER=""
TEST_RUNNER=""
LINTER=""
FORMATTER=""
BUILD_TOOL=""

# Node.js / JavaScript / TypeScript
if [ -f "$PROJECT_DIR/package.json" ]; then
  PROJECT_FILES+=("package.json")
  LANGUAGES+=("javascript")
  [ -f "$PROJECT_DIR/tsconfig.json" ] && LANGUAGES+=("typescript") && PROJECT_FILES+=("tsconfig.json")

  if [ -f "$PROJECT_DIR/pnpm-lock.yaml" ]; then PACKAGE_MANAGER="pnpm"
  elif [ -f "$PROJECT_DIR/yarn.lock" ]; then PACKAGE_MANAGER="yarn"
  elif [ -f "$PROJECT_DIR/bun.lockb" ]; then PACKAGE_MANAGER="bun"
  else PACKAGE_MANAGER="npm"; fi

  if $HAS_JQ; then
    DEPS=$(jq -r '(.dependencies // {}) + (.devDependencies // {}) | keys[]' "$PROJECT_DIR/package.json" 2>/dev/null)
  else
    DEPS=$(grep -oE '"[^"]+":' "$PROJECT_DIR/package.json" | tr -d '":' 2>/dev/null)
  fi

  echo "$DEPS" | grep -q "^react$" && FRAMEWORKS+=("react")
  echo "$DEPS" | grep -q "^vue$" && FRAMEWORKS+=("vue")
  echo "$DEPS" | grep -q "^@angular/core$" && FRAMEWORKS+=("angular")
  echo "$DEPS" | grep -q "^express$" && FRAMEWORKS+=("express")
  echo "$DEPS" | grep -q "^next$" && FRAMEWORKS+=("next")
  echo "$DEPS" | grep -q "^svelte$" && FRAMEWORKS+=("svelte")
  echo "$DEPS" | grep -q "^jest$" && TEST_RUNNER="jest"
  echo "$DEPS" | grep -q "^vitest$" && TEST_RUNNER="vitest"
  echo "$DEPS" | grep -q "^mocha$" && TEST_RUNNER="mocha"
  echo "$DEPS" | grep -q "^eslint$" && LINTER="eslint"
  echo "$DEPS" | grep -q "^prettier$" && FORMATTER="prettier"
  echo "$DEPS" | grep -q "^webpack$" && BUILD_TOOL="webpack"
  echo "$DEPS" | grep -q "^vite$" && BUILD_TOOL="vite"
  echo "$DEPS" | grep -q "^esbuild$" && BUILD_TOOL="esbuild"
  echo "$DEPS" | grep -q "^rollup$" && BUILD_TOOL="rollup"
fi

# Python
if [ -f "$PROJECT_DIR/pyproject.toml" ] || [ -f "$PROJECT_DIR/requirements.txt" ] || [ -f "$PROJECT_DIR/setup.py" ]; then
  LANGUAGES+=("python")
  [ -f "$PROJECT_DIR/pyproject.toml" ] && PROJECT_FILES+=("pyproject.toml")
  [ -f "$PROJECT_DIR/requirements.txt" ] && PROJECT_FILES+=("requirements.txt")
  [ -f "$PROJECT_DIR/setup.py" ] && PROJECT_FILES+=("setup.py")
  PACKAGE_MANAGER="${PACKAGE_MANAGER:-pip}"
  [ -f "$PROJECT_DIR/poetry.lock" ] && PACKAGE_MANAGER="poetry"
  [ -f "$PROJECT_DIR/Pipfile" ] && PACKAGE_MANAGER="pipenv"
  [ -f "$PROJECT_DIR/uv.lock" ] && PACKAGE_MANAGER="uv"
  if [ -f "$PROJECT_DIR/requirements.txt" ]; then
    grep -qi "django" "$PROJECT_DIR/requirements.txt" 2>/dev/null && FRAMEWORKS+=("django")
    grep -qi "flask" "$PROJECT_DIR/requirements.txt" 2>/dev/null && FRAMEWORKS+=("flask")
    grep -qi "fastapi" "$PROJECT_DIR/requirements.txt" 2>/dev/null && FRAMEWORKS+=("fastapi")
  fi
  if [ -f "$PROJECT_DIR/pyproject.toml" ]; then
    grep -qi "django" "$PROJECT_DIR/pyproject.toml" 2>/dev/null && FRAMEWORKS+=("django")
    grep -qi "flask" "$PROJECT_DIR/pyproject.toml" 2>/dev/null && FRAMEWORKS+=("flask")
    grep -qi "fastapi" "$PROJECT_DIR/pyproject.toml" 2>/dev/null && FRAMEWORKS+=("fastapi")
  fi
  TEST_RUNNER="${TEST_RUNNER:-pytest}"
  [ -z "$FORMATTER" ] && command -v black &>/dev/null && FORMATTER="black"
  [ -z "$FORMATTER" ] && command -v ruff &>/dev/null && FORMATTER="ruff"
  [ -z "$LINTER" ] && command -v ruff &>/dev/null && LINTER="ruff"
  [ -z "$LINTER" ] && command -v pylint &>/dev/null && LINTER="pylint"
fi

# Java
if [ -f "$PROJECT_DIR/pom.xml" ]; then
  LANGUAGES+=("java"); PROJECT_FILES+=("pom.xml")
  PACKAGE_MANAGER="${PACKAGE_MANAGER:-maven}"; BUILD_TOOL="${BUILD_TOOL:-maven}"; TEST_RUNNER="${TEST_RUNNER:-junit}"
  grep -qi "spring" "$PROJECT_DIR/pom.xml" 2>/dev/null && FRAMEWORKS+=("spring")
elif [ -f "$PROJECT_DIR/build.gradle" ] || [ -f "$PROJECT_DIR/build.gradle.kts" ]; then
  LANGUAGES+=("java")
  [ -f "$PROJECT_DIR/build.gradle" ] && PROJECT_FILES+=("build.gradle")
  [ -f "$PROJECT_DIR/build.gradle.kts" ] && PROJECT_FILES+=("build.gradle.kts")
  PACKAGE_MANAGER="${PACKAGE_MANAGER:-gradle}"; BUILD_TOOL="${BUILD_TOOL:-gradle}"; TEST_RUNNER="${TEST_RUNNER:-junit}"
fi

# Rust
if [ -f "$PROJECT_DIR/Cargo.toml" ]; then
  LANGUAGES+=("rust"); PROJECT_FILES+=("Cargo.toml")
  PACKAGE_MANAGER="${PACKAGE_MANAGER:-cargo}"; BUILD_TOOL="${BUILD_TOOL:-cargo}"; TEST_RUNNER="${TEST_RUNNER:-cargo-test}"
  FORMATTER="${FORMATTER:-rustfmt}"; LINTER="${LINTER:-clippy}"
fi

# Go
if [ -f "$PROJECT_DIR/go.mod" ]; then
  LANGUAGES+=("go"); PROJECT_FILES+=("go.mod")
  PACKAGE_MANAGER="${PACKAGE_MANAGER:-go}"; BUILD_TOOL="${BUILD_TOOL:-go}"; TEST_RUNNER="${TEST_RUNNER:-go-test}"
  FORMATTER="${FORMATTER:-gofmt}"; LINTER="${LINTER:-golangci-lint}"
fi

# .NET / C#
CSPROJ=$(find "$PROJECT_DIR" -maxdepth 2 -name "*.csproj" 2>/dev/null | head -1)
if [ -n "$CSPROJ" ]; then
  LANGUAGES+=("csharp"); PROJECT_FILES+=("$(basename "$CSPROJ")")
  PACKAGE_MANAGER="${PACKAGE_MANAGER:-nuget}"; BUILD_TOOL="${BUILD_TOOL:-dotnet}"; TEST_RUNNER="${TEST_RUNNER:-dotnet-test}"
fi

# Ruby
if [ -f "$PROJECT_DIR/Gemfile" ]; then
  LANGUAGES+=("ruby"); PROJECT_FILES+=("Gemfile")
  PACKAGE_MANAGER="${PACKAGE_MANAGER:-bundler}"; TEST_RUNNER="${TEST_RUNNER:-rspec}"; LINTER="${LINTER:-rubocop}"
  grep -qi "rails" "$PROJECT_DIR/Gemfile" 2>/dev/null && FRAMEWORKS+=("rails")
fi

# Salesforce
if [ -f "$PROJECT_DIR/sfdx-project.json" ]; then
  LANGUAGES+=("apex"); LANGUAGES+=("lwc"); PROJECT_FILES+=("sfdx-project.json")
  BUILD_TOOL="${BUILD_TOOL:-sf}"
fi

# Override from config files
[ -f "$PROJECT_DIR/.prettierrc" ] || [ -f "$PROJECT_DIR/.prettierrc.json" ] || [ -f "$PROJECT_DIR/prettier.config.js" ] && FORMATTER="prettier"
[ -f "$PROJECT_DIR/.eslintrc" ] || [ -f "$PROJECT_DIR/.eslintrc.json" ] || [ -f "$PROJECT_DIR/eslint.config.js" ] && LINTER="eslint"
[ -f "$PROJECT_DIR/.editorconfig" ] && [ -z "$FORMATTER" ] && FORMATTER="editorconfig"

# Default branch
DEFAULT_BRANCH=""
if git -C "$PROJECT_DIR" rev-parse --git-dir &>/dev/null 2>&1; then
  DEFAULT_BRANCH=$(git -C "$PROJECT_DIR" symbolic-ref refs/remotes/origin/HEAD 2>/dev/null | sed 's|refs/remotes/origin/||')
  [ -z "$DEFAULT_BRANCH" ] && DEFAULT_BRANCH=$(git -C "$PROJECT_DIR" branch -r 2>/dev/null | grep -oE 'origin/(main|master)' | head -1 | sed 's|origin/||')
  [ -z "$DEFAULT_BRANCH" ] && DEFAULT_BRANCH="main"
fi

to_json_array() {
  local arr=("$@")
  if [ ${#arr[@]} -eq 0 ]; then echo "[]"; return; fi
  local result="["; local first=true
  for item in "${arr[@]}"; do
    $first && first=false || result+=","
    result+="\"$item\""
  done
  echo "$result]"
}

cat <<EOF
{
  "languages": $(to_json_array "${LANGUAGES[@]}"),
  "frameworks": $(to_json_array "${FRAMEWORKS[@]}"),
  "packageManager": "${PACKAGE_MANAGER}",
  "testRunner": "${TEST_RUNNER}",
  "linter": "${LINTER}",
  "formatter": "${FORMATTER}",
  "buildTool": "${BUILD_TOOL}",
  "defaultBranch": "${DEFAULT_BRANCH}",
  "projectFiles": $(to_json_array "${PROJECT_FILES[@]}")
}
EOF
