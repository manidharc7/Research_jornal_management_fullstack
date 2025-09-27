# Single Container Deployment Guide

This guide explains how to deploy the Research Paper Management System as a single container that includes the frontend, backend, and MySQL database.

## Overview

The single container approach packages all three components (React frontend, Spring Boot backend, and MySQL database) into one Docker container using Ubuntu as the base image and Supervisor to manage multiple processes.

## Prerequisites

- Docker (version 20.10 or higher)
- Docker Compose (version 2.0 or higher)

## Quick Start

### Option 1: Using Docker Compose (Recommended)

1. **Build and start the single container**:
   ```bash
   docker-compose -f docker-compose.single.yml up --build
   ```

2. **Start in background**:
   ```bash
   docker-compose -f docker-compose.single.yml up -d --build
   ```

3. **Access the application**:
   - Frontend: http://localhost
   - Backend API: http://localhost:8080
   - MySQL: localhost:3306

### Option 2: Using Docker directly

1. **Build the image**:
   ```bash
   docker build -f Dockerfile.single -t research-app .
   ```

2. **Run the container**:
   ```bash
   docker run -d \
     --name research-single \
     -p 80:80 \
     -p 8080:8080 \
     -p 3306:3306 \
     -v mysql_data:/var/lib/mysql \
     research-app
   ```

## Container Architecture

### Services Running Inside Container

1. **MySQL Database**
   - Port: 3306 (internal and external)
   - Database: journals
   - User: researchuser / researchpass
   - Root: root / rootpassword

2. **Spring Boot Backend**
   - Port: 8080 (internal and external)
   - JWT authentication
   - REST API endpoints
   - Connected to MySQL

3. **Nginx Web Server**
   - Port: 80 (internal and external)
   - Serves React frontend
   - Proxies API requests to backend

4. **Supervisor**
   - Manages all three services
   - Handles service restarts
   - Centralized logging

### Process Management

Supervisor manages all services with the following configuration:

```ini
[program:mysql]
command=/usr/bin/mysqld_safe
autostart=true
autorestart=true

[program:backend]
command=java -jar /app/backend/target/research-paper-management-0.0.1-SNAPSHOT.jar
autostart=true
autorestart=true

[program:nginx]
command=/usr/sbin/nginx -g "daemon off;"
autostart=true
autorestart=true
```

## Default Credentials

- **Super Admin**: manidharc@gmail.com / admin123
- **MySQL Root**: root / rootpassword
- **MySQL User**: researchuser / researchpass

## Docker Commands

### Build and Run
```bash
# Build image
docker build -f Dockerfile.single -t research-app .

# Run container
docker run -d --name research-single -p 80:80 -p 8080:8080 -p 3306:3306 research-app

# Run with volumes
docker run -d \
  --name research-single \
  -p 80:80 -p 8080:8080 -p 3306:3306 \
  -v mysql_data:/var/lib/mysql \
  -v app_logs:/var/log/supervisor \
  research-app
```

### Management
```bash
# View logs
docker logs research-single

# Follow logs
docker logs -f research-single

# Access container shell
docker exec -it research-single bash

# Stop container
docker stop research-single

# Remove container
docker rm research-single

# Remove image
docker rmi research-app
```

### Using Docker Compose
```bash
# Start services
docker-compose -f docker-compose.single.yml up -d

# View logs
docker-compose -f docker-compose.single.yml logs -f

# Stop services
docker-compose -f docker-compose.single.yml down

# Rebuild and start
docker-compose -f docker-compose.single.yml up --build -d
```

## Monitoring and Debugging

### Check Service Status
```bash
# Access container
docker exec -it research-single bash

# Check supervisor status
supervisorctl status

# Check individual services
supervisorctl status mysql
supervisorctl status backend
supervisorctl status nginx

# Restart a service
supervisorctl restart backend
```

### View Logs
```bash
# All logs
docker logs research-single

# Supervisor logs
docker exec -it research-single tail -f /var/log/supervisor/supervisord.log

# MySQL logs
docker exec -it research-single tail -f /var/log/supervisor/mysql.log

# Backend logs
docker exec -it research-single tail -f /var/log/supervisor/backend.log

# Nginx logs
docker exec -it research-single tail -f /var/log/supervisor/nginx.log
```

### Database Access
```bash
# Access MySQL shell
docker exec -it research-single mysql -u root -p

# Access with application user
docker exec -it research-single mysql -u researchuser -p journals

# Backup database
docker exec research-single mysqldump -u root -p journals > backup.sql

# Restore database
docker exec -i research-single mysql -u root -p journals < backup.sql
```

## Health Checks

The container includes a health check that verifies the frontend is accessible:

```yaml
healthcheck:
  test: ["CMD", "curl", "-f", "http://localhost:80"]
  interval: 30s
  timeout: 10s
  retries: 5
  start_period: 90s
```

## Volumes

### Persistent Data
- `mysql_data`: MySQL database files
- `app_logs`: Application logs

### Volume Management
```bash
# List volumes
docker volume ls

# Inspect volume
docker volume inspect research-single-container_mysql_data

# Remove volume
docker volume rm research-single-container_mysql_data
```

## Troubleshooting

### Common Issues

1. **Container won't start**
   ```bash
   # Check logs
   docker logs research-single
   
   # Check if ports are available
   netstat -tulpn | grep :80
   netstat -tulpn | grep :8080
   netstat -tulpn | grep :3306
   ```

2. **MySQL connection issues**
   ```bash
   # Check MySQL status
   docker exec -it research-single supervisorctl status mysql
   
   # Check MySQL logs
   docker exec -it research-single tail -f /var/log/supervisor/mysql.log
   ```

3. **Backend not starting**
   ```bash
   # Check backend logs
   docker exec -it research-single tail -f /var/log/supervisor/backend.log
   
   # Check if JAR file exists
   docker exec -it research-single ls -la /app/backend/target/
   ```

4. **Frontend not accessible**
   ```bash
   # Check nginx status
   docker exec -it research-single supervisorctl status nginx
   
   # Check nginx logs
   docker exec -it research-single tail -f /var/log/supervisor/nginx.log
   ```

### Performance Optimization

1. **Resource Limits**
   ```bash
   docker run -d \
     --name research-single \
     --memory="2g" \
     --cpus="2" \
     -p 80:80 -p 8080:8080 -p 3306:3306 \
     research-app
   ```

2. **MySQL Configuration**
   ```bash
   # Access container and edit MySQL config
   docker exec -it research-single bash
   nano /etc/mysql/mysql.conf.d/mysqld.cnf
   ```

## Production Considerations

### Security
- Change all default passwords
- Use strong JWT secrets
- Configure firewall rules
- Enable SSL/TLS

### Monitoring
- Set up log aggregation
- Monitor resource usage
- Configure alerting
- Regular backups

### Scaling
- Consider microservices architecture for production
- Use external database for high availability
- Implement load balancing
- Set up container orchestration (Kubernetes)

## File Structure
```
project/
├── Dockerfile.single
├── docker-compose.single.yml
├── mysql-init/
│   └── 01-init.sql
├── backend/
│   └── src/
├── frontend/
│   ├── src/
│   └── nginx.conf
└── SINGLE_CONTAINER_DEPLOYMENT.md
```

## Support

For issues or questions:
1. Check container logs: `docker logs research-single`
2. Check service status: `docker exec -it research-single supervisorctl status`
3. Verify all ports are accessible
4. Review this documentation for common solutions


