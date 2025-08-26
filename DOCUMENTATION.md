# Complete Video Processing Monitoring Stack Documentation

## 📋 Overview

This is a comprehensive monitoring solution for video processing clients that provides centralized metrics collection, database storage, production database validation, and real-time visualization through Grafana dashboards.

## 🏗️ Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Client Apps   │───▶│  Central Server │───▶│   MySQL DB      │───▶│   Prometheus    │
│   (client.py)   │    │   (compare.py)  │    │  (8 tables)     │    │   (metrics)     │
└─────────────────┘    └─────────────────┘    └─────────────────┘    └─────────────────┘
                                                                                │
                                                                                ▼
                                                                    ┌─────────────────┐
                                                                    │     Grafana     │
                                                                    │  (dashboards)   │
                                                                    └─────────────────┘
```

## 📁 Project Structure

```
dumponly/
├── README.md                           # Main documentation
├── DOCUMENTATION.md                    # This comprehensive guide
├── docker-compose.yml                  # Main deployment configuration
├── build-and-push.sh                   # Multi-arch Docker build script
│
├── client-docker/                      # Client application
│   ├── client.py                       # Main client metrics collector
│   ├── Dockerfile                      # Client container build
│   ├── requirements.txt                # Python dependencies
│   └── .env                           # Environment variables
│
└── server-docker/                      # Server application
    ├── compare.py                      # Main server application
    ├── server.py                       # Alternative server (legacy)
    ├── Dockerfile                      # Server container build
    ├── docker-compose.yml              # Server-specific deployment
    ├── start.sh                        # Container startup script
    ├── requirements.txt                # Python dependencies
    ├── grafana.ini                     # Grafana configuration
    ├── central-prometheus.yml          # Prometheus configuration
    ├── site_data.csv                   # Site mapping data
    │
    └── grafana-provisioning/           # Auto-configuration
        ├── datasources/
        │   └── datasources.yml         # Prometheus & MySQL setup
        └── dashboards/
            ├── dashboards.yml          # Dashboard provider config
            ├── client-monitoring.json  # System metrics dashboard
            └── video-metrics.json      # Business metrics dashboard
```

## 🔧 Core Components

### 1. Client Application (`client-docker/client.py`)

**Purpose**: Collects and sends metrics from video processing clients

**Key Features**:
- **System Metrics**: CPU, memory, disk usage, MySQL connections
- **Database Queries**: Extracts video processing statistics from local MySQL
- **Combined Metrics**: Sends both created_on and video_date metrics in single request
- **Asset-Specific**: Tracks linear, fixed, electrical asset types separately
- **Scheduled Execution**: Runs every 4 hours with configurable schedule

**Database Queries**:
```sql
-- Generic metrics (no date filters)
SELECT COUNT(*) FROM video_uploads WHERE is_processed = 1 AND progress_value = 100

-- Created_on metrics (current date)
SELECT COUNT(*) FROM video_uploads WHERE ... AND DATE(created_on) = CURDATE()

-- Video_date metrics (specific video date)
SELECT COUNT(*) FROM video_uploads WHERE ... AND DATE(STR_TO_DATE(LEFT(file_name, 8), '%Y%m%d')) = ?

-- Asset-specific queries
SELECT COUNT(*) FROM video_uploads WHERE ... AND asset_type = 'linear:other-linears'
```

**Environment Variables**:
```bash
DB_HOST=192.168.2.34
DB_USER=root
DB_PASSWORD=password
DB_NAME=take_leap
DB_PORT=3306
CENTRAL_HOST=https://monitoring.takeleap.in
```

### 2. Central Server (`server-docker/compare.py`)

**Purpose**: Receives metrics, stores in database, validates against production, exposes Prometheus endpoint

**Key Features**:
- **Metrics Reception**: `/metrics` POST endpoint receives client data
- **Database Storage**: Stores in 8 MySQL tables (created_on + video_date + assets)
- **Production Validation**: Compares client metrics with production database
- **Prometheus Export**: `/metrics` GET endpoint exposes metrics for scraping
- **Client Registration**: `/register` endpoint for Prometheus configuration
- **Sync Status**: Real-time validation with numeric status codes

**Database Tables**:
1. `created_on_metrics` - Overall metrics by creation date
2. `video_date_metrics` - Overall metrics by video date
3. `linear_created_on_metrics` - Linear asset by creation date
4. `linear_video_date_metrics` - Linear asset by video date
5. `fixed_created_on_metrics` - Fixed asset by creation date
6. `fixed_video_date_metrics` - Fixed asset by video date
7. `electrical_created_on_metrics` - Electrical asset by creation date
8. `electrical_video_date_metrics` - Electrical asset by video date

**API Endpoints**:
```
POST /metrics          - Receive metrics from clients
GET  /metrics          - Prometheus metrics endpoint
POST /register         - Register client with Prometheus
GET  /status           - System status
GET  /clients          - List registered clients
GET  /combined_metrics - List all stored metrics
```

### 3. Production Database Validation

**Client-Database Mapping**:
```python
client_db_map = {
    'prs': ['prs_tollways', 198, 199],
    'mrrpl': ['prs_tollways', 272, 273],
    'kkrpl': ['prs_tollways', 280, 281],
    'pprpl': ['prs_tollways', 278, 279],
    'bprpl': ['prs_tollways', 276, 277],
    'skrpl': ['prs_tollways', 274, 275],
    'sjepl': ['Maple_Highways', 178, 179],
    'vaan': ['Maple_Highways', 252, 253],
    'vaan_2': ['Maple_Highways', 254, 255],
    'vaan_3': ['Maple_Highways', 268, 269],
    'administrator': ['pstrpl', 262, 263]
}
# Format: 'client': ['database', site_id_1, site_id_2]
```

**Validation Process**:
1. Extract client metrics (m1=created_on, m2=video_date)
2. Query production database for same date/site_ids
3. Compare counts and generate sync status
4. Return numeric status: 1=in_sync, 0=out_of_sync, -1=error

### 4. Monitoring Stack

**Prometheus Configuration**:
- Scrapes metrics from central server `/metrics` endpoint
- Auto-configured via `central-prometheus.yml`
- Supports client registration and dynamic target updates

**Grafana Dashboards**:
- **Client Monitoring**: System metrics, sync status, client health
- **Video Metrics**: Business metrics, asset breakdowns, date filtering
- **Auto-provisioned**: No manual setup required

## 🚀 Deployment

### Quick Start
```bash
# Clone repository
git clone <repository>
cd dumponly

# Deploy with Docker Compose
docker-compose up -d

# Access services
# Grafana: http://localhost:3000 (admin/admin)
# Prometheus: http://localhost:9090
# Server API: http://localhost:5001
```

### Multi-Architecture Build
```bash
# Build and push to Docker Hub
./build-and-push.sh

# This creates images for:
# - linux/amd64 (Intel/AMD)
# - linux/arm64 (ARM 64-bit)
# - linux/arm/v7 (ARM 32-bit)
```

### Client Deployment
```bash
# Pull and run client
docker run -d \
  --name metrics-client \
  --restart unless-stopped \
  -e DB_HOST=192.168.2.34 \
  -e DB_USER=root \
  -e DB_PASSWORD=password \
  -e DB_NAME=take_leap \
  -e CENTRAL_HOST=https://monitoring.takeleap.in \
  nikhilvyamsani/metrics-client:latest
```

## 📊 Metrics Flow

### 1. Client Collection Process
```
1. Client wakes up (scheduled every 4 hours)
2. Collects system metrics (CPU, memory, disk)
3. Connects to local MySQL database
4. Queries for distinct video dates from today's files
5. For each video date:
   - Collects generic metrics (no date filter)
   - Collects created_on metrics (current date)
   - Collects video_date metrics (specific video date)
   - Collects asset-specific variations
6. Sends combined payload to central server
7. Server stores in 8 database tables
8. Server validates against production database
9. Metrics exposed via Prometheus endpoint
10. Grafana visualizes the data
```

### 2. Data Payload Structure
```json
{
  "client_id": "hostname-ip",
  "hostname": "hostname",
  "timestamp": "2025-01-08",
  "video_date": "2025-01-08",
  "current_date": "2025-01-08",
  "metric_type": "combined",
  "metrics": {
    "cpu_usage": 15.2,
    "memory_usage": 45.8,
    "mysql_connections": 3,
    "videos_processed": 1000,
    "videos_processed_created_on": 150,
    "videos_processed_video_date": 200,
    "linear_videos_processed_created_on": 50,
    "linear_videos_processed_video_date": 75,
    "fixed_videos_processed_created_on": 30,
    "fixed_videos_processed_video_date": 40,
    "electrical_videos_processed_created_on": 70,
    "electrical_videos_processed_video_date": 85
  }
}
```

### 3. Prometheus Metrics Format
```
# System metrics
host_cpu_usage{client_id="client-ip",hostname="client"} 15.2
host_memory_usage{client_id="client-ip",hostname="client"} 45.8

# Business metrics
videos_processed_created_on{client_id="client-ip",hostname="client"} 150
videos_processed_video_date{client_id="client-ip",hostname="client"} 200

# Sync status
sync_status{client_id="client-ip",hostname="client"} 1
sync_summary_info{client_id="client-ip",summary_text="in_sync client:client-ip created_on:150 video_date:200"} 1

# Asset-specific metrics
linear_videos_processed_created_on{client_id="client-ip",asset_type="linear"} 50
```

## 🎯 Key Features

### ✅ Centralized Collection
- Multiple clients report to single server
- Combined system + business metrics in one request
- Automatic client registration with Prometheus

### ✅ Database Validation
- Real-time comparison with production database
- Sync status indicators (in_sync/out_of_sync/error)
- Detailed count comparisons in summaries

### ✅ Multi-Asset Support
- Linear, Fixed, Electrical asset types
- Separate tracking for each category
- Asset-specific dashboards and filtering

### ✅ Date-Based Analytics
- Created_on metrics (when files were created)
- Video_date metrics (when videos were recorded)
- Historical data retention and analysis

### ✅ Auto-Configuration
- Grafana datasources auto-configured
- Dashboards pre-loaded and ready
- No manual setup required

## 🔍 Troubleshooting

### Common Issues

**1. Client Can't Connect to Server**
```bash
# Check server status
curl http://server:5001/status

# Check client logs
docker logs metrics-client

# Verify network connectivity
ping server-hostname
```

**2. Database Connection Failed**
```bash
# Test MySQL connectivity
mysql -h 192.168.2.34 -u root -p take_leap

# Check client environment variables
docker exec metrics-client env | grep DB_

# Verify database permissions
SHOW GRANTS FOR 'root'@'%';
```

**3. Metrics Not Appearing in Prometheus**
```bash
# Check Prometheus targets
http://localhost:9090/targets

# Verify metrics endpoint
curl http://server:5001/metrics

# Check server logs
docker logs monitoring-server
```

**4. Grafana Dashboard Issues**
```bash
# Check datasource configuration
# Grafana → Configuration → Data Sources

# Verify dashboard queries
# Dashboard → Panel → Query tab

# Check Grafana logs
docker logs monitoring-server | grep grafana
```

### Log Analysis

**Client Logs**:
```bash
# View client execution
docker logs -f metrics-client

# Look for key indicators:
# ✅ Database connection successful
# ✅ Combined metrics sent successfully
# ❌ Failed to connect to database
# ❌ Timeout error sending metrics
```

**Server Logs**:
```bash
# View server activity
docker logs -f monitoring-server

# Look for key indicators:
# ✅ Received COMBINED metrics request
# ✅ All COMBINED metrics stored successfully
# ❌ Database operation failed
# ❌ Error receiving combined metrics
```

## 🔒 Security Considerations

⚠️ **Current State**: Development configuration with hardcoded credentials

**For Production Deployment**:
- Use environment variables for all credentials
- Implement proper authentication (OAuth, LDAP)
- Enable HTTPS/TLS encryption
- Set up proper firewall rules
- Use secrets management (Vault, K8s secrets)
- Regular security audits and updates

## 📈 Performance Considerations

**Client Performance**:
- Scheduled execution (every 4 hours) to minimize resource usage
- Connection pooling for database queries
- Timeout handling for network requests
- Graceful error handling and retries

**Server Performance**:
- In-memory metrics storage with TTL (4 hours)
- Database connection pooling
- Efficient SQL queries with proper indexing
- Prometheus metrics caching

**Database Optimization**:
- Proper indexing on date and client_id columns
- Regular cleanup of old metrics data
- Connection pooling and timeout configuration

## 🔄 Maintenance

### Regular Tasks
- Monitor disk space for Prometheus and Grafana data
- Review and rotate logs regularly
- Update Docker images for security patches
- Backup Grafana dashboards and configurations
- Monitor database performance and optimize queries

### Scaling Considerations
- Add load balancer for multiple server instances
- Implement database sharding for large deployments
- Use external Prometheus and Grafana instances
- Consider message queues for high-volume metrics

## 📝 Development

### Adding New Metrics
1. Update client.py to collect new metrics
2. Modify server.py to handle new fields
3. Update database schema if needed
4. Add new Prometheus metrics in export_metrics()
5. Update Grafana dashboards

### Adding New Clients
1. Add client mapping to client_db_map
2. Configure database access credentials
3. Deploy client with proper environment variables
4. Verify metrics collection and validation

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/new-feature`)
3. Test changes thoroughly
4. Update documentation
5. Submit pull request with detailed description

## 📄 License

This project is for internal monitoring use. See organization policies for usage guidelines.

---

**Last Updated**: January 2025  
**Version**: 2.0  
**Maintainer**: Development Team