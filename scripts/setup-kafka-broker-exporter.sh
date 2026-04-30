#!/bin/bash
# On monitoring node
tar xzf kafka_exporter-1.7.0.linux-amd64.tar.gz
cd kafka_exporter-1.7.0.linux-amd64
 
# Start pointing to all 4 brokers
./kafka_exporter \
  --kafka.server=172.X.X.1:9092 \
  --kafka.server=172.X.X.2:9092 \
  --kafka.server=172.X.X.3:9092 \
  --kafka.server=172.X.X.4:9092 \
  --web.listen-address=:9308 &
