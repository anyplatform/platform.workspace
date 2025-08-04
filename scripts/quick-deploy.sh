#!/bin/bash

# Quick deployment for specific file types

FILE_TYPE=$1

case $FILE_TYPE in
  mcp)
    ./scripts/deploy.sh -s all/.mcp.json -d .mcp.json -m "chore: update MCP config"
    ;;
  prettier)
    ./scripts/deploy.sh -s all/.prettierrc -d .prettierrc -m "chore: update prettier config"
    ;;
  eslint)
    ./scripts/deploy.sh -s all/eslint.config.js -d eslint.config.js -m "chore: update eslint config"
    ;;
  workflow)
    ./scripts/deploy.sh -s packages/.github/workflows/npm-publish.yml -d .github/workflows/npm-publish.yml \
      -e "platform.demo,platform.examples,platform.workspace" -m "ci: update npm workflow"
    ;;
  docs)
    ./scripts/deploy.sh --docs
    ;;
  *)
    echo "Usage: $0 {mcp|prettier|eslint|workflow|docs}"
    exit 1
    ;;
esac