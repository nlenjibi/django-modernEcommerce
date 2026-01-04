# 🚀 Django E-Commerce Backend - Production Setup

Complete production-ready Django REST API with OpenAPI documentation and Docker deployment.

---

## ✨ Features

### 🏗️ Core Features

- ✅ Django REST Framework with JWT authentication
- ✅ OpenAPI 3.0 / Swagger documentation (drf-spectacular)
- ✅ Multi-gateway payment processing (Stripe, Paystack, Flutterwave, MoMo)
- ✅ Redis caching for optimal performance
- ✅ Celery for background tasks
- ✅ PostgreSQL database
- ✅ Product catalog with multi-image URLs
- ✅ Shopping cart & wishlist
- ✅ Order management & tracking
- ✅ Reviews & ratings system
- ✅ Analytics & reporting
- ✅ Customer support ticketing

### 🐳 Docker Features

- ✅ Multi-stage Dockerfile for optimized builds
- ✅ Docker Compose with all services
- ✅ PostgreSQL + Redis included
- ✅ Nginx reverse proxy configuration
- ✅ Health checks for all services
- ✅ Non-root user for security
- ✅ Production-ready configuration

### 📚 Documentation

- ✅ Interactive Swagger UI at `/api/docs/`
- ✅ ReDoc UI at `/api/redoc/`
- ✅ OpenAPI 3.0 schema at `/api/schema/`
- ✅ Comprehensive API examples
- ✅ Deployment guides
- ✅ Troubleshooting documentation

---

## 🎯 Quick Start

### Prerequisites

- Docker Engine 20.10+
- Docker Compose 2.0+
- Git
- 4GB RAM (8GB recommended)

### 1. Clone and Setup

```bash
# Clone repository
git clone <your-repo-url>
cd backend

# Copy environment variables
cp .env.example .env

# Edit .env with your values
nano .env
```

### 2. Start Services

```bash
# Build and start all services
docker-compose up -d

# View logs
docker-compose logs -f

# Wait for services to be healthy (30-60 seconds)
```

### 3. Initialize Database

```bash
# Run migrations
docker-compose exec web python manage.py migrate

# Create superuser
docker-compose exec web python manage.py createsuperuser

# Load sample data (optional)
docker-compose exec web python manage.py loaddata fixtures/initial_data.json
```

### 4. Access Application

| Service         | URL                              | Description                   |
| --------------- | -------------------------------- | ----------------------------- |
| **Swagger UI**  | http://localhost:8000/api/docs/  | Interactive API documentation |
| **ReDoc**       | http://localhost:8000/api/redoc/ | Alternative API documentation |
| **Admin Panel** | http://localhost:8000/admin/     | Django admin interface        |
| **API Root**    | http://localhost:8000/api/       | API endpoints                 |

---

## 📁 Project Structure

```
backend/
├── apps/                           # Django applications
│   ├── auth/                      # Authentication & users
│   ├── products/                  # Product catalog
│   ├── cart/                      # Shopping cart
│   ├── orders/                    # Order management
│   ├── payments/                  # Payment processing
│   ├── reviews/                   # Product reviews
│   ├── wishlist/                  # User wishlists
│   ├── delivery/                  # Delivery addresses
│   ├── analytics/                 # Analytics & reports
│   └── support/                   # Customer support
├── config/                         # Project configuration
│   ├── settings/                  # Environment-specific settings
│   │   ├── base.py               # Shared settings
│   │   ├── development.py        # Dev settings
│   │   └── production.py         # Production settings
│   ├── urls.py                    # URL routing
│   └── wsgi.py                    # WSGI application
├── core/                          # Core utilities
│   ├── cache_utils.py            # Caching utilities
│   ├── middleware.py             # Custom middleware
│   ├── pagination.py             # Pagination classes
│   └── permissions.py            # Custom permissions
├── nginx/                         # Nginx configuration
│   ├── nginx.conf                # Main Nginx config
│   └── conf.d/                   # Site configurations
│       └── default.conf          # Default site config
├── static/                        # Static files
├── media/                         # User-uploaded files
├── logs/                          # Application logs
├── .dockerignore                  # Docker ignore patterns
├── .env.example                   # Environment variables template
├── docker-compose.yml             # Docker Compose configuration
├── Dockerfile                     # Multi-stage Docker build
├── requirements.txt               # Python dependencies
├── manage.py                      # Django management script
├── API_DOCUMENTATION.md           # API usage guide
├── DOCKER_DEPLOYMENT.md           # Docker deployment guide
└── OPENAPI_SCHEMA_EXAMPLES.md     # OpenAPI documentation examples
```

---

## 🔧 Configuration

### Essential Environment Variables

Edit `.env` file:

```bash
# Django Core
DEBUG=False
SECRET_KEY=<generate-50-char-random-string>
ALLOWED_HOSTS=yourdomain.com,www.yourdomain.com

# Database
POSTGRES_DB=ecommerce_db
POSTGRES_USER=postgres
POSTGRES_PASSWORD=<strong-password>

# Redis
REDIS_PASSWORD=<strong-password>

# Payment Gateways
STRIPE_SECRET_KEY=sk_live_...
PAYSTACK_SECRET_KEY=sk_live_...
FLUTTERWAVE_SECRET_KEY=FLWSECK-...
```

### Generate Secret Key

```bash
python -c "from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())"
```

---

## 🛠️ Common Commands

### Docker Management

```bash
# Start services
docker-compose up -d

# Stop services
docker-compose down

# View logs
docker-compose logs -f web

# Restart service
docker-compose restart web

# Check service health
docker-compose ps
```

### Django Management

```bash
# Run migrations
docker-compose exec web python manage.py migrate

# Create superuser
docker-compose exec web python manage.py createsuperuser

# Collect static files
docker-compose exec web python manage.py collectstatic

# Django shell
docker-compose exec web python manage.py shell

# Run tests
docker-compose exec web python manage.py test
```

### Database Operations

```bash
# PostgreSQL shell
docker-compose exec db psql -U postgres -d ecommerce_db

# Backup database
docker-compose exec db pg_dump -U postgres ecommerce_db > backup.sql

# Restore database
docker-compose exec -T db psql -U postgres ecommerce_db < backup.sql
```

### Cache Operations

```bash
# Redis CLI
docker-compose exec cache redis-cli -a <password>

# Clear all cache
docker-compose exec cache redis-cli -a <password> FLUSHALL

# Monitor cache
docker-compose exec cache redis-cli -a <password> MONITOR
```

---

## 📚 API Documentation

### Access Documentation

- **Swagger UI**: http://localhost:8000/api/docs/
- **ReDoc**: http://localhost:8000/api/redoc/
- **OpenAPI Schema**: http://localhost:8000/api/schema/

### Generate Schema Files

```bash
# YAML format
docker-compose exec web python manage.py spectacular --file swagger.yaml

# JSON format
docker-compose exec web python manage.py spectacular --format openapi-json --file swagger.json
```

### Test API with cURL

```bash
# Register user
curl -X POST http://localhost:8000/api/auth/register/ \
  -H "Content-Type: application/json" \
  -d '{"email":"user@example.com","password":"pass123","username":"testuser"}'

# Login
curl -X POST http://localhost:8000/api/auth/login/ \
  -H "Content-Type: application/json" \
  -d '{"email":"user@example.com","password":"pass123"}'

# List products (authenticated)
curl -X GET http://localhost:8000/api/products/ \
  -H "Authorization: Bearer <your-access-token>"
```

For detailed API documentation, see [API_DOCUMENTATION.md](API_DOCUMENTATION.md).

---

## 🚀 Deployment

### Development

```bash
# Use development settings
DJANGO_SETTINGS_MODULE=config.settings.development

# Start with Django runserver
python manage.py runserver
```

### Production with Docker

```bash
# Build and start with production settings
docker-compose up -d

# Check health
docker-compose ps

# View logs
docker-compose logs -f
```

### Production Checklist

- [ ] Set `DEBUG=False`
- [ ] Configure strong `SECRET_KEY`
- [ ] Set proper `ALLOWED_HOSTS`
- [ ] Configure HTTPS/SSL
- [ ] Set up database backups
- [ ] Configure email backend
- [ ] Set up monitoring (Sentry, etc.)
- [ ] Enable firewall
- [ ] Configure CORS properly
- [ ] Set secure cookies
- [ ] Regular security updates

For complete deployment guide, see [DOCKER_DEPLOYMENT.md](DOCKER_DEPLOYMENT.md).

---

## 🧪 Testing

### Run Tests

```bash
# All tests
docker-compose exec web python manage.py test

# Specific app
docker-compose exec web python manage.py test apps.products

# With coverage
docker-compose exec web coverage run --source='.' manage.py test
docker-compose exec web coverage report
```

### Test Cache

```bash
# Test Redis connection
docker-compose exec web python manage.py shell
>>> from django.core.cache import cache
>>> cache.set('test', 'value', 60)
>>> cache.get('test')
'value'
```

---

## 📊 Monitoring

### Health Checks

```bash
# Web service
curl http://localhost:8000/admin/login/

# Database
docker-compose exec web python manage.py check --database default

# Redis
docker-compose exec cache redis-cli -a <password> ping
```

### Resource Usage

```bash
# Container stats
docker stats

# Disk usage
docker system df

# Service logs
docker-compose logs --tail=100 web
```

---

## 🐛 Troubleshooting

### Service Won't Start

```bash
# Check logs
docker-compose logs web

# Common fixes:
# 1. Ensure ports are available (8000, 5432, 6379)
# 2. Wait for database to be ready
# 3. Check .env configuration
# 4. Rebuild containers: docker-compose build --no-cache
```

### Database Connection Error

```bash
# Verify PostgreSQL is running
docker-compose ps db

# Test connection
docker-compose exec db psql -U postgres -d ecommerce_db -c "SELECT 1;"
```

### Static Files Not Loading

```bash
# Collect static files
docker-compose exec web python manage.py collectstatic --noinput --clear

# Restart web service
docker-compose restart web
```

For more troubleshooting, see [DOCKER_DEPLOYMENT.md](DOCKER_DEPLOYMENT.md#troubleshooting).

---

## 🔐 Security

### Best Practices

✅ **Implemented:**

- Non-root Docker user
- Environment variables for secrets
- CSRF protection enabled
- JWT authentication
- Password validation
- SQL injection protection (Django ORM)
- XSS protection headers

⚠️ **Configure in Production:**

- HTTPS/SSL certificates
- Secure session cookies
- CORS allowed origins
- Rate limiting
- WAF (Web Application Firewall)
- Regular security updates

---

## 📦 Architecture

```
┌─────────────────┐
│   Frontend      │ (React/Vue/Angular)
│   (Port 3000)   │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│   Nginx         │ (Optional Reverse Proxy)
│   (Port 80/443) │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│   Django API    │ (Gunicorn)
│   (Port 8000)   │
└────┬────────┬───┘
     │        │
     ▼        ▼
┌─────────┐ ┌──────────┐
│PostgreSQL│ │  Redis   │
│(Port 5432)│ │(Port 6379)│
└─────────┘ └──────────┘
     │            │
     ▼            ▼
┌──────────────────────┐
│  Celery Worker/Beat  │
└──────────────────────┘
```

---

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request

---

## 📝 Documentation Files

| File                                                     | Description                  |
| -------------------------------------------------------- | ---------------------------- |
| [API_DOCUMENTATION.md](API_DOCUMENTATION.md)             | Complete API usage guide     |
| [DOCKER_DEPLOYMENT.md](DOCKER_DEPLOYMENT.md)             | Docker deployment guide      |
| [OPENAPI_SCHEMA_EXAMPLES.md](OPENAPI_SCHEMA_EXAMPLES.md) | OpenAPI schema examples      |
| [CACHE_STRATEGY.md](CACHE_STRATEGY.md)                   | Caching implementation guide |

---

## 📄 License

MIT License - see LICENSE file for details

---

## 📞 Support

- **Documentation**: See docs/ directory
- **Issues**: GitHub Issues
- **Email**: support@yourdomain.com

---

## 🎉 Quick Reference

```bash
# Start everything
docker-compose up -d

# View API docs
open http://localhost:8000/api/docs/

# Create admin user
docker-compose exec web python manage.py createsuperuser

# View logs
docker-compose logs -f

# Stop everything
docker-compose down
```

---

**Last Updated**: January 4, 2026

**Ready for Production!** 🚀
