# Kafka Connect Monitoring Dashboard

Real-time monitoring dashboard for Kafka Connect and Elasticsearch ingestion pipelines using Prometheus, JMX Exporter, and system metrics exporters.

## Overview

This project provides observability for distributed Kafka Connect deployments and Elasticsearch ingestion pipelines.

It monitors:

* Consumer lag
* Kafka incoming message rate
* Kafka throughput (MB/sec)
* Connector read rate
* JVM heap usage
* CPU utilization
* Memory usage
* Disk utilization
* Network traffic
* Rebalancing events
* Active task count

## Architecture

* 4 Kafka Brokers
* 4 Kafka Connect Workers
* 22 Elasticsearch Data Nodes
* 60 Kafka Partitions
* 30 Kafka Connect Tasks
* 3 GB/min ingestion rate

## Stack

* Apache Kafka
* Kafka Connect
* Prometheus
* JMX Exporter
* kafka_exporter
* node_exporter
* Elasticsearch
* Chart.js

## Project Structure

```bash
kafka-connect-monitoring-dashboard/
├── README.md
├── docs/
├── configs/
├── scripts/
└── dashboard/
```

## Features

* Real-time Prometheus metrics polling
* Consumer lag visualization
* Throughput and bandwidth tracking
* Node resource monitoring
* JVM metrics monitoring
* Rebalance detection and event logging
* Offline dashboard deployment support


## Dashboard Preview
<img width="1349" height="631" alt="Inked3" src="https://github.com/user-attachments/assets/c6e714fa-3775-4178-bed7-f0aeb3b7fea8" />
<img width="1348" height="631" alt="Inked1" src="https://github.com/user-attachments/assets/c91dbffe-d82b-4f77-998a-8552a65df328" />
<img width="1350" height="610" alt="2" src="https://github.com/user-attachments/assets/3d8bcac1-40e8-43f2-8bc7-54174b67b160" />




## Use Cases

* Kafka Connect production monitoring
* Elasticsearch ingestion monitoring
* Distributed pipeline troubleshooting
* Capacity planning and performance analysis

