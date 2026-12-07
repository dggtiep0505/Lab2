#!/bin/bash
set -euo pipefail

# DevOps Lab 2 - Automation Script (CALMS: Automation)
# Tự động thiết lập môi trường & cấu trúc dự án chuẩn cho thành viên mới trong < 2 phút

PROJECT_DIR="${1:-./my-devops-app}"
START_TIME=$(date +%s)

echo "=========================================="
echo "  DEVOPS AUTO-SETUP ENVIRONMENT SCRIPT"
echo "=========================================="
echo ""

# 1. Kiểm tra toolchain cần thiết
echo "[1/5] Checking required DevOps tools..."
if ! command -v code >/dev/null 2>&1; then
  if [ -x "/e/Down app thì ném vào đây/Microsoft VS Code/bin/code" ]; then
    export PATH="$PATH:/e/Down app thì ném vào đây/Microsoft VS Code/bin"
  fi
fi

for cmd in git node npm docker; do
  if command -v "$cmd" >/dev/null 2>&1; then
    printf "  [OK]   %-8s -> %s\n" "$cmd" "$("$cmd" --version | head -1)"
  else
    printf "  [MISS] %-8s -> Please install %s\n" "$cmd" "$cmd"
    exit 1
  fi
done

if command -v code >/dev/null 2>&1; then
  printf "  [OK]   %-8s -> %s\n" "code" "$(code --version | head -1)"
else
  printf "  [WARN] %-8s -> VS Code CLI not in PATH (optional)\n" "code"
fi
echo ""

# 2. Tạo cấu trúc thư mục dự án chuẩn
echo "[2/5] Creating standardized project structure at '$PROJECT_DIR'..."
mkdir -p "$PROJECT_DIR"/{src,tests,docs,config,scripts}

# 3. Tạo các file cấu hình và mã nguồn mẫu
echo "[3/5] Generating starter files and configs..."
cat << 'EOF' > "$PROJECT_DIR/.gitignore"
node_modules/
.env
*.log
dist/
coverage/
EOF

cat << 'EOF' > "$PROJECT_DIR/.env.example"
PORT=3000
NODE_ENV=development
APP_NAME=my-devops-app
EOF

cat << 'EOF' > "$PROJECT_DIR/config/app.config.json"
{
  "port": 3000,
  "environment": "development",
  "logLevel": "info"
}
EOF

cat << 'EOF' > "$PROJECT_DIR/src/index.js"
const http = require('http');
const config = require('../config/app.config.json');

const PORT = process.env.PORT || config.port || 3000;

const server = http.createServer((req, res) => {
  res.writeHead(200, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify({
    status: 'ok',
    app: 'my-devops-app',
    node: process.version,
    timestamp: new Date().toISOString()
  }));
});

if (require.main === module) {
  server.listen(PORT, () => {
    console.log(`Server listening on port ${PORT}`);
  });
}

module.exports = server;
EOF

cat << 'EOF' > "$PROJECT_DIR/tests/health.test.js"
const assert = require('assert');
const server = require('../src/index');

assert.strictEqual(typeof server.listen, 'function', 'Server should export an HTTP server');
console.log('Health check test passed!');
EOF

cat << 'EOF' > "$PROJECT_DIR/docs/README.md"
# Project Documentation

Dự án được khởi tạo tự động bằng `setup-dev-env.sh` (DevOps Lab 2 - Automation).

## Quick Start
1. `npm test`
2. `npm start`
EOF

cat << 'EOF' > "$PROJECT_DIR/package.json"
{
  "name": "my-devops-app",
  "version": "1.0.0",
  "description": "Auto-scaffolded project from DevOps Lab 2 setup script",
  "main": "src/index.js",
  "scripts": {
    "start": "node src/index.js",
    "test": "node tests/health.test.js"
  }
}
EOF

# 4. Khởi tạo Git repository nếu chưa có
echo "[4/5] Initializing Git repository..."
if [ ! -d "$PROJECT_DIR/.git" ]; then
  git -C "$PROJECT_DIR" init -q
  echo "  -> Git initialized in $PROJECT_DIR"
else
  echo "  -> Git repository already exists"
fi

# 5. Kiểm tra chạy thử nghiệm (smoke test)
echo "[5/5] Running verification test..."
(cd "$PROJECT_DIR" && npm test)

END_TIME=$(date +%s)
ELAPSED=$((END_TIME - START_TIME))

echo ""
echo "=========================================="
echo "  SETUP COMPLETED IN ${ELAPSED}s!"
echo "  Project tree:"
echo "=========================================="
find "$PROJECT_DIR" -maxdepth 2 -not -path '*/.git*' | sort
