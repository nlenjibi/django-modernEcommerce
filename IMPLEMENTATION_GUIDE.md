# 🚀 Implementation Guide - Next Steps

## Quick Start

### 1. **Register New Apps in Settings**

Add to `config/settings/base.py` (or your settings file) in `INSTALLED_APPS`:

```python
INSTALLED_APPS = [
    # ... existing apps ...
    'apps.wishlist',
    'apps.tags',
    # ... rest of apps ...
]
```

### 2. **Run Database Migrations**

```bash
# Create migration files
python manage.py makemigrations wishlist tags

# Apply migrations
python manage.py migrate

# Check for issues
python manage.py check
```

### 3. **Test the API**

```bash
# Start development server
python manage.py runserver

# Test endpoints
curl http://localhost:8000/api/wishlist/
curl http://localhost:8000/api/tags/
curl http://localhost:8000/api/products/products/{id}/images/
```

### 4. **Admin Interface**

Register new models in admin:

**`apps/wishlist/admin.py`:**

```python
from django.contrib import admin
from .models import Wishlist, WishlistActivity

@admin.register(Wishlist)
class WishlistAdmin(admin.ModelAdmin):
    list_display = ['user', 'product', 'added_at', 'is_in_stock']
    list_filter = ['added_at']
    search_fields = ['user__email', 'product__name']

@admin.register(WishlistActivity)
class WishlistActivityAdmin(admin.ModelAdmin):
    list_display = ['user', 'product', 'action', 'timestamp']
    list_filter = ['action', 'timestamp']
```

**`apps/tags/admin.py`:**

```python
from django.contrib import admin
from .models import Tag, ProductTag

@admin.register(Tag)
class TagAdmin(admin.ModelAdmin):
    list_display = ['name', 'slug', 'color', 'is_active']
    prepopulated_fields = {'slug': ('name',)}
    search_fields = ['name']

@admin.register(ProductTag)
class ProductTagAdmin(admin.ModelAdmin):
    list_display = ['product', 'tag', 'added_at']
    list_filter = ['added_at']
```

### 5. **API Testing Examples**

#### **Wishlist**

```bash
# Add to wishlist
curl -X POST http://localhost:8000/api/wishlist/ \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"product_id": "uuid-here"}'

# Get wishlist
curl http://localhost:8000/api/wishlist/ \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN"

# Wishlist count
curl http://localhost:8000/api/wishlist/count/ \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN"
```

#### **Tags**

```bash
# Create tag (admin)
curl -X POST http://localhost:8000/api/tags/ \
  -H "Authorization: Bearer ADMIN_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"name": "Premium", "description": "Premium products", "color": "#FFD700"}'

# Assign tag to product (admin)
curl -X POST http://localhost:8000/api/tags/products/{product_id}/tags/assign/ \
  -H "Authorization: Bearer ADMIN_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"tag_id": "uuid-here"}'

# Get products by tag
curl http://localhost:8000/api/tags/{tag-slug}/products/
```

#### **Product Images**

```bash
# Upload image (admin)
curl -X POST http://localhost:8000/api/products/products/{product_id}/images/ \
  -H "Authorization: Bearer ADMIN_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"image_url": "https://cdn.example.com/image.jpg", "alt_text": "Product image", "is_primary": false}'

# Set primary image (admin)
curl -X POST http://localhost:8000/api/products/products/{product_id}/images/{image_id}/set-primary/ \
  -H "Authorization: Bearer ADMIN_TOKEN"

# Bulk upload (admin)
curl -X POST http://localhost:8000/api/products/products/{product_id}/images/bulk-upload/ \
  -H "Authorization: Bearer ADMIN_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"images": [
    {"image_url": "https://cdn.example.com/1.jpg", "alt_text": "Image 1"},
    {"image_url": "https://cdn.example.com/2.jpg", "alt_text": "Image 2"}
  ]}'
```

#### **Password Management**

```bash
# Forgot password
curl -X POST http://localhost:8000/api/auth/forgot-password/ \
  -H "Content-Type: application/json" \
  -d '{"email": "user@example.com"}'

# Reset password
curl -X POST http://localhost:8000/api/auth/reset-password/ \
  -H "Content-Type: application/json" \
  -d '{"uid": "uid-from-email", "token": "token-from-email", "password": "newpassword123"}'

# Change password
curl -X PUT http://localhost:8000/api/auth/change-password/ \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"current_password": "oldpass", "new_password": "newpass"}'

# Refresh token
curl -X POST http://localhost:8000/api/auth/refresh/ \
  -H "Content-Type: application/json" \
  -d '{"refresh": "your-refresh-token"}'
```

---

## 🔧 Configuration Requirements

### **Environment Variables**

Ensure these are set in your `.env` or settings:

```bash
# Email Configuration (for password reset)
EMAIL_BACKEND=django.core.mail.backends.smtp.EmailBackend
EMAIL_HOST=smtp.gmail.com
EMAIL_PORT=587
EMAIL_USE_TLS=True
EMAIL_HOST_USER=your-email@gmail.com
EMAIL_HOST_PASSWORD=your-app-password
DEFAULT_FROM_EMAIL=noreply@yourdomain.com

# Frontend URL (for email links)
FRONTEND_URL=http://localhost:3000

# JWT Settings
SIMPLE_JWT = {
    'ACCESS_TOKEN_LIFETIME': timedelta(minutes=15),
    'REFRESH_TOKEN_LIFETIME': timedelta(days=7),
    'ROTATE_REFRESH_TOKENS': True,
    'BLACKLIST_AFTER_ROTATION': True,
}
```

### **Required Packages**

Ensure these are in `requirements.txt`:

```txt
Django>=4.2.0
djangorestframework>=3.14.0
djangorestframework-simplejwt>=5.2.0
django-filter>=23.2
django-cors-headers>=4.0.0
drf-yasg>=1.21.0
```

---

## 📊 **Database Schema Updates**

### **New Tables Created:**

1. `wishlist_wishlist` - User wishlist items
2. `wishlist_wishlistactivity` - Wishlist action tracking
3. `tags_tag` - Product tags
4. `tags_producttag` - Product-tag relationships

### **Enhanced Tables:**

- `products_productimage` - Already existed, now fully utilized

---

## ⚠️ **Common Issues & Solutions**

### **Issue: Import Errors**

```python
# Solution: Ensure apps are in INSTALLED_APPS
INSTALLED_APPS = [
    ...
    'apps.wishlist',
    'apps.tags',
]
```

### **Issue: Migration Errors**

```bash
# Solution: Create migrations for new models
python manage.py makemigrations wishlist tags
python manage.py migrate
```

### **Issue: 404 on New Endpoints**

```python
# Solution: Verify config/urls.py includes new apps
urlpatterns = [
    ...
    path('api/wishlist/', include('apps.wishlist.urls')),
    path('api/tags/', include('apps.tags.urls')),
]
```

### **Issue: Permission Denied**

```python
# Solution: Ensure user is authenticated for protected endpoints
# Check JWT token is valid and not expired
# Use /api/auth/refresh/ to get new token
```

---

## 🎯 **Frontend Integration Checklist**

### **Wishlist Integration**

- [ ] Add wishlist icon to product cards
- [ ] Show wishlist count in navigation badge
- [ ] Create wishlist page showing all items
- [ ] Add "Move to Cart" button (only for in-stock)
- [ ] Disable wishlist button for out-of-stock products

### **Product Images Integration**

- [ ] Display primary image in product cards
- [ ] Show image gallery in product detail page
- [ ] Implement image carousel/slider
- [ ] Add image zoom on hover
- [ ] Show all images with proper ordering

### **Tags Integration**

- [ ] Display tags on product cards
- [ ] Create tag filter/navigation
- [ ] Show products by tag page
- [ ] Add tag badges with colors

### **Stock Management**

- [ ] Show "Out of Stock" badge
- [ ] Disable "Add to Cart" for out-of-stock
- [ ] Disable "Add to Wishlist" for out-of-stock
- [ ] Show in-stock/out-of-stock status clearly

---

## 📈 **Performance Optimization**

### **Caching**

```python
from django.core.cache import cache

# Cache featured products
cache.set('featured_products', products, 300)  # 5 minutes

# Cache tags
cache.set('all_tags', tags, 600)  # 10 minutes
```

### **Database Optimization**

```python
# Use select_related for foreign keys
Wishlist.objects.select_related('user', 'product')

# Use prefetch_related for reverse relations
Product.objects.prefetch_related('images', 'product_tags')

# Add database indexes (already done in models)
```

---

## ✅ **Deployment Checklist**

- [ ] Run `python manage.py check --deploy`
- [ ] Set `DEBUG = False` in production
- [ ] Configure ALLOWED_HOSTS
- [ ] Set up proper CORS origins
- [ ] Configure static file serving
- [ ] Set up database backups
- [ ] Enable HTTPS
- [ ] Configure email backend
- [ ] Set strong SECRET_KEY
- [ ] Review security settings
- [ ] Test all new endpoints
- [ ] Run integration tests
- [ ] Load test critical endpoints

---

## 🎉 **Success Criteria**

Your implementation is successful when:

✅ All migrations run without errors  
✅ All endpoints return valid responses  
✅ Authentication works (login, logout, refresh)  
✅ Wishlist operations work (add, remove, count)  
✅ Tags display and filter correctly  
✅ Product images load and display properly  
✅ Out-of-stock validation works  
✅ Admin can manage all resources  
✅ No console errors in development  
✅ API documentation (Swagger) loads

---

## 📚 **Additional Resources**

- **API Documentation:** `/swagger/` or `/redoc/`
- **Validation Report:** `API_VALIDATION_REPORT.md`
- **API Design Doc:** `BACKEND_API_DESIGN.md`
- **Architecture:** `ARCHITECTURE.md`

---

**Need Help?** Check the validation report for detailed endpoint specifications and business rules.

---

_Implementation Guide - January 4, 2026_
