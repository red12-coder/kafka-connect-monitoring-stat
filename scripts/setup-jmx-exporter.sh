#!/bin/bash

# ============================================
# Kafka Connect Monitoring Dashboard
# JMX Exporter Setup Script
# ============================================

# This script copies JMX configs and startup scripts
# to all Kafka broker and Kafka Connect nodes.

# --------------------------------------------
# Step 1: Define broker nodes
# --------------------------------------------
BROKER_NODES=(
  172.X.X.1
  172.X.X.2
  172.X.X.3
  172.X.X.4
)

# --------------------------------------------
# Step 2: Define connect worker nodes
# --------------------------------------------
CONNECT_NODES=(
  172.X.X.1
  172.X.X.2
  172.X.X.3
  172.X.X.4
)

# --------------------------------------------
# Step 3: Copy broker JMX config + startup file
# --------------------------------------------
echo "Copying broker JMX configs..."

for node in "${BROKER_NODES[@]}"; do
  scp /home/ubuntu/Downloads/kafka/jmx-exporter/kafka-broker.yml \
    ubuntu@$node:/home/ubuntu/Downloads/kafka/jmx-exporter/kafka-broker.yml

  scp /home/ubuntu/Downloads/kafka/bin/kafka-server-start.sh \
    ubuntu@$node:/home/ubuntu/Downloads/kafka/bin/kafka-server-start.sh
done

echo "Broker files copied successfully."

# --------------------------------------------
# Step 4: Copy connect JMX config + startup file
# --------------------------------------------
echo "Copying connect worker JMX configs..."

for node in "${CONNECT_NODES[@]}"; do
  scp /home/ubuntu/Downloads/kafka/jmx-exporter/kafka-connect.yml \
    ubuntu@$node:/home/ubuntu/Downloads/kafka/jmx-exporter/kafka-connect.yml

  scp /home/ubuntu/Downloads/kafka/bin/connect-distributed.sh \
    ubuntu@$node:/home/ubuntu/Downloads/kafka/bin/connect-distributed.sh
done

echo "Connect worker files copied successfully."

# --------------------------------------------
# Step 5: Done
# --------------------------------------------
echo "JMX exporter setup completed."
