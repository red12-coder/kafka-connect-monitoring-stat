#!/bin/bash

# ============================================
# Prometheus Startup Script
# Monitoring Node Setup
# ============================================

PROM_DIR="prometheus-2.45.0.linux-amd64"
TAR_FILE="prometheus-2.45.0.linux-amd64.tar.gz"

# --------------------------------------------
# Step 1: Extract Prometheus if not exists
# --------------------------------------------
if [ ! -d "$PROM_DIR" ]; then
  echo "Extracting Prometheus..."
  tar xzf "$TAR_FILE"
fi

# --------------------------------------------
# Step 2: Move into directory
# --------------------------------------------
cd "$PROM_DIR" || exit 1

# --------------------------------------------
# Step 3: Start Prometheus
# --------------------------------------------
echo "Starting Prometheus..."

./prometheus \
  --config.file=prometheus.yml \
  --storage.tsdb.retention.time=7d &

# --------------------------------------------
# Step 4: Wait for startup
# --------------------------------------------
sleep 5

# --------------------------------------------
# Step 5: Verify Prometheus is running
# --------------------------------------------
echo "Checking Prometheus targets health..."

curl -s http://localhost:9090/api/v1/targets | \
  python3 -m json.tool | grep health

echo "Prometheus started on port 9090"
