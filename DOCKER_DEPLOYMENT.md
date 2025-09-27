# Docker Deployment Guide

This guide explains how to deploy the Research Paper Management System using Docker and Docker Compose.

## Prerequisites

- Docker (version 20.10 or higher)
- Docker Compose (version 2.0 or higher)

## Quick Start

1. **Clone the repository** (if not already done):
   ```bash
   git clone <repository-url>
   cd project
   ```

2. **Build and start all services**:
   ```bash
   docker-compose up --build
   ```

3. **Access the application**:
   - Frontend: http://localhost
   - Backend API: http://localhost:8080
   - MySQL: localhost:3306

## Services

### Frontend (React + Nginx)
- **Port**: 80
- **Container**: research-frontend
- **Features**: 
  - Serves the React application
  - Proxies API requests to backend
  - Handles client-side routing

### Backend (Spring Boot)
- **Port**: 8080
- **Container**: research-backend
- **Features**:
  - REST API endpoints
  - JWT authentication
  - Database integration
  - Health check endpoint

### Database (MySQL 8.0)
- **Port**: 3306
- **Container**: research-mysql
- **Database**: journals
- **Features**:
  - Persistent data storage
  - Automatic schema initialization
  - Super admin user creation

## Environment Variables

### Backend Environment Variables
- `SPRING_DATASOURCE_URL`: Database connection URL
- `SPRING_DATASOURCE_USERNAME`: Database username
- `SPRING_DATASOURCE_PASSWORD`: Database password
- `JWT_SECRET`: JWT signing secret

### Database Environment Variables
- `MYSQL_ROOT_PASSWORD`: Root password
- `MYSQL_DATABASE`: Database name
- `MYSQL_USER`: Application user
- `MYSQL_PASSWORD`: Application password

## Default Credentials

- **Super Admin**: manidharc@gmail.com / admin123
- **Database Root**: root / rootpassword
- **Database User**: researchuser / researchpass

## Docker Commands

### Build and Start
```bash
# Build and start all services
docker-compose up --build

# Start in background
docker-compose up -d --build

# Start specific service
docker-compose up backend
```

### Stop and Cleanup
```bash
# Stop all services
docker-compose down

# Stop and remove volumes
docker-compose down -v

# Remove all containers and images
docker-compose down --rmi all
```

### Logs and Debugging
```bash
# View logs
docker-compose logs

# View logs for specific service
docker-compose logs backend

# Follow logs in real-time
docker-compose logs -f backend
```

### Database Management
```bash
# Access MySQL shell
docker-compose exec mysql mysql -u root -p

# Backup database
docker-compose exec mysql mysqldump -u root -p journals > backup.sql

# Restore database
docker-compose exec -T mysql mysql -u root -p journals < backup.sql
```

## Production Deployment

### 1. Environment Configuration
Create a `.env` file with production values:
```env
MYSQL_ROOT_PASSWORD=your_secure_root_password
MYSQL_PASSWORD=your_secure_app_password
JWT_SECRET=your_very_long_and_secure_jwt_secret
```

### 2. Security Considerations
- Change all default passwords
- Use strong JWT secrets
- Configure proper firewall rules
- Enable SSL/TLS certificates
- Use secrets management for sensitive data

### 3. Scaling
```bash
# Scale backend service
docker-compose up --scale backend=3

# Use load balancer for multiple backend instances
```

### 4. Monitoring
- Add health checks
- Configure logging
- Set up monitoring tools (Prometheus, Grafana)
- Implement alerting

## Troubleshooting

### Common Issues

1. **Port conflicts**: Ensure ports 80, 8080, and 3306 are available
2. **Database connection**: Wait for MySQL to fully initialize
3. **Build failures**: Check Dockerfile syntax and dependencies
4. **Permission issues**: Ensure Docker has proper permissions

### Debug Commands
```bash
# Check container status
docker-compose ps

# Inspect container
docker-compose exec backend sh

# Check logs
docker-compose logs --tail=100 backend

# Restart service
docker-compose restart backend
```

### Health Checks
- Backend: http://localhost:8080/api/auth/health
- Frontend: http://localhost
- Database: `docker-compose exec mysql mysqladmin ping`

## File Structure
```
project/
├── docker-compose.yml
├── mysql-init/
│   └── 01-init.sql
├── backend/
│   ├── Dockerfile
│   └── .dockerignore
├── frontend/
│   ├── Dockerfile
│   ├── nginx.conf
│   └── .dockerignore
└── DOCKER_DEPLOYMENT.md
```

## Support

For issues or questions:
1. Check the logs: `docker-compose logs`
2. Verify all services are running: `docker-compose ps`
3. Check network connectivity between services
4. Review this documentation for common solutions


