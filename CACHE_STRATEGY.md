# Cache System Documentation

## Overview

Production-ready caching system for the Django e-commerce platform using Redis and django-redis.

## Architecture

### Cache Backend

- **Technology**: Redis with django-redis
- **Location**: Configurable via `REDIS_URL` environment variable
- **Default**: `redis://127.0.0.1:6379/1`
- **Features**:
  - Connection pooling (max 50 connections)
  - Automatic compression (zlib)
  - Graceful degradation (continues working if Redis is down)
  - Retry on timeout

### Cache Layers

#### 1. HTTP Cache Headers (Middleware)

File: `core/middleware.py` - `CacheControlMiddleware`

**What it does:**

- Adds appropriate Cache-Control headers
- Generates ETags for GET requests
- Handles 304 Not Modified responses
- Varies cache by Authorization header

**Cached Endpoints:**

- `/api/products/` - 10 minutes
- `/api/categories/` - 15 minutes
- `/api/promotions/` - 5 minutes
- `/api/homepage/` - 5 minutes
- `/api/analytics/public/` - 10 minutes

**Never Cached:**

- `/api/cart/` ❌
- `/api/checkout/` ❌
- `/api/payments/` ❌
- `/api/webhooks/` ❌
- `/api/auth/` ❌
- `/api/user/` ❌
- `/admin/` ❌

#### 2. View-Level Caching

Using `@cache_page()` decorator on view methods.

**Example:**

```python
from django.views.decorators.cache import cache_page
from django.utils.decorators import method_decorator

class ProductListView(generics.ListAPIView):
    @method_decorator(cache_page(60 * 10))
    def list(self, request, *args, **kwargs):
        return super().list(request, *args, **kwargs)
```

**Cached Views:**

- Product list - 10 minutes
- Product detail - 10 minutes
- Category list - 15 minutes
- Category detail - 15 minutes
- Brand list - 15 minutes
- Promotions - 5 minutes

#### 3. Low-Level Query Caching

Using custom cache utilities for expensive database queries.

**Example:**

```python
from core.cache_utils import CacheManager, CacheKeyBuilder

def get_revenue_analytics(start_date, end_date):
    cache_key = CacheKeyBuilder.build(
        'analytics', 'revenue',
        start_date=str(start_date),
        end_date=str(end_date)
    )

    return CacheManager.get_or_set(
        cache_key,
        lambda: expensive_database_query(),
        timeout=300  # 5 minutes
    )
```

**Cached Queries:**

- Featured products - 5 minutes
- Trending products - 5 minutes
- Top-rated products - 5 minutes
- Analytics aggregations - 10 minutes

## Cache Invalidation

### Automatic Invalidation (Signals)

File: `core/cache_signals.py`

Cache is automatically invalidated when models change:

**Products:**

- On product create/update/delete → Invalidates product, homepage, analytics caches
- On product image change → Invalidates specific product cache
- On review create/update → Invalidates product detail, top-rated products

**Categories:**

- On category create/update/delete → Invalidates category, product, homepage caches

**Promotions:**

- On coupon/flash-sale/banner change → Invalidates promotion, homepage caches

**Orders:**

- On order create/update → Invalidates analytics caches (NOT order data itself)

**Example Signal:**

```python
@receiver(post_save, sender=Product)
def invalidate_product_cache(sender, instance, **kwargs):
    logger.info(f"Invalidating product cache for: {instance.id}")
    CacheManager.invalidate_related(
        CacheNamespaces.PRODUCT,
        CacheNamespaces.HOMEPAGE,
        CacheNamespaces.ANALYTICS
    )
    cache.delete(f"product:detail:{instance.id}")
```

### Manual Invalidation

```python
from core.cache_utils import CacheManager, CacheNamespaces

# Clear all product caches
CacheManager.invalidate_related(CacheNamespaces.PRODUCT)

# Clear specific cache key
cache.delete('product:detail:123')

# Clear by pattern
CacheManager.delete_pattern('product:*')
```

## Cache Utilities

### CacheKeyBuilder

Builds consistent, hashed cache keys.

```python
from core.cache_utils import CacheKeyBuilder

# Simple key
key = CacheKeyBuilder.build('product', 'list')
# Result: 'product:list'

# With arguments
key = CacheKeyBuilder.build('product', 'detail', 123)
# Result: 'product:detail:123'

# With kwargs (automatically sorted and hashed)
key = CacheKeyBuilder.build('product', 'search', query='laptop', category=5)
```

### CacheManager

High-level cache operations.

```python
from core.cache_utils import CacheManager

# Get or set with callback
data = CacheManager.get_or_set(
    'my_key',
    lambda: expensive_function(),
    timeout=300
)

# Invalidate multiple namespaces
CacheManager.invalidate_related('product', 'category', 'homepage')

# Delete by pattern
CacheManager.delete_pattern('product:*')

# Warm cache
CacheManager.warm_cache('featured_products', get_featured_products, timeout=600)
```

### Decorators

#### @cache_result

Cache function results.

```python
from core.cache_utils import cache_result

@cache_result(timeout=300, key_prefix='featured_products')
def get_featured_products():
    return Product.objects.filter(featured=True)
```

#### @cache_queryset

Cache QuerySet results (automatically converts to list).

```python
from core.cache_utils import cache_queryset

@cache_queryset(timeout=600, key_prefix='active_products')
def get_active_products():
    return Product.objects.filter(is_active=True)
```

### Cache Stampede Protection

Prevents multiple requests from computing the same expensive operation.

```python
from core.cache_utils import CacheStampedeProtection

result = CacheStampedeProtection.get_or_compute(
    'expensive_key',
    lambda: expensive_computation(),
    timeout=300,
    lock_timeout=10
)
```

## Cache Timeouts (TTL)

Configured in `settings.CACHE_TTL`:

```python
CACHE_TTL = {
    'SHORT': 60 * 5,        # 5 minutes
    'MEDIUM': 60 * 15,      # 15 minutes
    'LONG': 60 * 60,        # 1 hour
    'DAY': 60 * 60 * 24,    # 24 hours
}
```

**Recommended TTL by data type:**

- Frequently changing (products, inventory): 5-10 minutes
- Semi-static (categories, brands): 15 minutes - 1 hour
- Rarely changing (static content): 1 hour - 24 hours
- Analytics aggregations: 5-15 minutes

## Testing

### Run Cache Tests

```bash
# All cache tests
python manage.py test core.tests.test_cache

# With pytest
pytest core/tests/test_cache.py -v

# Specific test
python manage.py test core.tests.test_cache.CacheManagerTests
```

### Manual Testing

#### Check if Redis is working:

```python
from django.core.cache import cache

# Set a value
cache.set('test_key', 'test_value', 60)

# Get it back
value = cache.get('test_key')
print(value)  # Should print 'test_value'

# Delete it
cache.delete('test_key')
```

#### Monitor cache hits/misses:

```bash
# Redis CLI
redis-cli

# Monitor all commands
MONITOR

# Get cache stats
INFO stats

# List all keys
KEYS *

# Get specific key
GET ecommerce:1:product:list
```

## Performance Monitoring

### Cache Hit Rate

Monitor cache hit rate in application logs:

```
Cache hit: product:detail:123
Cache miss: product:detail:456
```

### Redis Metrics

Key metrics to monitor:

- Memory usage
- Hit rate
- Eviction rate
- Connection count
- Command latency

### Application Metrics

Track:

- Response time before/after caching
- Database query count
- Cache invalidation frequency

## Production Deployment

### Environment Variables

```bash
# .env
REDIS_URL=redis://localhost:6379/1
REDIS_PASSWORD=your_password  # If using authentication

# For Redis Cluster
REDIS_URL=redis://redis-1:6379/1,redis://redis-2:6379/1
```

### Redis Configuration

Recommended redis.conf settings:

```conf
maxmemory 2gb
maxmemory-policy allkeys-lru
save 900 1
save 300 10
save 60 10000
```

### High Availability

For production:

1. **Redis Sentinel**: Automatic failover
2. **Redis Cluster**: Horizontal scaling
3. **Connection Pooling**: Already configured (max 50)
4. **Health Checks**: Monitor Redis availability

### Graceful Degradation

The system continues working if Redis is down:

```python
CACHES = {
    "default": {
        "OPTIONS": {
            "IGNORE_EXCEPTIONS": True,  # Don't crash if Redis is down
        }
    }
}
```

## Best Practices

### ✅ DO:

- Cache expensive queries
- Cache public, read-heavy endpoints
- Set appropriate TTL for data volatility
- Invalidate on updates
- Use cache namespaces
- Monitor cache hit rate
- Use stampede protection for expensive operations

### ❌ DON'T:

- Cache user-specific data without user ID in key
- Cache sensitive data (payment info, passwords)
- Cache without invalidation strategy
- Set infinite TTL
- Cache write operations
- Cache without logging

## Troubleshooting

### Cache not working

```bash
# Check Redis is running
redis-cli ping
# Should return PONG

# Check Django can connect
python manage.py shell
>>> from django.core.cache import cache
>>> cache.set('test', 'value', 60)
>>> cache.get('test')
```

### Stale data issues

- Check if signals are registered (check logs for "Invalidating cache")
- Verify cache keys match between set and invalidation
- Check TTL is appropriate for data volatility

### High memory usage

- Review TTL settings (reduce if too long)
- Check for cache key leaks
- Implement maxmemory-policy in Redis

### Slow responses

- Verify Redis is running and accessible
- Check for stampede issues (multiple requests computing same data)
- Monitor Redis latency

## Security Considerations

### Never Cache:

- Authentication tokens ❌
- User passwords ❌
- Payment information ❌
- Personal data (without encryption) ❌
- Session data ❌
- CSRF tokens ❌

### User-Aware Caching

Always include user ID when caching user-specific data:

```python
cache_key = f"user:{user.id}:recommendations"
```

### Cache Vary Headers

For authenticated endpoints, vary by Authorization:

```python
patch_vary_headers(response, ['Authorization', 'Cookie'])
```

## Migration from Development to Production

1. **Update Redis URL** in production environment
2. **Enable Redis authentication** if not already enabled
3. **Configure Redis persistence** (RDB or AOF)
4. **Set up monitoring** (Redis metrics + application logs)
5. **Test failover scenarios** (Redis down, network issues)
6. **Review TTL settings** based on traffic patterns
7. **Enable Redis Sentinel** for high availability

## Support & Maintenance

### Regular Tasks:

- Monitor cache hit rate weekly
- Review and optimize TTL settings monthly
- Clean up stale cache keys
- Update Redis version for security patches
- Review cache invalidation logs

### Emergency Procedures:

- **Redis down**: Application continues with degraded performance
- **Cache stampede**: Increase lock timeout or reduce TTL
- **Memory exhausted**: Flush cache or increase maxmemory
- **Stale data**: Manual cache clear + investigate invalidation logic

---

**Last Updated**: January 4, 2026
**Maintainer**: DevOps Team
**Questions**: See #caching-support Slack channel
