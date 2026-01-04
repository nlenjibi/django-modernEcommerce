# 🚀 Docker Deployment Guide

Complete guide for deploying the Django E-Commerce backend using Docker.

---

## 📋 Prerequisites

- Docker Engine 20.10+
- Docker Compose 2.0+
- Git
- 4GB RAM minimum (8GB recommended)
- 20GB disk space

---

## 🏗️ Architecture

```
┌─────────────────┐
│   Nginx         │  (Optional Reverse Proxy)
│   Port 80/443   │
└────────┬────────┘
         │
┌────────▼────────┐
│   Django Web    │  (Gunicorn)
│   Port 8000     │
└────┬────────┬───┘
     │        │
┌────▼────┐ ┌▼──────────┐
│PostgreSQL│ │   Redis   │
│Port 5432│ │  Port 6379│
└─────────┘ └───────────┘
     │            │
┌────▼────────────▼───┐
│  Celery Worker      │
│  Celery Beat        │
└─────────────────────┘
```

---

## 🚀 Quick Start

### 1. Clone and Configure

```bash
# Clone repository
git clone <your-repo-url>
cd backend

# Copy environment file
cp .env.example .env

# Edit .env with your actual values
nano .env
```

### 2. Build and Run

```bash
# Build images
docker-compose build

# Start all services
docker-compose up -d

# View logs
docker-compose logs -f
```

### 3. Initialize Database

```bash
# Run migrations
docker-compose exec web python manage.py migrate

# Create superuser
docker-compose exec web python manage.py createsuperuser

# Load initial data (optional)
docker-compose exec web python manage.py loaddata fixtures/initial_data.json
```

### 4. Access Application

- **API**: http://localhost:8000/
- **Admin**: http://localhost:8000/admin/
- **Swagger UI**: http://localhost:8000/api/docs/
- **ReDoc**: http://localhost:8000/api/redoc/
- **OpenAPI Schema**: http://localhost:8000/api/schema/

---

## 🔧 Configuration

### Environment Variables

Edit `.env` file with these critical settings:

#### Django Core

```bash
DEBUG=False
SECRET_KEY=<generate-strong-secret-key>
ALLOWED_HOSTS=yourdomain.com,www.yourdomain.com
DJANGO_SETTINGS_MODULE=config.settings.production
```

#### Database

```bash
POSTGRES_DB=ecommerce_db
POSTGRES_USER=postgres
POSTGRES_PASSWORD=<strong-password>
DATABASE_URL=postgresql://postgres:<password>@db:5432/ecommerce_db
```

#### Redis

```bash
REDIS_PASSWORD=<strong-password>
REDIS_URL=redis://:<password>@cache:6379/1
```

#### Payment Gateways

```bash
# Stripe
STRIPE_SECRET_KEY=sk_live_...
STRIPE_PUBLISHABLE_KEY=pk_live_...
STRIPE_WEBHOOK_SECRET=whsec_...

# Paystack
PAYSTACK_SECRET_KEY=sk_live_...
PAYSTACK_PUBLIC_KEY=pk_live_...

# Flutterwave
FLUTTERWAVE_SECRET_KEY=FLWSECK-...
FLUTTERWAVE_PUBLIC_KEY=FLWPUBK-...
```

---

## 🛠️ Common Commands

### Service Management

```bash
# Start all services
docker-compose up -d

# Stop all services
docker-compose down

# Restart specific service
docker-compose restart web

# View logs
docker-compose logs -f web
docker-compose logs --tail=100 celery_worker

# View running containers
docker-compose ps
```

### Django Management

```bash
# Run migrations
docker-compose exec web python manage.py migrate

# Create superuser
docker-compose exec web python manage.py createsuperuser

# Collect static files
docker-compose exec web python manage.py collectstatic --noinput

# Django shell
docker-compose exec web python manage.py shell

# Generate OpenAPI schema
docker-compose exec web python manage.py spectacular --file schema.yaml
```

### Database Operations

```bash
# Access PostgreSQL shell
docker-compose exec db psql -U postgres -d ecommerce_db

# Backup database
docker-compose exec db pg_dump -U postgres ecommerce_db > backup.sql

# Restore database
docker-compose exec -T db psql -U postgres ecommerce_db < backup.sql

# View database logs
docker-compose logs db
```

### Redis Operations

```bash
# Access Redis CLI
docker-compose exec cache redis-cli -a <your-redis-password>

# Clear all cache
docker-compose exec cache redis-cli -a <password> FLUSHALL

# Monitor Redis commands
docker-compose exec cache redis-cli -a <password> MONITOR
```

### Celery Operations

```bash
# View Celery worker logs
docker-compose logs -f celery_worker

# Restart Celery worker
docker-compose restart celery_worker

# Inspect active tasks
docker-compose exec celery_worker celery -A config inspect active

# Purge all tasks
docker-compose exec celery_worker celery -A config purge
```

---

## 🔄 Updates and Maintenance

### Update Application Code

```bash
# Pull latest changes
git pull origin main

# Rebuild containers
docker-compose build web

# Restart services with new code
docker-compose up -d --force-recreate web celery_worker

# Run migrations
docker-compose exec web python manage.py migrate

# Collect static files
docker-compose exec web python manage.py collectstatic --noinput
```

### Update Dependencies

```bash
# Update requirements.txt
# Then rebuild
docker-compose build --no-cache web

# Restart services
docker-compose up -d
```

---

## 📊 Monitoring

### Health Checks

```bash
# Check service health
docker-compose ps

# Check web health
curl http://localhost:8000/admin/login/

# Check database connection
docker-compose exec web python manage.py check --database default

# Check Redis connection
docker-compose exec cache redis-cli -a <password> ping
```

### Resource Usage

```bash
# View resource usage
docker stats

# View disk usage
docker system df

# Clean up unused resources
docker system prune -a --volumes
```

---

## 🐛 Troubleshooting

### Web Service Won't Start

```bash
# Check logs
docker-compose logs web

# Common issues:
# 1. Database not ready - wait a few seconds and retry
# 2. Port 8000 in use - change WEB_PORT in .env
# 3. Missing migrations - run migrate command
```

### Database Connection Errors

```bash
# Verify database is running
docker-compose ps db

# Check database logs
docker-compose logs db

# Test connection
docker-compose exec web python manage.py dbshell
```

### Redis Connection Issues

```bash
# Verify Redis is running
docker-compose ps cache

# Test Redis connection
docker-compose exec cache redis-cli -a <password> ping

# Should return: PONG
```

### Static Files Not Loading

```bash
# Collect static files again
docker-compose exec web python manage.py collectstatic --noinput --clear

# Restart web service
docker-compose restart web
```

### Celery Tasks Not Running

```bash
# Check worker is running
docker-compose ps celery_worker

# View worker logs
docker-compose logs celery_worker

# Restart worker
docker-compose restart celery_worker
```

---

## 🔒 Security Checklist

- [ ] Change all default passwords in `.env`
- [ ] Set `DEBUG=False` in production
- [ ] Use strong `SECRET_KEY` (50+ characters)
- [ ] Configure `ALLOWED_HOSTS` properly
- [ ] Enable HTTPS (SSL certificates)
- [ ] Set secure session cookies
- [ ] Enable CSRF protection
- [ ] Configure CORS properly
- [ ] Use environment variables for secrets
- [ ] Regular security updates
- [ ] Enable firewall rules
- [ ] Use non-root user in containers ✅ (already configured)
- [ ] Limit container resources
- [ ] Regular backups

---

## 📦 Backup Strategy

### Automated Database Backup

```bash
# Create backup script
cat > backup.sh << 'EOF'
#!/bin/bash
DATE=$(date +%Y%m%d_%H%M%S)
docker-compose exec -T db pg_dump -U postgres ecommerce_db > backups/db_backup_$DATE.sql
find backups/ -name "db_backup_*.sql" -mtime +7 -delete
EOF

chmod +x backup.sh

# Add to cron (daily at 2 AM)
crontab -e
0 2 * * * /path/to/backup.sh
```

### Manual Backup

```bash
# Backup database
docker-compose exec db pg_dump -U postgres ecommerce_db > backup_$(date +%Y%m%d).sql

# Backup media files
tar -czf media_backup_$(date +%Y%m%d).tar.gz media/

# Backup .env file
cp .env .env.backup
```

---

## 🚀 Production Deployment

### With Nginx (Recommended)

1. Uncomment Nginx service in `docker-compose.yml`
2. Configure SSL certificates in `nginx/ssl/`
3. Update `nginx/conf.d/default.conf` with your domain
4. Start services:

```bash
docker-compose up -d
```

### With Cloud Providers

#### AWS ECS/Fargate

- Use RDS for PostgreSQL
- Use ElastiCache for Redis
- Use ECS for containers
- Use ALB for load balancing

#### Google Cloud Run

- Use Cloud SQL for PostgreSQL
- Use Memorystore for Redis
- Deploy as Cloud Run service

#### Azure Container Instances

- Use Azure Database for PostgreSQL
- Use Azure Cache for Redis
- Deploy as Container Instance

---

## 📚 Additional Resources

- [Django Documentation](https://docs.djangoproject.com/)
- [Docker Documentation](https://docs.docker.com/)
- [DRF Spectacular](https://drf-spectacular.readthedocs.io/)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [Redis Documentation](https://redis.io/documentation)
- [Nginx Documentation](https://nginx.org/en/docs/)

---

## 📞 Support

For issues or questions:

1. Check logs: `docker-compose logs`
2. Review this documentation
3. Check GitHub issues
4. Contact support team

---

**Last Updated**: January 4, 2026
