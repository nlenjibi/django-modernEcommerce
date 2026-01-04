# Cache System Quick Reference

## Quick Start

### 1. Check Redis Connection

```bash
redis-cli ping  # Should return PONG
```

### 2. Test Django Cache

```python
from django.core.cache import cache
cache.set('test', 'works', 60)
print(cache.get('test'))  # Should print 'works'
```

## Common Tasks

### Cache a View

```python
from django.utils.decorators import method_decorator
from django.views.decorators.cache import cache_page

class MyView(APIView):
    @method_decorator(cache_page(60 * 10))  # 10 minutes
    def get(self, request):
        return Response(data)
```

### Cache a Function Result

```python
from core.cache_utils import cache_result

@cache_result(timeout=300, key_prefix='my_data')
def get_expensive_data():
    return expensive_query()
```

### Cache a Database Query

```python
from core.cache_utils import CacheManager, CacheKeyBuilder

cache_key = CacheKeyBuilder.build('product', 'featured')
data = CacheManager.get_or_set(
    cache_key,
    lambda: Product.objects.filter(featured=True),
    timeout=300
)
```

### Invalidate Cache

```python
from core.cache_utils import CacheManager

# By pattern
CacheManager.delete_pattern('product:*')

# Specific key
cache.delete('product:detail:123')

# Multiple namespaces
CacheManager.invalidate_related('product', 'category')
```

## Cache TTL Settings

```python
from django.conf import settings

settings.CACHE_TTL['SHORT']    # 5 minutes
settings.CACHE_TTL['MEDIUM']   # 15 minutes
settings.CACHE_TTL['LONG']     # 1 hour
settings.CACHE_TTL['DAY']      # 24 hours
```

## What to Cache ✅

- Product listings (10 min)
- Product details (10 min)
- Categories (15 min)
- Promotions (5 min)
- Homepage sections (5 min)
- Search results (10 min)
- Analytics summaries (10 min)

## What NOT to Cache ❌

- Cart data
- Checkout process
- Payments
- Webhooks
- Authentication
- User profiles
- Admin actions

## Monitor Cache

### Check Redis Keys

```bash
redis-cli KEYS "*product*"
```

### Check Memory Usage

```bash
redis-cli INFO memory
```

### Monitor Commands

```bash
redis-cli MONITOR
```

## Troubleshooting

| Issue             | Solution                                        |
| ----------------- | ----------------------------------------------- |
| Stale data        | Check signal registration, verify cache keys    |
| Cache not working | Verify Redis is running, check REDIS_URL        |
| High memory       | Reduce TTL, check for key leaks                 |
| Slow responses    | Check Redis latency, verify stampede protection |

## Emergency Commands

### Clear All Cache

```python
from django.core.cache import cache
cache.clear()
```

### Clear Specific Pattern

```bash
redis-cli --scan --pattern "product:*" | xargs redis-cli DEL
```

### Flush Redis Database

```bash
redis-cli FLUSHDB  # Current DB only
redis-cli FLUSHALL  # All databases
```

## Key Files

- Config: `config/settings/base.py` (CACHES)
- Utils: `core/cache_utils.py`
- Middleware: `core/middleware.py`
- Signals: `core/cache_signals.py`
- Tests: `core/tests/test_cache.py`
- Docs: `CACHE_STRATEGY.md`

## Environment Variables

```bash
REDIS_URL=redis://localhost:6379/1
```

## Support

- Logs: Check Django logs for "Cache hit" / "Cache miss"
- Monitoring: Redis INFO, application metrics
- Documentation: CACHE_STRATEGY.md
