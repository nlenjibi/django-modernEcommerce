# Migration Guide

## 🔄 Transitioning to New Structure

This guide helps you migrate from the old structure to the new production-ready architecture.

---

## 📋 Changes Summary

### Directory Changes

| Old Path           | New Path           | Notes                                   |
| ------------------ | ------------------ | --------------------------------------- |
| `accounts/`        | `apps/auth/`       | Renamed for clarity                     |
| `carts/`           | `apps/cart/`       | Singular naming                         |
| `wishlists/`       | `apps/wishlist/`   | Singular naming                         |
| `products/`        | `apps/products/`   | Moved to apps/                          |
| `orders/`          | `apps/orders/`     | Moved to apps/                          |
| `payments/`        | `apps/payments/`   | Restructured with services/ & gateways/ |
| `reviews/`         | `apps/reviews/`    | Moved to apps/                          |
| `analytics/`       | `apps/analytics/`  | Moved to apps/                          |
| N/A                | `apps/delivery/`   | **NEW APP** for shipping                |
| N/A                | `apps/support/`    | **NEW APP** for customer support        |
| `core/settings.py` | `config/settings/` | Split into base, dev, prod, test        |
| `core/urls.py`     | `config/urls.py`   | Moved to config                         |
| `core/wsgi.py`     | `config/wsgi.py`   | Moved to config                         |

---

## ⚠️ Breaking Changes

### 1. Import Paths Changed

**Old**:

```python
from accounts.models import User
from products.models import Product
from carts.models import Cart
```

**New**:

```python
from apps.auth.models import User
from apps.products.models import Product
from apps.cart.models import Cart
```

### 2. Settings Module Changed

**Old**:

```python
DJANGO_SETTINGS_MODULE=core.settings
```

**New**:

```python
# Development
DJANGO_SETTINGS_MODULE=config.settings.development

# Production
DJANGO_SETTINGS_MODULE=config.settings.production

# Or use environment variable
DJANGO_ENVIRONMENT=development  # or production, testing
```

### 3. URL Configuration Changed

**Old**:

```python
# core/urls.py
path('api/accounts/', include('accounts.urls'))
```

**New**:

```python
# config/urls.py
path('api/auth/', include('apps.auth.urls'))
```

### 4. AUTH_USER_MODEL Changed

**Old**:

```python
AUTH_USER_MODEL = 'accounts.User'
```

**New**:

```python
AUTH_USER_MODEL = 'auth.User'
```

---

## 🛠️ Migration Steps

### Step 1: Update settings reference everywhere

Find and replace in all files:

```bash
# In shell/terminal
find . -type f -name "*.py" -exec sed -i 's/core\.settings/config.settings.development/g' {} +
```

Or manually update:

- `manage.py`
- `config/wsgi.py`
- Any scripts or deployment configs

### Step 2: Update imports in your code

Create a script to help with imports migration:

```python
# migration_helper.py
import os
import re

OLD_TO_NEW = {
    'from accounts': 'from apps.auth',
    'from products': 'from apps.products',
    'from carts': 'from apps.cart',
    'from orders': 'from apps.orders',
    'from payments': 'from apps.payments',
    'from wishlists': 'from apps.wishlist',
    'from reviews': 'from apps.reviews',
    'from analytics': 'from apps.analytics',
    'import accounts': 'import apps.auth',
    'import products': 'import apps.products',
    # Add more as needed
}

def update_imports(file_path):
    with open(file_path, 'r') as f:
        content = f.read()

    for old, new in OLD_TO_NEW.items():
        content = content.replace(old, new)

    with open(file_path, 'w') as f:
        f.write(content)

# Run on all Python files
for root, dirs, files in os.walk('apps'):
    for file in files:
        if file.endswith('.py'):
            update_imports(os.path.join(root, file))
```

### Step 3: Update AUTH_USER_MODEL references

In `config/settings/base.py`, verify:

```python
AUTH_USER_MODEL = 'auth.User'
```

Then create migrations:

```bash
python manage.py makemigrations
```

**Warning**: This may create migrations due to app name changes.

### Step 4: Handle Database Migrations

Since app names changed, Django will think these are new apps. You have two options:

#### Option A: Fresh Migration (Development Only)

```bash
# Delete old database
rm db.sqlite3

# Delete all migration files except __init__.py
find apps -path "*/migrations/*.py" -not -name "__init__.py" -delete
find apps -path "*/migrations/*.pyc" -delete

# Create fresh migrations
python manage.py makemigrations
python manage.py migrate
```

#### Option B: Fake Migrations (Production)

```bash
# Rename tables in database manually, or:
# 1. Create new migrations
python manage.py makemigrations

# 2. Fake initial migrations for renamed apps
python manage.py migrate auth --fake-initial
python manage.py migrate cart --fake-initial
python manage.py migrate wishlist --fake-initial

# 3. Run real migrations for new apps
python manage.py migrate delivery
python manage.py migrate support
```

### Step 5: Update URL patterns

Update any frontend code or API clients:

**Old endpoints**:

- `/api/accounts/` → `/api/auth/`
- `/api/carts/` → `/api/cart/`

**New endpoints**:

- `/api/auth/` (authentication)
- `/api/cart/` (shopping cart)
- `/api/delivery/` (shipping addresses)
- `/api/support/` (customer support)

---

## 🔧 App-Specific Changes

### Payments App Restructuring

The payments app now has subdirectories:

**Before**:

```
payments/
├── models.py
├── views.py
├── serializers.py
```

**After**:

```
payments/
├── models.py
├── serializers.py
├── views/
│   ├── payment_views.py
│   ├── webhook_views.py
│   ├── refund_views.py
│   └── admin_views.py
├── services/
│   ├── payment_service.py
│   ├── gateway_factory.py
│   └── ...
└── gateways/
    ├── base_gateway.py
    ├── stripe_gateway.py
    └── ...
```

**What to do**:

1. Move existing payment logic from `views.py` to appropriate files in `views/`
2. Extract business logic into `services/`
3. Implement gateway interfaces in `gateways/`

---

## 📝 Code Update Checklist

Update the following in your existing code:

### Models

- [ ] Update `ForeignKey` references to user model:

  ```python
  # Old
  user = models.ForeignKey('accounts.User', ...)

  # New
  user = models.ForeignKey('auth.User', ...)
  ```

### Serializers

- [ ] Update import statements
- [ ] Update Meta model references

### Views

- [ ] Update service imports
- [ ] Move business logic to services
- [ ] Use new permission classes from `core.permissions`

### URLs

- [ ] Update app_name if used
- [ ] Update include paths

### Tests

- [ ] Update all test imports
- [ ] Update factory imports if using factories

---

## 🧪 Testing After Migration

### 1. Verify imports

```bash
# Check for import errors
python manage.py check
```

### 2. Test database access

```bash
# Try creating a superuser
python manage.py createsuperuser
```

### 3. Run existing tests

```bash
# Run all tests
python manage.py test

# Check for failures
```

### 4. Test API endpoints

```bash
# Start server
python manage.py runserver

# Test endpoints with curl or Postman
curl http://localhost:8000/api/auth/
curl http://localhost:8000/api/products/
```

---

## 🚨 Common Issues & Solutions

### Issue 1: "No module named 'accounts'"

**Solution**: Update all imports from `accounts` to `apps.auth`

### Issue 2: "Table 'accounts_user' doesn't exist"

**Solution**: Run migrations or manually rename tables:

```sql
ALTER TABLE accounts_user RENAME TO auth_user;
```

### Issue 3: AUTH_USER_MODEL mismatch

**Solution**: Update `AUTH_USER_MODEL` in settings and run:

```bash
python manage.py makemigrations
python manage.py migrate --fake-initial
```

### Issue 4: Import circular dependencies

**Solution**:

- Use string references: `'apps.auth.User'`
- Import inside functions, not at module level
- Review service layer separation

---

## 📦 New Dependencies

Add these to `requirements.txt` if not present:

```txt
# Core Django
Django>=4.2,<5.0
djangorestframework>=3.14
djangorestframework-simplejwt>=5.2

# API Documentation
drf-yasg>=1.21

# Filters
django-filter>=23.0

# CORS
django-cors-headers>=4.0

# Database
psycopg2-binary>=2.9  # PostgreSQL adapter

# Caching
redis>=4.5
django-redis>=5.2

# Background Tasks
celery>=5.2
celery[redis]>=5.2

# Payment Gateways
stripe>=5.0
requests>=2.28  # For other gateways

# Production
gunicorn>=20.1  # WSGI server
whitenoise>=6.4  # Static files
sentry-sdk>=1.20  # Error tracking

# Development
pytest-django>=4.5
coverage>=7.0
```

---

## 🎯 Post-Migration Optimizations

### 1. Review and refactor services

- Extract complex view logic into services
- Ensure services are testable independently

### 2. Implement proper error handling

- Use custom exceptions from `core.exceptions`
- Implement proper error responses

### 3. Add comprehensive logging

```python
import logging
logger = logging.getLogger(__name__)

logger.info("Payment initiated", extra={'order_id': order.id})
```

### 4. Set up monitoring

- Configure Sentry for error tracking
- Add performance monitoring
- Set up health check endpoints

---

## ✅ Verification Checklist

After migration, verify:

- [ ] All imports working correctly
- [ ] Database migrations completed
- [ ] Tests passing
- [ ] API endpoints responding
- [ ] Admin panel accessible
- [ ] Authentication working
- [ ] Payment flow functional
- [ ] Static files serving correctly
- [ ] Environment variables loaded
- [ ] Logs generating properly

---

## 📞 Need Help?

If you encounter issues:

1. Check Django logs
2. Review `ARCHITECTURE.md` for design decisions
3. Check `README.md` for setup instructions
4. Review Django documentation

---

## 🎉 Benefits After Migration

You now have:

✅ Clean, organized structure  
✅ Environment-based configuration  
✅ Scalable payment architecture  
✅ Better separation of concerns  
✅ Comprehensive documentation  
✅ Production-ready setup  
✅ Easier testing  
✅ Better maintainability

---

**Migration Version**: 1.0  
**Last Updated**: January 4, 2026
