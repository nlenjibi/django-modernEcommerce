# Project Structure - Visual Overview

## 📂 Complete Directory Tree

```
ecommerce_backend/
│
├── 📁 apps/                                    # All Django applications
│   │
│   ├── 📁 auth/                                # Authentication & Users
│   │   ├── __init__.py
│   │   ├── models.py                          # User, Profile models
│   │   ├── serializers.py                     # User serializers
│   │   ├── views.py                           # Auth views (login, register)
│   │   ├── urls.py                            # /api/auth/* routes
│   │   ├── permissions.py                     # Custom permissions
│   │   └── signals.py                         # Post-save signals
│   │
│   ├── 📁 products/                            # Product Catalog
│   │   ├── models.py                          # Product, Category, Tag
│   │   ├── serializers.py
│   │   ├── views.py                           # Product CRUD
│   │   ├── urls.py                            # /api/products/*
│   │   ├── utils.py                           # Product utilities
│   │   └── signals.py
│   │
│   ├── 📁 cart/                                # Shopping Cart
│   │   ├── models.py                          # Cart, CartItem
│   │   ├── serializers.py
│   │   ├── views.py                           # Cart operations
│   │   └── urls.py                            # /api/cart/*
│   │
│   ├── 📁 orders/                              # Order Management
│   │   ├── models.py                          # Order, OrderItem
│   │   ├── serializers.py
│   │   ├── views.py                           # Order lifecycle
│   │   └── urls.py                            # /api/orders/*
│   │
│   ├── 📁 payments/                            # ⭐ Payment Processing
│   │   ├── __init__.py
│   │   ├── models.py                          # Payment, Transaction
│   │   ├── serializers.py
│   │   ├── urls.py                            # /api/payments/*
│   │   ├── permissions.py                     # Payment permissions
│   │   ├── validators.py                      # Input validators
│   │   ├── tasks.py                           # Celery tasks
│   │   │
│   │   ├── 📁 views/                          # View Layer (Thin)
│   │   │   ├── __init__.py
│   │   │   ├── payment_views.py               # Payment initiation & status
│   │   │   ├── webhook_views.py               # Gateway webhooks
│   │   │   ├── refund_views.py                # Refund processing
│   │   │   └── admin_views.py                 # Admin-only views
│   │   │
│   │   ├── 📁 services/                       # Service Layer (Fat)
│   │   │   ├── __init__.py
│   │   │   ├── payment_service.py             # Core orchestration
│   │   │   ├── gateway_factory.py             # Gateway selection
│   │   │   ├── fraud_service.py               # Fraud detection
│   │   │   └── currency_service.py            # Currency operations
│   │   │
│   │   ├── 📁 gateways/                       # Gateway Integrations
│   │   │   ├── __init__.py
│   │   │   ├── base_gateway.py                # Abstract base (Interface)
│   │   │   ├── stripe_gateway.py              # Stripe (Global)
│   │   │   ├── paystack_gateway.py            # Paystack (Nigeria, Ghana)
│   │   │   ├── flutterwave_gateway.py         # Flutterwave (Pan-African)
│   │   │   └── mtn_momo_gateway.py            # MTN MoMo (East Africa)
│   │   │
│   │   └── 📁 tests/                          # Test Suite
│   │       ├── __init__.py
│   │       ├── test_services.py
│   │       ├── test_gateways.py
│   │       └── test_webhooks.py
│   │
│   ├── 📁 wishlist/                            # User Wishlists
│   │   ├── models.py                          # Wishlist, WishlistItem
│   │   ├── serializers.py
│   │   ├── views.py
│   │   └── urls.py                            # /api/wishlist/*
│   │
│   ├── 📁 reviews/                             # Product Reviews
│   │   ├── models.py                          # Review, Rating
│   │   ├── serializers.py
│   │   ├── views.py
│   │   └── urls.py                            # /api/reviews/*
│   │
│   ├── 📁 delivery/                            # Shipping & Delivery
│   │   ├── models.py                          # Address, ShippingMethod, BusStation
│   │   ├── serializers.py
│   │   ├── views.py
│   │   └── urls.py                            # /api/delivery/*
│   │
│   ├── 📁 analytics/                           # Business Analytics
│   │   ├── models.py
│   │   ├── serializers.py
│   │   ├── views.py                           # Reports, statistics
│   │   └── urls.py                            # /api/analytics/*
│   │
│   └── 📁 support/                             # Customer Support
│       ├── models.py                          # Ticket, ContactMessage, FAQ
│       ├── serializers.py
│       ├── views.py
│       └── urls.py                            # /api/support/*
│
├── 📁 config/                                  # Project Configuration
│   ├── __init__.py
│   │
│   ├── 📁 settings/                            # Environment Settings
│   │   ├── __init__.py                        # Auto-load based on env
│   │   ├── base.py                            # Common settings
│   │   ├── development.py                     # Dev (DEBUG=True, SQLite)
│   │   ├── production.py                      # Prod (PostgreSQL, HTTPS)
│   │   └── testing.py                         # Tests (in-memory DB)
│   │
│   ├── urls.py                                # Main URL routing
│   └── wsgi.py                                # WSGI application
│
├── 📁 core/                                    # Core Utilities (Shared)
│   ├── __init__.py
│   ├── exceptions.py                          # Custom exceptions & handler
│   ├── permissions.py                         # Reusable permissions
│   ├── pagination.py                          # Pagination classes
│   ├── renderers.py                           # Response formatters
│   ├── utils.py                               # Helper functions
│   └── middleware.py                          # Custom middleware
│
├── 📁 static/                                  # Static files (CSS, JS, images)
├── 📁 media/                                   # User-uploaded files
├── 📁 staticfiles/                             # Collected static files (production)
├── 📁 logs/                                    # Application logs
│
├── 📄 manage.py                                # Django CLI
├── 📄 requirements.txt                         # Python dependencies
├── 📄 .env.example                             # Environment variables template
├── 📄 Dockerfile                               # Docker configuration
├── 📄 docker-compose.yml                       # Docker services
│
├── 📄 README.md                                # Main documentation
├── 📄 ARCHITECTURE.md                          # Architecture deep-dive
└── 📄 MIGRATION_GUIDE.md                       # Migration instructions
```

---

## 🎯 Key Directories Explained

### `apps/` - Application Modules

**Purpose**: All Django applications live here  
**Pattern**: Each app is self-contained with its own models, views, serializers  
**Communication**: Apps communicate through services, not direct imports

### `config/` - Project Configuration

**Purpose**: Django configuration, URL routing, WSGI  
**Key files**:

- `settings/`: Environment-specific settings
- `urls.py`: Main URL dispatcher
- `wsgi.py`: WSGI entry point

### `core/` - Shared Utilities

**Purpose**: Code reused across multiple apps  
**Contains**: Exceptions, permissions, pagination, utilities  
**Rule**: No business logic, only generic utilities

---

## 🔄 Data Flow Through Layers

```
HTTP Request
    │
    ├─→ config/urls.py (route to app)
    │
    ├─→ apps/{app}/urls.py (route to view)
    │
    ├─→ apps/{app}/views.py
    │   │
    │   ├─→ Validate request (serializer)
    │   ├─→ Check permissions
    │   ├─→ Call service layer
    │   └─→ Format response
    │
    ├─→ apps/{app}/services/ (if exists)
    │   │
    │   ├─→ Business logic
    │   ├─→ Coordinate multiple models
    │   ├─→ External API calls
    │   └─→ Return result
    │
    ├─→ apps/{app}/models.py
    │   │
    │   └─→ Database operations
    │
    └─→ HTTP Response
```

---

## 🎨 File Naming Conventions

| File Type   | Convention                 | Example              |
| ----------- | -------------------------- | -------------------- |
| Models      | `models.py`                | `Product`, `Order`   |
| Views       | `views.py` or `*_views.py` | `payment_views.py`   |
| Serializers | `serializers.py`           | `ProductSerializer`  |
| Services    | `*_service.py`             | `payment_service.py` |
| URLs        | `urls.py`                  | -                    |
| Tests       | `test_*.py`                | `test_services.py`   |
| Permissions | `permissions.py`           | `IsOwner`            |
| Validators  | `validators.py`            | `validate_amount`    |

---

## 📊 App Dependencies Graph

```
          ┌─────────┐
          │  auth   │ (foundation)
          └────┬────┘
               │
        ┌──────┴──────┬──────────┐
        │             │          │
    ┌───▼──┐      ┌──▼───┐  ┌──▼────┐
    │products│    │orders│  │wishlist│
    └───┬──┘      └──┬───┘  └────────┘
        │            │
        │         ┌──▼─────┐
        │         │payments│
        │         └────────┘
        │
    ┌───▼──┐
    │reviews│
    └──────┘
```

**Dependency Rules**:

1. `auth` has no dependencies (foundation)
2. Most apps depend on `auth`
3. `orders` depends on `products`
4. `payments` depends on `orders`
5. No circular dependencies allowed

---

## 🛠️ Development Workflow

### Adding a New App

```bash
# 1. Create app in apps/ directory
python manage.py startapp new_app apps/new_app

# 2. Update apps/new_app/apps.py
class NewAppConfig(AppConfig):
    name = 'apps.new_app'

# 3. Add to INSTALLED_APPS in config/settings/base.py
INSTALLED_APPS = [
    # ...
    'apps.new_app',
]

# 4. Create models, views, serializers, urls
# 5. Include URLs in config/urls.py
path('api/new-app/', include('apps.new_app.urls'))

# 6. Make migrations
python manage.py makemigrations new_app
python manage.py migrate
```

### Adding a New Service

```python
# apps/{app}/services/my_service.py

class MyService:
    """
    Service for handling X operations.

    Responsibilities:
    - Business logic for X
    - Coordination of X workflow
    """

    def process_x(self, data):
        """
        Process X operation.
        """
        # Implementation
        pass
```

### Adding a New Gateway

```python
# apps/payments/gateways/new_gateway.py

from .base_gateway import BaseGateway

class NewGateway(BaseGateway):
    """
    Integration with New Payment Provider.
    """

    def initialize_payment(self, amount, currency, customer_email, metadata):
        # Implementation
        pass

    def verify_payment(self, transaction_reference):
        # Implementation
        pass

    # ... implement all required methods
```

---

## 📁 Where Does Code Go?

| Need to...           | Location                                             | Example                            |
| -------------------- | ---------------------------------------------------- | ---------------------------------- |
| Add API endpoint     | `apps/{app}/views.py`                                | `ProductViewSet`                   |
| Add business logic   | `apps/{app}/services/`                               | `PaymentService.process_payment()` |
| Add database model   | `apps/{app}/models.py`                               | `class Order(models.Model)`        |
| Add validation       | `apps/{app}/validators.py`                           | `validate_amount()`                |
| Add permission       | `core/permissions.py` or `apps/{app}/permissions.py` | `IsOwner`                          |
| Add utility function | `core/utils.py`                                      | `generate_order_number()`          |
| Add custom exception | `core/exceptions.py`                                 | `PaymentError`                     |
| Add background task  | `apps/{app}/tasks.py`                                | `@shared_task`                     |
| Add tests            | `apps/{app}/tests/`                                  | `test_*.py`                        |
| Add payment gateway  | `apps/payments/gateways/`                            | `{provider}_gateway.py`            |

---

## 🎓 Learning Path

1. **Start here**: `README.md`
2. **Understand architecture**: `ARCHITECTURE.md`
3. **Review payments flow**: `apps/payments/`
4. **Check settings**: `config/settings/base.py`
5. **Explore core utilities**: `core/`
6. **Run the project**: Follow Quick Start in README

---

## 🔍 Finding Things Quickly

### Need to find...

**A model**: Look in `apps/{app}/models.py`  
**An API endpoint**: Check `config/urls.py` → `apps/{app}/urls.py`  
**Business logic**: Look in `apps/{app}/services/`  
**A utility function**: Check `core/utils.py`  
**Permission classes**: Check `core/permissions.py`  
**Settings**: Look in `config/settings/`

### Using grep

```bash
# Find where a function is defined
grep -r "def process_payment" apps/

# Find where a model is used
grep -r "Order.objects" apps/

# Find all serializers
find apps -name "serializers.py"
```

---

**Visual Guide Version**: 1.0  
**Last Updated**: January 4, 2026
