#!/bin/bash

echo "=== DEVOPS TOOLCHAIN CHECK ==="
echo ""

# Ensure VS Code CLI is discoverable if installed in custom directory
if ! command -v code >/dev/null 2>&1; then
  if [ -x "/e/Down app thì ném vào đây/Microsoft VS Code/bin/code" ]; then
    export PATH="$PATH:/e/Down app thì ném vào đây/Microsoft VS Code/bin"
  fi
fi

printf "%-10s " "VS Code:"
if command -v code >/dev/null 2>&1; then
  code --version 2>/dev/null | head -1
else
  echo "❌ Not installed"
fi

printf "%-10s " "Git:"
if command -v git >/dev/null 2>&1; then
  git --version 2>/dev/null
else
  echo "❌ Not installed"
fi

printf "%-10s " "Docker:"
if command -v docker >/dev/null 2>&1; then
  docker --version 2>/dev/null
else
  echo "❌ Not installed"
fi

printf "%-10s " "Node.js:"
if command -v node >/dev/null 2>&1; then
  node --version 2>/dev/null
else
  echo "⚠️  Optional"
fi

echo ""
echo "Toolchain ready for DevOps!"
