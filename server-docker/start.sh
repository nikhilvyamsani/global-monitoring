#!/bin/bash

echo "🚀 Starting Centralized Monitoring Server..."

# Create necessary directories
mkdir -p /app/prometheus-data /app/grafana-data

# Start Prometheus in background
echo "📊 Starting Prometheus..."
prometheus \
    --config.file=/app/central-prometheus.yml \
    --storage.tsdb.path=/app/prometheus-data \
    --web.console.libraries=/usr/share/prometheus/console_libraries \
    --web.console.templates=/usr/share/prometheus/consoles \
    --web.enable-lifecycle \
    --web.listen-address=0.0.0.0:9090 &

# Wait for Prometheus to start
sleep 5

# Configure Grafana
echo "📈 Configuring Grafana..."
# Create Grafana directories
mkdir -p /app/grafana-data/logs /app/grafana-data/plugins /app/grafana-data/sessions

# Ensure provisioning directories exist
mkdir -p /etc/grafana/provisioning/datasources
mkdir -p /etc/grafana/provisioning/dashboards

# Clear default provisioning files to avoid conflicts
rm -f /etc/grafana/provisioning/datasources/*
rm -f /etc/grafana/provisioning/dashboards/*

# Copy our custom provisioning files
cp /app/grafana-provisioning/datasources/datasources.yml /etc/grafana/provisioning/datasources/
cp /app/grafana-provisioning/dashboards/dashboards.yml /etc/grafana/provisioning/dashboards/
cp /app/grafana-provisioning/dashboards/*.json /etc/grafana/provisioning/dashboards/ 2>/dev/null || true

# Verify files were copied
echo "📋 Provisioning files copied:"
ls -la /etc/grafana/provisioning/datasources/
ls -la /etc/grafana/provisioning/dashboards/

# Start Grafana in background
echo "📈 Starting Grafana..."
grafana-server \
    --homepath=/usr/share/grafana \
    --config=/app/grafana.ini &

echo "📈 Grafana starting in background..."

# Wait for Grafana to start
sleep 10

# Start Flask registration server
echo "🔧 Starting Registration Server..."
cd /app
python3 compare.py



#sudo docker run -d   --name metrics-client   --restart unless-stopped   --network host   -e CENTRAL_HOST=https://monitoring.takeleap.in   -e DB_HOST=localhost   -e DB_USER=root   -e DB_PASSWORD=password   -e DB_NAME=take_leap   -e DB_PORT=3306   nikhilvyamsani/metrics-client:latest

