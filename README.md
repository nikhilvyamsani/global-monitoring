# Video Processing Monitoring Stack

A comprehensive monitoring solution for video processing clients with centralized metrics collection, database storage, and real-time visualization through Grafana dashboards.

## Architecture Overview

```
Client Systems → Central Server → Database Storage → Prometheus Metrics → Grafana Dashboards
     ↓               ↓                ↓                    ↓                    ↓
  client.py      compare.py      MySQL Tables        /metrics endpoint    Visual Analytics
```

## Core Components

### 1. Client Script (`client.py`)
- Collects system metrics (CPU, memory, disk usage)
- Queries local MySQL database for video processing statistics
- Sends combined metrics to central server
- Supports asset-specific metrics (linear, fixed, electrical)

### 2. Central Server (`compare.py`)
- Receives metrics from multiple clients
- Stores data in centralized MySQL database (8 tables)
- Validates client data against production database
- Exposes Prometheus-compatible metrics endpoint
- Provides sync status monitoring

### 3. Database Schema
**8 Tables for comprehensive tracking:**
- `created_on_metrics` - Overall metrics by creation date
- `video_date_metrics` - Overall metrics by video date
- `linear_created_on_metrics` - Linear asset metrics by creation date
- `linear_video_date_metrics` - Linear asset metrics by video date
- `fixed_created_on_metrics` - Fixed asset metrics by creation date
- `fixed_video_date_metrics` - Fixed asset metrics by video date
- `electrical_created_on_metrics` - Electrical asset metrics by creation date
- `electrical_video_date_metrics` - Electrical asset metrics by video date

### 4. Monitoring Stack
- **Prometheus**: Scrapes metrics from central server
- **Grafana**: Visualizes data with pre-configured dashboards
- **Docker**: Containerized deployment

## Key Features

### ✅ Centralized Metrics Collection
- Multiple clients report to single server
- Combined system + business metrics in one payload
- Automatic client registration with Prometheus

### ✅ Database Validation
- Compares client metrics with production database
- Generates sync status (in_sync/out_of_sync/error)
- Real-time validation alerts

### ✅ Multi-Asset Support
- Linear, Fixed, Electrical asset types
- Separate tracking for each asset category
- Asset-specific dashboards and metrics

### ✅ Date-Based Analytics
- Tracks by both creation date and video date
- Historical data retention
- Time-series analysis capabilities

### ✅ Auto-Configured Dashboards
- Client monitoring (system metrics)
- Video metrics (business metrics)
- Sync status overview
- No manual setup required

## Installation & Setup

### Prerequisites
- Docker & Docker Compose
- MySQL database access
- Network connectivity between clients and server

### Quick Start
```bash
# Clone repository
cd /path/to/dumponly

# Start monitoring stack
docker-compose up -d

# Access Grafana
http://localhost:3000 (admin/admin)

# Check Prometheus
http://localhost:9090
```

### Client Configuration
```python
# In client.py, configure:
SERVER_URL = "http://your-server:5001"
DB_CONFIG = {
    'host': 'your-mysql-host',
    'user': 'username',
    'password': 'password',
    'database': 'your_db'
}
```

## API Endpoints

### Central Server (`compare.py`)

| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/register` | POST | Register new client with Prometheus |
| `/metrics` | POST | Receive metrics from clients |
| `/metrics` | GET | Prometheus metrics endpoint |
| `/status` | GET | System status and active clients |
| `/clients` | GET | List registered clients |
| `/combined_metrics` | GET | List all stored metrics |

### Metrics Format
```json
{
  "client_id": "client-name-ip",
  "hostname": "client-name",
  "timestamp": "2025-01-08",
  "video_date": "2025-01-08",
  "current_date": "2025-01-08",
  "metric_type": "combined",
  "metrics": {
    "cpu_usage": 15.2,
    "memory_usage": 45.8,
    "videos_processed_created_on": 150,
    "videos_processed_video_date": 200,
    "linear_videos_processed_created_on": 50,
    // ... additional metrics
  }
}
```

## Grafana Dashboards

### 1. Client Monitoring Dashboard
- **System Metrics**: CPU, Memory, Disk usage
- **Database Connections**: MySQL connection count
- **Client Status**: Online/offline status
- **Sync Summary**: Database validation results

### 2. Video Metrics Dashboard
- **Processing Statistics**: Videos processed, errors, not processed
- **Asset Breakdown**: Linear, Fixed, Electrical metrics
- **Date Filtering**: By creation date and video date
- **Client Selection**: Filter by specific client

### 3. Sync Status Panel
- **Real-time Validation**: Client vs Production database
- **Status Indicators**: Green (in_sync), Red (out_of_sync), Yellow (error)
- **Detailed Comparison**: Shows exact count differences

## Database Client Mapping

```python
client_db_map = {
    'prs-tollways': ['prs_tollways', 198, 199],
    'mrrpl': ['prs_tollways', 272, 273],
    'kkrpl': ['prs_tollways', 280, 281],
    'pprpl': ['prs_tollways', 278, 279],
    'bprpl': ['prs_tollways', 276, 277],
    'skrpl': ['prs_tollways', 274, 275],
    'administrator': ['pstrpl', 262, 263]
}
# Format: 'client': ['database', site_id_1, site_id_2]
```

## Prometheus Metrics

### System Metrics
- `host_cpu_usage` - CPU utilization percentage
- `host_memory_usage` - Memory utilization percentage
- `host_disk_usage` - Disk utilization percentage
- `mysql_active_connections` - Active MySQL connections

### Business Metrics
- `videos_processed_created_on` - Videos processed by creation date
- `videos_processed_video_date` - Videos processed by video date
- `sync_status` - Database sync status (1=sync, 0=out_of_sync, -1=error)
- `{asset}_videos_processed_{date_type}` - Asset-specific metrics

## Troubleshooting

### Common Issues

**1. Client Registration Failed**
```bash
# Check server logs
docker logs monitoring-server

# Verify client connectivity
curl http://server:5001/clients
```

**2. Metrics Not Appearing**
```bash
# Check Prometheus targets
http://localhost:9090/targets

# Verify metrics endpoint
curl http://server:5001/metrics
```

**3. Database Connection Issues**
```bash
# Check database connectivity
mysql -h host -u user -p database

# Verify table structure
SHOW TABLES LIKE '%metrics%';
```

**4. Grafana Dashboard Issues**
```bash
# Check datasource configuration
# Grafana → Configuration → Data Sources

# Verify dashboard queries
# Dashboard → Panel → Query tab
```

### Log Locations
- **Server Logs**: `docker logs monitoring-server`
- **Grafana Logs**: `docker logs monitoring-grafana`
- **Prometheus Logs**: `docker logs monitoring-prometheus`

## File Structure

```
dumponly/
├── README.md                           # This documentation
├── client.py                          # Client metrics collector
├── server-docker/
│   ├── compare.py                     # Central monitoring server
│   ├── Dockerfile                     # Container build configuration
│   ├── start.sh                       # Container startup script
│   ├── grafana.ini                    # Grafana configuration
│   ├── docker-compose.yml             # Multi-container deployment
│   ├── requirements.txt               # Python dependencies
│   └── grafana-provisioning/
│       ├── datasources/
│       │   └── datasources.yml        # Auto-configure Prometheus & MySQL
│       └── dashboards/
│           ├── dashboards.yml         # Dashboard provider config
│           ├── client-monitoring.json # System monitoring dashboard
│           └── video-metrics.json     # Business metrics dashboard
```

## Security Considerations

⚠️ **Development Use Only**: This setup contains hardcoded credentials and is not production-ready.

**For Production:**
- Use environment variables for all credentials
- Implement proper authentication
- Enable HTTPS/TLS
- Set up proper firewall rules
- Use secrets management

## Contributing

1. Fork the repository
2. Create feature branch
3. Test changes thoroughly
4. Submit pull request with documentation updates

## License

This project is for internal monitoring use. See organization policies for usage guidelines.