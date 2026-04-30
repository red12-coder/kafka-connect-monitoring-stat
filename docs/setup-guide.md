
Kafka Connect
Monitoring Dashboard
Setup & Operations Guide
4 Kafka Brokers  |  4 Connect Workers  |  22 ES Data Nodes
3 GB/min Ingestion  |  60 Partitions  |  30 Tasks


1. Overview
This document describes the full setup of the Kafka Connect real-time monitoring dashboard, including all required tools, configuration files, Prometheus queries, and step-by-step deployment instructions for an offline environment.

1.1 Architecture
Kafka Broker / Connect Worker Nodes (x4)
  ├── JMX Exporter :7071  →  Broker metrics (incoming rate, bytes)
  └── JMX Exporter :7072  →  Connect metrics (read rate, heap, CPU, bandwidth)

kafka_exporter          :9308  →  Consumer group lag (real Kafka offset lag)
node_exporter           :9100  →  RAM, Disk, CPU, Network per node

Prometheus              :9090  →  Scrapes all above every 5 seconds
kafka-dashboard-v6.html        →  Fetches from Prometheus API every 5 seconds

1.2 Metrics Collected

Metric
Source
Port
Consumer lag (unread msgs)
kafka_exporter
9308
Incoming rate (msg/sec)
JMX Exporter — Broker
7071
Incoming bytes (MB/sec)
JMX Exporter — Broker
7071
Read rate (msg/sec → ES)
JMX Exporter — Connect
7072
Connector bandwidth in
JMX Exporter — Connect
7072
Connector bandwidth out
node_exporter
9100
JVM Heap used/max
JMX Exporter — Connect
7072
CPU load
node_exporter
9100
Total RAM
node_exporter
9100
Disk used
node_exporter
9100
Disk I/O
node_exporter
9100
Network in/out
node_exporter
9100
Rebalance frequency
JMX Exporter — Connect
7072
Active task count
JMX Exporter — Connect
7072

2. Prerequisites
2.1 Files to Download (on Internet Machine)

File
URL
jmx_prometheus_javaagent-0.19.0.jar
repo1.maven.org/maven2/io/prometheus/jmx/...
prometheus-2.45.0.linux-amd64.tar.gz
github.com/prometheus/prometheus/releases
kafka_exporter-1.7.0.linux-amd64.tar.gz
github.com/danielqsj/kafka_exporter/releases
node_exporter-1.6.1.linux-amd64.tar.gz
github.com/prometheus/node_exporter/releases
chart.umd.js
cdnjs.cloudflare.com/ajax/libs/Chart.js/4.4.1/chart.umd.js
kafka-dashboard.html
Generated separately

2.2 Copy Files to Offline Nodes
# Copy JMX exporter JAR to all 6 broker/connect nodes
for node in 172.X.X.1 172.X.X.2 172.X.X.3 172.X.X.4 172.X.X.5 172.X.X.6; do
  scp jmx_prometheus_javaagent-0.19.0.jar \
    ubuntu@$node:/home/ubuntu/Downloads/kafka/jmx-exporter/jmx_prometheus_javaagent.jar
done

# Copy monitoring tools to monitoring node
scp prometheus-2.45.0.linux-amd64.tar.gz     ubuntu@172.X.X.MON:/home/ubuntu/
scp kafka_exporter-1.7.0.linux-amd64.tar.gz  ubuntu@172.X.X.MON:/home/ubuntu/
scp node_exporter-1.6.1.linux-amd64.tar.gz   ubuntu@172.X.X.MON:/home/ubuntu/
scp chart.umd.js                              ubuntu@172.X.X.MON:/home/ubuntu/dashboard/
scp kafka-dashboard-v6.html                   ubuntu@172.X.X.MON:/home/ubuntu/dashboard/

3. JMX Exporter 
 Verify JMX Endpoints
# Verify broker JMX on each node
curl http://172.X.X.1:7071/metrics | grep kafka_broker_messages_in_per_sec

# Verify connect JMX on each node
curl http://172.X.X.1:7072/metrics | grep kafka_connect_bytes_consumed_rate

4. kafka_exporter 
kafka_exporter reads real consumer group lag directly from Kafka brokers and exposes it for Prometheus.

Verify
curl http://localhost:9308/metrics | grep kafka_consumergroup_lag

# Expected output:
# kafka_consumergroup_lag{consumergroup="connect-es-sink-new",partition="0",topic="new"} 14250
# kafka_consumergroup_lag{consumergroup="connect-es-sink-new",partition="1",topic="new"} 13800

5. node_exporter Setup
node_exporter exposes system-level metrics: RAM, Disk, CPU, Network, and Disk I/O for each node.

5.1 Install on All 4Connect Nodes
# Extract on each node
tar xzf node_exporter-1.6.1.linux-amd64.tar.gz
cd node_exporter-1.6.1.linux-amd64

# Start on each node
./node_exporter &

# Verify
curl http://localhost:9100/metrics | grep -E "node_memory_MemTotal|node_filesystem_size"

5.2 Copy and Start on All Nodes
# Copy binary to all 4 connect nodes
for node in 172.X.X.1 172.X.X.2 172.X.X.3 172.X.X.4; do
  scp node_exporter-1.6.1.linux-amd64.tar.gz ubuntu@$node:/home/ubuntu/
  ssh ubuntu@$node 'cd /home/ubuntu && \
    tar xzf node_exporter-1.6.1.linux-amd64.tar.gz && \
    cd node_exporter-1.6.1.linux-amd64 && \
    ./node_exporter &'
done

6. Prometheus
Verify Key Metrics
PROM="http://172.X.X.MON:9090/api/v1/query"

# 1. Consumer lag
curl -s "$PROM?query=sum(kafka_consumergroup_lag)" | python3 -m json.tool | grep value

# 2. Incoming rate
curl -s "$PROM?query=sum(kafka_broker_messages_in_per_sec)" | python3 -m json.tool | grep value

# 3. Incoming MB/s
curl -s "$PROM?query=sum(kafka_broker_bytes_in_per_sec)" | python3 -m json.tool | grep value

# 4. Bandwidth in (connect)
curl -s "$PROM?query=sum(kafka_connect_bytes_consumed_rate)" | python3 -m json.tool | grep value

# 5. Heap used
curl -s "$PROM?query=sum(jvm_heap_used_bytes)" | python3 -m json.tool | grep value

# 6. Node RAM
curl -s "$PROM?query=node_memory_MemTotal_bytes" | python3 -m json.tool | grep value

7. Dashboard Deployment
7.1 File Structure
/home/ubuntu/dashboard/
  ├── kafka-dashboard-v6.html   ← main dashboard file
  └── chart.umd.js              ← Chart.js library (offline copy)

7.2 Serve Dashboard
cd /home/ubuntu/dashboard
python3 -m http.server 8888 &

# Open in browser
http://172.X.X.MON:8888/kafka-dashboard-v6.html

7.3 Dashboard Configuration
Fill in these fields in the dashboard before clicking Connect:

Field
Value
Prometheus URL
http://172.X.X.MON:9090
Topic
new  (your Kafka topic name)
Group
connect-es-sink-new  (your consumer group)
Connector
es-sink-new  (your connector name)

7.4 Dashboard Sections

Section
What It Shows
Kafka Topic
Consumer lag, incoming rate, incoming MB/s, read rate
Connector
Active tasks, rebalancing status, rebalances/30m, bandwidth in/out, CPU
Node Resources (per node)
RAM, heap, CPU, disk, network in/out, disk I/O per node
Consumer lag chart
Lag trend over time
Incoming vs Read rate
Blue=incoming, Green=read — should overlap when healthy
Connector bandwidth
MB/sec in from Kafka vs out to ES
Rebalance events
Bar chart — each bar is a rebalance event
Rebalance event log
Timestamped log of every rebalance start and end

8. Restart Procedures
8.1 Rolling Restart — Connect Workers
Always restart one node at a time. Never restart all at once.
# On each connect node — one at a time
kill $(jps | grep ConnectDistributed | cut -d' ' -f1)
sleep 10
bin/connect-distributed.sh config/connect-distributed.properties &
sleep 20

# Verify running
jps | grep ConnectDistributed

# Verify heap
jps -lvm | grep ConnectDistributed | grep -oP '\-Xm[sx][^ ]+'

# Wait 2 minutes before restarting next node

8.2 Rolling Restart — Kafka Brokers
# On each broker node — one at a time
kill $(jps | grep -w Kafka | cut -d' ' -f1)
sleep 15

# Verify stopped
jps | grep -w Kafka

# Start
bin/kafka-server-start.sh config/server.properties &
sleep 30

# Verify JMX running
curl http://localhost:7071/metrics | grep kafka_broker_messages_in_per_sec

# Wait 2-3 minutes before restarting next node

9. Troubleshooting
9.1 Common Issues

Problem
Cause
Fix
Lag shows 0 or N/A
kafka_exporter not running
Start kafka_exporter on monitoring node
Incoming rate missing
Broker JMX not running on a node
Add KAFKA_OPTS to kafka-server-start.sh, restart broker
Bandwidth in missing
bytes-consumed-rate rule missing
Add rule to kafka-connect.yml, restart connect
Charts not showing
chart.umd.js not in same folder
Copy chart.umd.js to same folder as HTML
Connection refused on target
Service not running on that node
SSH to node, check jps, restart service
Prometheus target DOWN
Port not open or service crashed
Check ufw, restart service, check logs
Tasks all FAILED
ES socket timeout
Increase read.timeout.ms to 60000 in connector config
Worker timeout on start
SSL misconfigured
Remove security.protocol=SSL if brokers are plaintext

9.2 Diagnostic Commands
# Check all services running
jps                                          # Kafka, Connect
curl http://localhost:9308/metrics | head    # kafka_exporter
curl http://localhost:9100/metrics | head    # node_exporter
curl http://localhost:9090/targets           # Prometheus targets

# Check consumer lag
kafka-consumer-groups.sh --bootstrap-server 172.X.X.1:9092 \
  --describe --group connect-es-sink-new | \
  awk 'NR>1 {sum+=$6} END {print "Total Lag: " sum}'

# Check connector status
curl http://172.X.X.1:8084/connectors/es-sink-new/status | python3 -m json.tool

# Check connect logs for errors
grep -i 'error\|exception\|failed' \
  /home/ubuntu/Downloads/kafka/logs/connect.log | tail -30

# Check heap usage
jstat -gcutil $(jps | grep ConnectDistributed | cut -d' ' -f1) 5000

10. Ports Reference

Port
Service
Purpose
9092
Kafka Broker
Producer/Consumer connections
8084
Kafka Connect
REST API for connector management
7071
JMX Exporter — Broker
Broker metrics for Prometheus
7072
JMX Exporter — Connect
Connect metrics for Prometheus
9308
kafka_exporter
Consumer lag metrics
9100
node_exporter
Node RAM, Disk, CPU, Network
9090
Prometheus
Metrics storage and query API
8888
Dashboard HTTP server
Serve kafka-dashboard.html


