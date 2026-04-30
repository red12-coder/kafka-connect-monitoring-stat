#!/bin/bash

# ============================================
# Node Exporter Startup Script
# Run on EACH node (manually or via SSH)
# ============================================

EXPORTER_DIR="node_exporter-1.6.1.linux-amd64"
TAR_FILE="node_exporter-1.6.1.linux-amd64.tar.gz"

# --------------------------------------------
# Step 1: Extract if not already extracted
# --------------------------------------------
if [ ! -d "$EXPORTER_DIR" ]; then
  echo "Extracting Node Exporter..."
  tar xzf "$TAR_FILE"
fi

# --------------------------------------------
# Step 2: Start Node Exporter
# --------------------------------------------
cd "$EXPORTER_DIR" || exit 1

echo "Starting Node Exporter..."
./node_exporter &

# --------------------------------------------
# Step 3: Verify metrics endpoint
# --------------------------------------------
sleep 2

echo "Verifying Node Exporter metrics..."
curl -s http://localhost:9100/metrics | grep -E \
"node_memory_MemTotal|node_filesystem_size"

echo "Node Exporter is running on port 9100"
