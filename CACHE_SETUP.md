# Cache System Setup Guide

## Prerequisites

- Python 3.8+
- Django 4.2+
- Redis 5.0+
- django-redis 5.4+

## Installation Steps

### 1. Install Redis

#### Ubuntu/Debian:

```bash
sudo apt-get update
sudo apt-get install redis-server
sudo systemctl start redis
sudo systemctl enable redis
```

#### macOS:

```bash
brew install redis
brew services start redis
```

#### Windows:

Download from: https://github.com/microsoftarchive/redis/releases
Or use Docker:

```bash
docker run -d -p 6379:6379 --name redis redis:latest
```

#### Verify Installation:

```bash
redis-cli ping
# Should return: PONG
```

### 2. Install Python Dependencies

`django-redis` is already in requirements.txt. If not:

```bash
pip install django-redis==5.4.0
```

### 3. Configure Django Settings

Already configured in `config/settings/base.py`:

```python
CACHES = {
    "default": {
        "BACKEND": "django_redis.cache.RedisCache",
        "LOCATION": os.environ.get('REDIS_URL', 'redis://127.0.0.1:6379/1'),
        "OPTIONS": {
            "CLIENT_CLASS": "django_redis.client.DefaultClient",
            "PARSER_CLASS": "redis.connection.HiredisParser",
            "CONNECTION_POOL_KWARGS": {
                "max_connections": 50,
                "retry_on_timeout": True,
            },
            "SOCKET_CONNECT_TIMEOUT": 5,
            "SOCKET_TIMEOUT": 5,
            "COMPRESSOR": "django_redis.compressors.zlib.ZlibCompressor",
            "IGNORE_EXCEPTIONS": True,
        },
        "KEY_PREFIX": "ecommerce",
        "VERSION": 1,
        "TIMEOUT": 300,
    }
}
```

### 4. Set Environment Variables

Create/update `.env` file:

```bash
# Development
REDIS_URL=redis://127.0.0.1:6379/1

# Production with password
REDIS_URL=redis://:your_password@your_redis_host:6379/1
```

### 5. Run Migrations

```bash
python manage.py migrate
```

### 6. Test Cache Connection

```bash
python manage.py shell
```

```python
from django.core.cache import cache

# Test set
cache.set('test_key', 'test_value', 60)

# Test get
value = cache.get('test_key')
print(f"Cache value: {value}")  # Should print: Cache value: test_value

# Test delete
cache.delete('test_key')

# Verify it's deleted
value = cache.get('test_key')
print(f"After delete: {value}")  # Should print: After delete: None
```

### 7. Run the Application

```bash
python manage.py runserver
```

### 8. Verify Caching is Working

#### Check Application Logs:

Look for cache-related log messages:

```
Cache hit: product:detail:123
Cache miss: product:list
Invalidating product cache for: 123
```

#### Monitor Redis:

In another terminal:

```bash
redis-cli MONITOR
```

Make requests to cached endpoints:

```bash
curl http://localhost:8000/api/products/
```

You should see Redis commands in the monitor output.

#### Check Cache Keys:

```bash
redis-cli KEYS "*"
```

Should show keys like:

```
ecommerce:1:product:list
ecommerce:1:category:list
ecommerce:1:featured_products
```

## Production Setup

### 1. Configure Redis for Production

#### redis.conf settings:

```conf
# Security
requirepass your_strong_password
bind 127.0.0.1  # Or specific IP

# Memory management
maxmemory 2gb
maxmemory-policy allkeys-lru

# Persistence
save 900 1
save 300 10
save 60 10000
appendonly yes
appendfilename "appendonly.aof"

# Performance
tcp-keepalive 300
timeout 300
```

#### Restart Redis:

```bash
sudo systemctl restart redis
```

### 2. Update Production Environment Variables

```bash
# .env.production
REDIS_URL=redis://:your_password@your_redis_host:6379/1
```

### 3. Use Redis Sentinel (High Availability)

For production, set up Redis Sentinel for automatic failover:

```bash
# sentinel.conf
sentinel monitor mymaster 127.0.0.1 6379 2
sentinel down-after-milliseconds mymaster 5000
sentinel failover-timeout mymaster 10000
sentinel parallel-syncs mymaster 1
```

Update Django settings:

```python
CACHES = {
    "default": {
        "BACKEND": "django_redis.cache.RedisCache",
        "LOCATION": [
            "redis://sentinel1:26379",
            "redis://sentinel2:26379",
            "redis://sentinel3:26379",
        ],
        "OPTIONS": {
            "CLIENT_CLASS": "django_redis.client.SentinelClient",
            "SENTINEL_KWARGS": {
                "password": "sentinel_password"
            },
            "CONNECTION_POOL_KWARGS": {
                "service_name": "mymaster",
                "socket_connect_timeout": 5,
            }
        }
    }
}
```

### 4. Use Redis Cluster (Horizontal Scaling)

For high-traffic applications:

```python
CACHES = {
    "default": {
        "BACKEND": "django_redis.cache.RedisCache",
        "LOCATION": [
            "redis://node1:6379/1",
            "redis://node2:6379/1",
            "redis://node3:6379/1",
        ],
        "OPTIONS": {
            "CLIENT_CLASS": "django_redis.client.RedisClusterClient",
        }
    }
}
```

### 5. Docker Setup

#### docker-compose.yml:

```yaml
version: "3.8"

services:
  redis:
    image: redis:7-alpine
    container_name: ecommerce_redis
    ports:
      - "6379:6379"
    volumes:
      - redis_data:/data
    command: redis-server --appendonly yes --requirepass ${REDIS_PASSWORD}
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 30s
      timeout: 10s
      retries: 3

  backend:
    build: .
    depends_on:
      - redis
    environment:
      - REDIS_URL=redis://:${REDIS_PASSWORD}@redis:6379/1

volumes:
  redis_data:
```

#### .env:

```bash
REDIS_PASSWORD=your_secure_password
```

#### Start services:

```bash
docker-compose up -d
```

## Monitoring & Maintenance

### 1. Monitor Redis Performance

#### Install redis-cli monitoring tools:

```bash
# Real-time monitoring
redis-cli --stat

# Slow log
redis-cli SLOWLOG GET 10

# Memory usage
redis-cli INFO memory

# Connected clients
redis-cli CLIENT LIST
```

### 2. Set Up Alerts

Monitor these metrics:

- Memory usage (alert at 80%)
- Hit rate (alert if < 80%)
- Evicted keys (alert if increasing)
- Connected clients (alert if near max)

### 3. Regular Maintenance

#### Weekly:

- Check memory usage
- Review slow queries
- Verify cache hit rate

#### Monthly:

- Review and optimize TTL settings
- Clean up unused keys
- Update Redis version

#### Quarterly:

- Review cache strategy
- Optimize cache keys
- Test failover procedures

## Troubleshooting

### Issue: "Connection refused" error

**Solution:**

```bash
# Check if Redis is running
sudo systemctl status redis

# Start Redis
sudo systemctl start redis

# Check port
netstat -tuln | grep 6379
```

### Issue: Cache not working

**Solution:**

```bash
# Test Redis connection
redis-cli ping

# Test Django cache
python manage.py shell
>>> from django.core.cache import cache
>>> cache.set('test', 'value', 60)
>>> cache.get('test')
```

### Issue: Out of memory

**Solution:**

```bash
# Check current memory
redis-cli INFO memory

# Clear cache if needed
redis-cli FLUSHDB

# Update maxmemory in redis.conf
maxmemory 4gb
```

### Issue: Stale data

**Solution:**

1. Check signals are registered:

   ```bash
   grep "Invalidating cache" logs/django.log
   ```

2. Manually clear cache:

   ```python
   from django.core.cache import cache
   cache.clear()
   ```

3. Verify cache keys:
   ```bash
   redis-cli KEYS "*product*"
   ```

## Performance Tuning

### 1. Optimize Redis

```conf
# redis.conf
maxmemory-policy allkeys-lru  # Evict least recently used
tcp-backlog 511
timeout 300
tcp-keepalive 300
```

### 2. Optimize Django

```python
# settings.py
CACHES = {
    "default": {
        "OPTIONS": {
            "CONNECTION_POOL_KWARGS": {
                "max_connections": 100,  # Increase for high traffic
                "retry_on_timeout": True,
            },
            "COMPRESSOR": "django_redis.compressors.zlib.ZlibCompressor",
        }
    }
}
```

### 3. Monitor Cache Hit Rate

Add to views:

```python
import logging
logger = logging.getLogger(__name__)

def my_view(request):
    cache_key = 'my_data'
    data = cache.get(cache_key)

    if data:
        logger.info(f"Cache HIT: {cache_key}")
    else:
        logger.info(f"Cache MISS: {cache_key}")
        data = expensive_query()
        cache.set(cache_key, data, 300)

    return Response(data)
```

## Testing

### Run Tests

```bash
# All tests
python manage.py test core.tests.test_cache

# With pytest
pytest core/tests/test_cache.py -v --cov

# Specific test
python manage.py test core.tests.test_cache.CacheManagerTests.test_get_or_set_cache_hit
```

### Load Testing

```bash
# Install locust
pip install locust

# Create locustfile.py
# Run load test
locust -f locustfile.py
```

## Next Steps

1. ✅ Verify Redis is running
2. ✅ Test cache connection
3. ✅ Monitor cache hit rate
4. ✅ Review TTL settings
5. ✅ Set up production Redis (Sentinel/Cluster)
6. ✅ Configure monitoring alerts
7. ✅ Document cache strategy for team
8. ✅ Schedule regular maintenance

## Additional Resources

- Django Cache Framework: https://docs.djangoproject.com/en/4.2/topics/cache/
- django-redis: https://github.com/jazzband/django-redis
- Redis Documentation: https://redis.io/documentation
- Redis Best Practices: https://redis.io/topics/optimization

## Support

For issues or questions:

1. Check logs: `tail -f logs/django.log | grep -i cache`
2. Monitor Redis: `redis-cli MONITOR`
3. Review documentation: `CACHE_STRATEGY.md`
4. Contact: DevOps team

---

**Setup completed successfully! 🎉**

Your cache system is now ready for production use.
