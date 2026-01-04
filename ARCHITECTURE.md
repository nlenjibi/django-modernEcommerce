# Architecture Documentation

## 🏛️ System Architecture Overview

### Design Philosophy

This e-commerce backend follows **Clean Architecture** principles with Django-specific adaptations:

1. **Separation of Concerns**: Each layer has distinct responsibilities
2. **Dependency Rule**: Inner layers don't depend on outer layers
3. **Domain-Centric**: Business logic independent of frameworks
4. **Testability**: Easy to test each layer in isolation

### Architecture Layers

```
┌─────────────────────────────────────────────┐
│           HTTP Layer (Views)                │
│  - Request validation                       │
│  - Response formatting                      │
│  - HTTP status codes                        │
└──────────────┬──────────────────────────────┘
               │
┌──────────────▼──────────────────────────────┐
│         Service Layer                       │
│  - Business logic                           │
│  - Orchestration                            │
│  - State management                         │
│  - Cross-cutting concerns                   │
└──────────────┬──────────────────────────────┘
               │
┌──────────────▼──────────────────────────────┐
│     Data Access Layer (Models)              │
│  - Database operations                      │
│  - ORM queries                              │
│  - Model validation                         │
└──────────────┬──────────────────────────────┘
               │
┌──────────────▼──────────────────────────────┐
│         Database (PostgreSQL)               │
└─────────────────────────────────────────────┘
```

---

## 💳 Payment Processing Flow

### Architecture Pattern: **Orchestrator + Gateway Pattern**

```
User Request
    │
    ▼
┌─────────────────┐
│  Payment View   │  ← Thin layer (HTTP handling only)
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Payment Service │  ← Fat layer (Business logic)
│                 │
│ ┌─────────────┐ │
│ │   Validate  │ │
│ └──────┬──────┘ │
│        │        │
│ ┌──────▼──────┐ │
│ │ Fraud Check │ │
│ └──────┬──────┘ │
│        │        │
│ ┌──────▼───────┐│
│ │Get Gateway   ││
│ └──────┬───────┘│
└────────┼────────┘
         │
         ▼
┌────────────────────┐
│  Gateway Factory   │  ← Factory Pattern
│  (Smart Routing)   │
└────────┬───────────┘
         │
    ┌────┴─────┬──────────┬───────────┐
    │          │          │           │
    ▼          ▼          ▼           ▼
┌────────┐ ┌────────┐ ┌──────┐ ┌──────────┐
│ Stripe │ │Paystack│ │Flutter│ │MTN MoMo  │
└────────┘ └────────┘ └──────┘ └──────────┘
```

### Key Decisions

#### 1. Why Orchestrator Pattern?

- **Single responsibility**: PaymentService coordinates the flow
- **Flexibility**: Easy to add steps (fraud check, notifications, etc.)
- **Testability**: Test orchestration logic separately from gateways

#### 2. Why Gateway Pattern?

- **Interchangeability**: Switch gateways without changing business logic
- **Regional support**: Route to appropriate gateway by region/currency
- **Consistency**: All gateways follow same interface

#### 3. Why Factory Pattern?

- **Smart routing**: Select gateway based on currency, country, availability
- **Encapsulation**: Gateway creation logic in one place
- **Extensibility**: Add new gateways without modifying existing code

---

## 🔐 Security Architecture

### Authentication Flow (JWT)

```
1. Login Request
   ↓
2. Verify Credentials
   ↓
3. Generate Tokens
   ├── Access Token (1 hour)
   └── Refresh Token (7 days)
   ↓
4. Return to Client
   ↓
5. Client stores tokens
   ↓
6. Subsequent Requests
   ├── Include: Authorization: Bearer <access_token>
   └── Backend validates token
```

### Permission Levels

```
┌─────────────────────────────────────┐
│  Anonymous User                     │
│  - Browse products                  │
│  - View public content              │
└──────────────┬──────────────────────┘
               │
┌──────────────▼──────────────────────┐
│  Authenticated User (Customer)      │
│  + Add to cart                      │
│  + Place orders                     │
│  + Make payments                    │
│  + Review products                  │
└──────────────┬──────────────────────┘
               │
┌──────────────▼──────────────────────┐
│  Staff User                         │
│  + View all orders                  │
│  + Manage products                  │
│  + Process refunds                  │
└──────────────┬──────────────────────┘
               │
┌──────────────▼──────────────────────┐
│  Admin/Superuser                    │
│  + Full system access               │
│  + User management                  │
│  + System configuration             │
└─────────────────────────────────────┘
```

---

## 📊 Data Flow Patterns

### Order Creation Flow

```
1. User adds items to cart
   ↓
2. User proceeds to checkout
   ↓
3. CartService validates cart
   ├── Check stock availability
   ├── Validate pricing
   └── Calculate totals
   ↓
4. OrderService creates order
   ├── Lock inventory
   ├── Create order record
   └── Generate order number
   ↓
5. PaymentService processes payment
   ├── Select gateway
   ├── Initialize payment
   └── Wait for confirmation
   ↓
6. Webhook confirms payment
   ├── Verify signature
   ├── Update order status
   └── Trigger notifications
   ↓
7. Order fulfillment begins
```

---

## 🔄 State Management

### Order States

```
DRAFT → PENDING → PROCESSING → SHIPPED → DELIVERED
  │       │           │           │
  │       │           │           └─→ COMPLETED
  │       │           │
  │       │           └─→ CANCELLED
  │       │
  │       └─→ PAYMENT_FAILED → CANCELLED
  │
  └─→ ABANDONED
```

### Payment States

```
INITIATED → PENDING → SUCCESS
              │          │
              │          └─→ REFUNDED
              │
              └─→ FAILED → RETRY
                   │
                   └─→ ABANDONED
```

---

## 🧩 Module Interactions

### Cross-Module Communication

```
┌─────────────┐
│    Cart     │
└──────┬──────┘
       │ provides items
       ▼
┌─────────────┐
│   Orders    │
└──────┬──────┘
       │ needs payment
       ▼
┌─────────────┐
│  Payments   │
└──────┬──────┘
       │ on success
       ▼
┌─────────────┐
│   Orders    │ (update status)
└──────┬──────┘
       │
       ▼
┌─────────────┐
│  Analytics  │ (record)
└─────────────┘
```

**Rules**:

- Communication through services (not direct model imports)
- Use signals for loose coupling
- Avoid circular dependencies

---

## 📦 Package Structure Philosophy

### Apps Directory Structure

Each app follows this pattern:

```
app_name/
├── __init__.py
├── models.py          # Database schema
├── serializers.py     # API serialization
├── views.py           # HTTP handlers (or views/ for complex)
├── urls.py            # URL routing
├── permissions.py     # Access control
├── validators.py      # Input validation
├── signals.py         # Event handlers
├── tasks.py           # Background jobs (Celery)
├── services/          # Business logic (optional)
│   └── *.py
└── tests/             # Test suite
    └── test_*.py
```

**When to create `services/` subdirectory?**

- Complex business logic
- Multiple service classes
- Orchestration of multiple models
- Example: `payments` app

---

## 🎯 Design Patterns Used

### 1. Repository Pattern

- **Where**: Model managers
- **Why**: Abstract data access

### 2. Factory Pattern

- **Where**: GatewayFactory
- **Why**: Create gateway instances dynamically

### 3. Strategy Pattern

- **Where**: Payment gateways
- **Why**: Interchangeable payment providers

### 4. Observer Pattern

- **Where**: Django signals
- **Why**: Loose coupling between apps

### 5. Template Method

- **Where**: BaseGateway
- **Why**: Define algorithm structure, let subclasses implement details

---

## 🚀 Performance Considerations

### Database Optimization

1. **Indexing**: Key fields indexed
2. **Select related**: Avoid N+1 queries
3. **Prefetch related**: For many-to-many
4. **Database connection pooling**: CONN_MAX_AGE

### Caching Strategy

```
┌─────────────────┐
│   View Layer    │
└────────┬────────┘
         │
    Cache Miss?
         │
         ├── Yes ─→ ┌──────────────┐
         │          │   Database   │
         │          └──────┬───────┘
         │                 │
         │                 ▼
         │          ┌──────────────┐
         │          │ Cache Result │
         │          └──────────────┘
         │
         └── No ──→ Return Cached Data
```

**What to cache**:

- Product listings
- Category trees
- User permissions
- API responses (short TTL)

---

## 🧪 Testing Strategy

### Test Pyramid

```
         ┌───────────┐
         │    E2E    │  ← Few (critical paths)
         └───────────┘
       ┌───────────────┐
       │  Integration  │  ← Some (API endpoints)
       └───────────────┘
     ┌───────────────────┐
     │      Unit         │  ← Many (services, utils)
     └───────────────────┘
```

### Test Coverage Goals

- **Services**: 80%+ coverage
- **Views**: 70%+ coverage
- **Models**: 90%+ coverage
- **Utils**: 100% coverage

---

## 📈 Scalability Path

### Current Architecture (Phase 1)

- Monolithic Django
- Single database
- Vertical scaling

### Future Options (Phase 2+)

#### Option A: Service Extraction

```
Monolith → Extract Payment Service → Extract Order Service
```

#### Option B: Read Replicas

```
Master DB (writes) → Replica DB (reads)
```

#### Option C: Caching Layer

```
App → Redis Cache → Database
```

**Recommendation**: Start simple, optimize based on metrics

---

## 🔍 Monitoring & Observability

### What to Monitor

1. **Application Health**

   - Request latency
   - Error rates
   - Active users

2. **Payment Health**

   - Success rate per gateway
   - Average transaction time
   - Failed payment reasons

3. **Business Metrics**
   - Orders per hour
   - Revenue per day
   - Cart abandonment rate

### Tools

- **Logging**: Django logging → File/Sentry
- **Monitoring**: Prometheus + Grafana
- **APM**: Sentry, New Relic, or Datadog
- **Uptime**: UptimeRobot, Pingdom

---

## 🤔 Decision Log

### Why Not Microservices?

**Pros of Monolith**:

- Simpler deployment
- Easier debugging
- ACID transactions
- Lower operational overhead

**When to consider microservices**:

- Team size > 20 developers
- Different scaling needs per module
- Different tech stacks needed
- Geographic distribution required

### Why Django REST Framework?

- Mature ecosystem
- Built-in authentication
- Excellent serialization
- Great documentation
- Large community

### Why PostgreSQL?

- ACID compliance
- JSON support (for flexible fields)
- Full-text search
- Excellent Django support
- Production-proven

---

## 📚 Further Reading

- [Django Two Scoops](https://www.feldroy.com/books/two-scoops-of-django-3-x)
- [Clean Architecture (Robert C. Martin)](https://www.amazon.com/Clean-Architecture-Craftsmans-Software-Structure/dp/0134494164)
- [Django Design Patterns](https://docs.djangoproject.com/en/stable/misc/design-philosophies/)
- [Twelve-Factor App](https://12factor.net/)

---

**Document Version**: 1.0  
**Last Updated**: January 4, 2026  
**Author**: Senior Django Backend Architect
