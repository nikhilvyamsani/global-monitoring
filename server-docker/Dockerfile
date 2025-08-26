# Stage 1: Prometheus
FROM prom/prometheus:latest as prometheus

# Stage 2: Grafana
FROM grafana/grafana:latest as grafana

# Final Stage: Python + Monitoring Setup
FROM python:3.11-slim

# Install Prometheus binary and config
COPY --from=prometheus /bin/prometheus /usr/local/bin/prometheus
COPY --from=prometheus /etc/prometheus /etc/prometheus

# Install Grafana via package manager
RUN apt-get update && \
    apt-get install -y wget apt-transport-https software-properties-common && \
    wget -q -O /usr/share/keyrings/grafana.key https://apt.grafana.com/gpg.key && \
    echo "deb [signed-by=/usr/share/keyrings/grafana.key] https://apt.grafana.com stable main" | tee -a /etc/apt/sources.list.d/grafana.list && \
    apt-get update && \
    apt-get install -y grafana && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Setup app
WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt --verbose

COPY compare.py .
COPY central-prometheus.yml .
COPY start.sh .
COPY grafana.ini .
COPY grafana-provisioning/ /app/grafana-provisioning/

# Set permissions
RUN chmod +x start.sh

# Expose ports
EXPOSE 9090 3000 5001

# Start everything
CMD ["./start.sh"]
