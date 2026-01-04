# ✅ Deployment Checklist

Use this checklist to ensure your Django E-Commerce backend is properly configured and deployed.

---

## 📋 Pre-Deployment Checklist

### 1. Configuration Files

- [ ] **requirements.txt** - Includes drf-spectacular
- [ ] **Dockerfile** - Multi-stage, non-root user
- [ ] **docker-compose.yml** - All services configured
- [ ] **.dockerignore** - Excludes unnecessary files
- [ ] **.env.example** - Template exists
- [ ] **.env** - Created from example with actual values
- [ ] **nginx/nginx.conf** - Configured
- [ ] **nginx/conf.d/default.conf** - Configured

### 2. Environment Variables (.env)

#### Django Core

- [ ] `DEBUG=False` (production)
- [ ] `SECRET_KEY` - Strong 50+ character string
- [ ] `DJANGO_SETTINGS_MODULE=config.settings.production`
- [ ] `ALLOWED_HOSTS` - Your domain(s)

#### Database

- [ ] `POSTGRES_DB` - Database name
- [ ] `POSTGRES_USER` - Database user
- [ ] `POSTGRES_PASSWORD` - Strong password (not 'changeme')
- [ ] `DATABASE_URL` - Connection string

#### Redis

- [ ] `REDIS_PASSWORD` - Strong password (not 'changeme')
- [ ] `REDIS_URL` - Connection string with password

#### Celery

- [ ] `CELERY_BROKER_URL` - Redis URL with password
- [ ] `CELERY_RESULT_BACKEND` - Redis URL with password

#### Payment Gateways (if using)

- [ ] `STRIPE_SECRET_KEY` - Production key
- [ ] `STRIPE_PUBLISHABLE_KEY` - Production key
- [ ] `STRIPE_WEBHOOK_SECRET` - Webhook secret
- [ ] `PAYSTACK_SECRET_KEY` - Production key
- [ ] `PAYSTACK_PUBLIC_KEY` - Production key
- [ ] `FLUTTERWAVE_SECRET_KEY` - Production key
- [ ] `FLUTTERWAVE_PUBLIC_KEY` - Production key

#### Email

- [ ] `EMAIL_HOST` - SMTP server
- [ ] `EMAIL_PORT` - Usually 587
- [ ] `EMAIL_HOST_USER` - Email address
- [ ] `EMAIL_HOST_PASSWORD` - Email password/app password
- [ ] `DEFAULT_FROM_EMAIL` - From address

#### Security

- [ ] `CORS_ALLOWED_ORIGINS` - Comma-separated frontend URLs
- [ ] `SECURE_SSL_REDIRECT=True` (if using HTTPS)
- [ ] `SESSION_COOKIE_SECURE=True` (if using HTTPS)
- [ ] `CSRF_COOKIE_SECURE=True` (if using HTTPS)

### 3. Settings Verification

#### In config/settings/base.py

- [ ] `drf_spectacular` in INSTALLED_APPS
- [ ] `DEFAULT_SCHEMA_CLASS` set in REST_FRAMEWORK
- [ ] `SPECTACULAR_SETTINGS` configured
- [ ] Redis cache configured

#### In config/urls.py

- [ ] `/api/docs/` - Swagger UI endpoint
- [ ] `/api/redoc/` - ReDoc endpoint
- [ ] `/api/schema/` - OpenAPI schema endpoint

---

## 🚀 Deployment Steps

### Step 1: Pre-Flight Checks

```bash
# Verify Docker is installed
docker --version
docker-compose --version

# Verify .env exists and is configured
cat .env | grep -E "SECRET_KEY|POSTGRES_PASSWORD|REDIS_PASSWORD"
```

### Step 2: Build Images

```bash
# Build Docker images
docker-compose build

# Verify images built successfully
docker images | grep ecommerce
```

### Step 3: Start Services

```bash
# Start all services in detached mode
docker-compose up -d

# Check service status
docker-compose ps

# All services should show "Up" and "healthy"
```

### Step 4: Initialize Database

```bash
# Wait 30 seconds for services to stabilize
sleep 30

# Run database migrations
docker-compose exec web python manage.py migrate

# Verify migrations completed
# Should see "Running migrations:" followed by "Applying..." messages
```

### Step 5: Create Superuser

```bash
# Create admin account
docker-compose exec web python manage.py createsuperuser

# Follow prompts to enter:
# - Email
# - Username
# - Password (minimum 8 characters)
```

### Step 6: Collect Static Files

```bash
# Collect static files
docker-compose exec web python manage.py collectstatic --noinput

# Verify collection
# Should see "X static files copied to '/app/staticfiles'"
```

### Step 7: Generate OpenAPI Schema

```bash
# Generate YAML schema
docker-compose exec web python manage.py spectacular --file swagger.yaml

# Generate JSON schema
docker-compose exec web python manage.py spectacular --format openapi-json --file swagger.json

# Verify files created
ls -lh swagger.yaml swagger.json
```

---

## 🧪 Post-Deployment Testing

### 1. Service Health Checks

```bash
# Check all services are healthy
docker-compose ps

# Expected output: All services show "Up (healthy)"
```

### 2. Web Service

```bash
# Test web service responds
curl -I http://localhost:8000/admin/login/

# Expected: HTTP/1.1 200 OK
```

### 3. Database Connection

```bash
# Test database connection
docker-compose exec web python manage.py check --database default

# Expected: "System check identified no issues"
```

### 4. Redis Connection

```bash
# Test Redis connection
docker-compose exec cache redis-cli -a <your-redis-password> ping

# Expected: PONG
```

### 5. Cache System

```bash
# Test cache
docker-compose exec web python manage.py shell -c "
from django.core.cache import cache
cache.set('test', 'value', 60)
print('Cache test:', 'PASSED' if cache.get('test') == 'value' else 'FAILED')
"

# Expected: Cache test: PASSED
```

### 6. API Endpoints

```bash
# Test API root
curl http://localhost:8000/api/

# Test Swagger UI (should return HTML)
curl http://localhost:8000/api/docs/

# Test admin panel (should return HTML)
curl http://localhost:8000/admin/
```

### 7. Swagger Documentation

- [ ] Open browser to http://localhost:8000/api/docs/
- [ ] Verify Swagger UI loads
- [ ] Check all endpoint groups visible (Products, Auth, Cart, etc.)
- [ ] Try "Authorize" button (should show JWT input)
- [ ] Expand an endpoint and verify documentation

### 8. Authentication Flow

```bash
# Register user
curl -X POST http://localhost:8000/api/auth/register/ \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "username": "testuser",
    "password": "TestPass123!",
    "password_confirm": "TestPass123!"
  }'

# Login
curl -X POST http://localhost:8000/api/auth/login/ \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "TestPass123!"
  }'

# Should receive access and refresh tokens
```

### 9. Celery Workers

```bash
# Check Celery worker logs
docker-compose logs celery_worker | tail -20

# Should see: "celery@<hostname> ready"

# Check Celery beat logs
docker-compose logs celery_beat | tail -20

# Should see: "beat: Starting..."
```

---

## 📊 Monitoring & Logs

### View Real-Time Logs

```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f web
docker-compose logs -f celery_worker
docker-compose logs -f db
docker-compose logs -f cache

# Last N lines
docker-compose logs --tail=100 web
```

### Check Resource Usage

```bash
# Container resource usage
docker stats

# Disk usage
docker system df
```

### Check Service Health

```bash
# Health status of all services
docker-compose ps

# Detailed inspect of specific container
docker inspect ecommerce_web | grep -A 10 Health
```

---

## 🔒 Security Verification

### SSL/TLS (Production)

- [ ] SSL certificates installed in `nginx/ssl/`
- [ ] Nginx configured for HTTPS
- [ ] HTTP → HTTPS redirect enabled
- [ ] HSTS headers enabled

### Application Security

- [ ] `DEBUG=False` in production
- [ ] Strong `SECRET_KEY` (50+ characters)
- [ ] `ALLOWED_HOSTS` restricted to actual domains
- [ ] `CORS_ALLOWED_ORIGINS` restricted to frontend domains
- [ ] Database password changed from default
- [ ] Redis password changed from default
- [ ] Payment gateway keys are production keys (not test)

### Docker Security

- [ ] Non-root user in containers (appuser) ✅
- [ ] `.env` file not in git (in .gitignore)
- [ ] Sensitive files excluded in .dockerignore
- [ ] Health checks configured
- [ ] Resource limits set (optional)

---

## 🔄 Maintenance Tasks

### Regular Tasks (Weekly)

```bash
# Check logs for errors
docker-compose logs --since 7d | grep -i error

# Monitor resource usage
docker stats --no-stream

# Check disk space
df -h
docker system df
```

### Regular Tasks (Monthly)

```bash
# Update Docker images
docker-compose pull

# Rebuild with latest dependencies
docker-compose build --no-cache

# Clean up unused resources
docker system prune -a
```

### Database Backups (Daily Recommended)

```bash
# Backup database
docker-compose exec db pg_dump -U postgres ecommerce_db > backups/db_$(date +%Y%m%d).sql

# Verify backup
ls -lh backups/

# Test restore (to test database)
docker-compose exec -T db psql -U postgres test_db < backups/db_20260104.sql
```

---

## 🐛 Troubleshooting

### Service Won't Start

```bash
# Check logs
docker-compose logs <service-name>

# Common issues:
# - Port already in use: Change port in .env
# - Permission issues: Check file permissions
# - Missing .env: Copy from .env.example
```

### Database Connection Failed

```bash
# Check if PostgreSQL is running
docker-compose ps db

# Check database logs
docker-compose logs db

# Test connection
docker-compose exec db psql -U postgres -d ecommerce_db -c "SELECT 1;"
```

### Redis Connection Failed

```bash
# Check if Redis is running
docker-compose ps cache

# Check Redis logs
docker-compose logs cache

# Test connection
docker-compose exec cache redis-cli -a <password> ping
```

### Static Files Not Loading

```bash
# Recollect static files
docker-compose exec web python manage.py collectstatic --noinput --clear

# Restart web service
docker-compose restart web
```

### Swagger UI Not Loading

```bash
# Check if drf-spectacular is installed
docker-compose exec web pip list | grep spectacular

# Verify URLs are configured
docker-compose exec web python manage.py show_urls | grep docs

# Check logs for errors
docker-compose logs web | grep -i error
```

---

## ✅ Final Verification

Before considering deployment complete, verify:

- [ ] All services show "healthy" status
- [ ] Swagger UI accessible and showing all endpoints
- [ ] Admin panel accessible
- [ ] Can login and get JWT tokens
- [ ] Database migrations completed
- [ ] Static files collected
- [ ] Cache is working
- [ ] Celery workers are running
- [ ] All documentation endpoints accessible
- [ ] OpenAPI schema files generated
- [ ] Logs show no critical errors
- [ ] All environment variables configured
- [ ] Security settings enabled for production
- [ ] Backups configured (if production)

---

## 📚 Quick Reference

### Service URLs

```
API Root:       http://localhost:8000/api/
Swagger UI:     http://localhost:8000/api/docs/
ReDoc:          http://localhost:8000/api/redoc/
OpenAPI Schema: http://localhost:8000/api/schema/
Admin Panel:    http://localhost:8000/admin/
```

### Common Commands

```bash
# Start
docker-compose up -d

# Stop
docker-compose down

# Logs
docker-compose logs -f

# Restart
docker-compose restart web

# Shell
docker-compose exec web python manage.py shell

# Database shell
docker-compose exec db psql -U postgres -d ecommerce_db
```

---

## 🎉 Success!

If all items are checked, your Django E-Commerce backend is successfully deployed with:

✅ Complete OpenAPI/Swagger documentation  
✅ Production-ready Docker setup  
✅ PostgreSQL + Redis  
✅ Celery background tasks  
✅ Health monitoring  
✅ Comprehensive logging  
✅ Security best practices

**Your API is ready to serve production traffic!** 🚀

---

**Last Updated**: January 4, 2026
