#!/bin/bash
set -e
mkdir -p grafana/datasources grafana/dashboards

cat > docker-compose.yml <<'Y'
services:
  node-exporter:
    image: prom/node-exporter:v1.8.1
  prometheus:
    image: prom/prometheus:v2.53.0
    ports: ["9090:9090"]
    volumes:
      - ./prometheus.yml:/etc/prometheus/prometheus.yml
      - ./alerts.yml:/etc/prometheus/alerts.yml
  grafana:
    image: grafana/grafana:11.1.0
    ports: ["3000:3000"]
    environment:
      GF_AUTH_ANONYMOUS_ENABLED: "true"
      GF_AUTH_ANONYMOUS_ORG_ROLE: Viewer
    volumes:
      - ./grafana:/etc/grafana/provisioning
Y

cat > prometheus.yml <<'Y'
global:
  scrape_interval: 5s
  evaluation_interval: 5s
rule_files: [alerts.yml]
scrape_configs:
  - job_name: node
    static_configs:
      - targets: ['node-exporter:9100']
Y

cat > alerts.yml <<'Y'
groups:
  - name: cpu
    rules:
      - alert: HighCPU
        expr: 100 - avg(rate(node_cpu_seconds_total{mode="idle"}[1m])) * 100 > 70
        for: 1m
        annotations:
          summary: CPU above 70% for 1 minute
Y

cat > grafana/datasources/ds.yml <<'Y'
apiVersion: 1
datasources:
  - name: Prometheus
    uid: prom
    type: prometheus
    url: http://prometheus:9090
    isDefault: true
Y

cat > grafana/dashboards/provider.yml <<'Y'
apiVersion: 1
providers:
  - name: default
    type: file
    options:
      path: /etc/grafana/provisioning/dashboards
Y

python3 - <<'P'
import json
q=[("CPU usage %",'100 - avg(rate(node_cpu_seconds_total{mode="idle"}[1m])) * 100'),
   ("Memory used %",'100 * (1 - node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)'),
   ("Disk written (bytes/s)",'sum(rate(node_disk_written_bytes_total[1m]))'),
   ("Load average (1 min)",'node_load1')]
panels=[{"id":i+1,"title":t,"type":"timeseries","gridPos":{"x":(i%2)*12,"y":(i//2)*8,"w":12,"h":8},
 "datasource":{"type":"prometheus","uid":"prom"},"targets":[{"refId":"A","expr":e}]} for i,(t,e) in enumerate(q)]
json.dump({"title":"Cloud Monitoring Dashboard","uid":"monitor","refresh":"5s","time":{"from":"now-15m","to":"now"},"panels":panels},
 open("grafana/dashboards/monitor.json","w"),indent=2)
P

docker compose up -d
echo "Open Web Preview on port 3000"
