# 📘 API Documentation Guide

Complete guide to accessing and using the OpenAPI/Swagger documentation for the Django E-Commerce API.

---

## 📍 Documentation Endpoints

### Live Documentation UIs

| Interface          | URL            | Description                                        |
| ------------------ | -------------- | -------------------------------------------------- |
| **Swagger UI**     | `/api/docs/`   | Interactive API explorer with "Try it out" feature |
| **ReDoc**          | `/api/redoc/`  | Clean, responsive API documentation                |
| **OpenAPI Schema** | `/api/schema/` | Raw OpenAPI 3.0 schema (JSON/YAML)                 |
| Legacy Swagger     | `/swagger/`    | Backward compatibility (drf-yasg)                  |

### Local Development

```
http://localhost:8000/api/docs/       # Swagger UI
http://localhost:8000/api/redoc/      # ReDoc
http://localhost:8000/api/schema/     # OpenAPI Schema
```

### Production

```
https://api.yourdomain.com/api/docs/
https://api.yourdomain.com/api/redoc/
https://api.yourdomain.com/api/schema/
```

---

## 🚀 Quick Start

### 1. Generate OpenAPI Schema Files

```bash
# Generate YAML schema
python manage.py spectacular --color --file swagger.yaml

# Generate JSON schema
python manage.py spectacular --format openapi-json --file swagger.json

# With Docker
docker-compose exec web python manage.py spectacular --file schema.yaml
docker-compose exec web python manage.py spectacular --format openapi-json --file schema.json
```

### 2. Access Swagger UI

1. Start your Django server
2. Navigate to `http://localhost:8000/api/docs/`
3. Explore available endpoints
4. Try API calls directly in the browser

### 3. Authenticate in Swagger

#### Option 1: Using Swagger UI

1. Click **"Authorize"** button (top right)
2. Enter: `Bearer <your_access_token>`
3. Click **"Authorize"**
4. Now you can test protected endpoints

#### Option 2: Get Token First

```bash
# Login to get token
curl -X POST http://localhost:8000/api/auth/login/ \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "yourpassword"
  }'

# Response includes access token
{
  "access": "eyJ0eXAiOiJKV1QiLCJhbGc...",
  "refresh": "eyJ0eXAiOiJKV1QiLCJhbGc...",
  "user": {...}
}

# Use the access token in Swagger UI
```

---

## 📚 API Structure

### Authentication Endpoints

```
POST   /api/auth/register/              Register new user
POST   /api/auth/login/                 Login and get JWT tokens
POST   /api/auth/logout/                Logout user
POST   /api/auth/refresh/               Refresh access token
GET    /api/auth/profile/               Get user profile
PUT    /api/auth/profile/               Update user profile
POST   /api/auth/password/change/       Change password
POST   /api/auth/password/reset/        Request password reset
POST   /api/auth/password/reset/confirm/ Confirm password reset
```

### Product Endpoints

```
GET    /api/products/                   List all products (paginated)
POST   /api/products/                   Create product (admin)
GET    /api/products/{slug}/            Get product details
PUT    /api/products/{slug}/            Update product (admin)
DELETE /api/products/{slug}/            Delete product (admin)
GET    /api/products/featured/          Get featured products
GET    /api/products/trending/          Get trending products
GET    /api/products/search/            Search products
```

### Category Endpoints

```
GET    /api/categories/                 List all categories
POST   /api/categories/                 Create category (admin)
GET    /api/categories/{slug}/          Get category details
PUT    /api/categories/{slug}/          Update category (admin)
DELETE /api/categories/{slug}/          Delete category (admin)
GET    /api/categories/{slug}/products/ Get products in category
```

### Cart Endpoints

```
GET    /api/cart/                       Get user's cart
POST   /api/cart/add/                   Add item to cart
PUT    /api/cart/update/{item_id}/      Update cart item quantity
DELETE /api/cart/remove/{item_id}/      Remove item from cart
DELETE /api/cart/clear/                 Clear entire cart
```

### Wishlist Endpoints

```
GET    /api/wishlist/                   Get user's wishlist
POST   /api/wishlist/add/               Add item to wishlist
DELETE /api/wishlist/remove/{item_id}/  Remove from wishlist
```

### Order Endpoints

```
GET    /api/orders/                     List user's orders
POST   /api/orders/                     Create new order
GET    /api/orders/{id}/                Get order details
PUT    /api/orders/{id}/cancel/         Cancel order
GET    /api/orders/{id}/track/          Track order status
```

### Payment Endpoints

```
POST   /api/payments/stripe/create/     Create Stripe payment intent
POST   /api/payments/paystack/verify/   Verify Paystack payment
POST   /api/payments/flutterwave/verify/ Verify Flutterwave payment
POST   /api/payments/webhooks/stripe/   Stripe webhook handler
POST   /api/payments/webhooks/paystack/ Paystack webhook handler
```

### Review Endpoints

```
GET    /api/reviews/                    List reviews
POST   /api/reviews/                    Create review
GET    /api/reviews/{id}/               Get review details
PUT    /api/reviews/{id}/               Update review
DELETE /api/reviews/{id}/               Delete review
POST   /api/reviews/{id}/helpful/       Mark review as helpful
```

### Delivery Endpoints

```
GET    /api/delivery/addresses/         List user's addresses
POST   /api/delivery/addresses/         Create address
GET    /api/delivery/addresses/{id}/    Get address details
PUT    /api/delivery/addresses/{id}/    Update address
DELETE /api/delivery/addresses/{id}/    Delete address
GET    /api/delivery/shipping-methods/  List shipping methods
```

### Analytics Endpoints (Admin Only)

```
GET    /api/analytics/dashboard/        Dashboard statistics
GET    /api/analytics/sales/            Sales analytics
GET    /api/analytics/products/         Product performance
GET    /api/analytics/customers/        Customer analytics
GET    /api/analytics/revenue/          Revenue reports
```

---

## 🔍 Search & Filtering

### Product Search

```bash
# Search by name/description
GET /api/products/?search=wireless+headphones

# Filter by category
GET /api/products/?category=electronics

# Filter by price range
GET /api/products/?min_price=100&max_price=500

# Filter by brand
GET /api/products/?brand_id=1

# Filter by availability
GET /api/products/?in_stock=true

# Multiple filters
GET /api/products/?category=electronics&min_price=100&max_price=500&search=wireless

# Sort results
GET /api/products/?ordering=-price          # Price high to low
GET /api/products/?ordering=price           # Price low to high
GET /api/products/?ordering=-rating         # Highest rated first
GET /api/products/?ordering=-created_at     # Newest first
```

### Pagination

```bash
# Default: 20 items per page
GET /api/products/

# Custom page size
GET /api/products/?page_size=50

# Navigate pages
GET /api/products/?page=2

# Response includes pagination info:
{
  "count": 150,
  "next": "http://localhost:8000/api/products/?page=3",
  "previous": "http://localhost:8000/api/products/?page=1",
  "results": [...]
}
```

---

## 📋 Example Requests

### 1. Register User

```bash
curl -X POST http://localhost:8000/api/auth/register/ \
  -H "Content-Type: application/json" \
  -d '{
    "email": "newuser@example.com",
    "username": "newuser",
    "password": "SecurePass123!",
    "password_confirm": "SecurePass123!",
    "first_name": "John",
    "last_name": "Doe"
  }'
```

### 2. Login and Get Token

```bash
curl -X POST http://localhost:8000/api/auth/login/ \
  -H "Content-Type: application/json" \
  -d '{
    "email": "newuser@example.com",
    "password": "SecurePass123!"
  }'

# Response:
{
  "access": "eyJ0eXAiOiJKV1Q...",
  "refresh": "eyJ0eXAiOiJKV1Q...",
  "user": {
    "id": 1,
    "email": "newuser@example.com",
    "username": "newuser"
  }
}
```

### 3. Get Products (Authenticated)

```bash
curl -X GET http://localhost:8000/api/products/ \
  -H "Authorization: Bearer eyJ0eXAiOiJKV1Q..."
```

### 4. Create Product (Admin)

```bash
curl -X POST http://localhost:8000/api/products/ \
  -H "Authorization: Bearer <admin_token>" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Premium Wireless Headphones",
    "description": "High-quality noise-canceling headphones",
    "price": "299.99",
    "stock_quantity": 50,
    "category_slug": "electronics",
    "brand_id": 1,
    "images": [
      "https://example.com/image1.jpg",
      "https://example.com/image2.jpg"
    ],
    "shipping_type": "SHIP"
  }'
```

### 5. Add to Cart

```bash
curl -X POST http://localhost:8000/api/cart/add/ \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{
    "product_id": 1,
    "quantity": 2
  }'
```

### 6. Create Order

```bash
curl -X POST http://localhost:8000/api/orders/ \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{
    "delivery_address_id": 1,
    "payment_method": "stripe",
    "notes": "Please deliver between 9am-5pm"
  }'
```

### 7. Create Payment Intent (Stripe)

```bash
curl -X POST http://localhost:8000/api/payments/stripe/create/ \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{
    "order_id": 123,
    "amount": 29999,
    "currency": "usd"
  }'
```

---

## 🧪 Testing with Postman

### Import OpenAPI Schema

1. Open Postman
2. Click **Import**
3. Choose **Link** tab
4. Enter: `http://localhost:8000/api/schema/`
5. Click **Continue** → **Import**
6. All endpoints are now available in Postman

### Set Up Environment Variables

```json
{
  "base_url": "http://localhost:8000",
  "access_token": "",
  "refresh_token": ""
}
```

### Authorization Setup

1. Go to Collection Settings
2. Authorization tab
3. Type: Bearer Token
4. Token: `{{access_token}}`
5. Save

---

## 📊 Response Formats

### Success Response

```json
{
  "id": 1,
  "name": "Product Name",
  "slug": "product-name",
  "price": "99.99",
  "images": [
    "https://example.com/image1.jpg",
    "https://example.com/image2.jpg"
  ],
  "category": {
    "id": 1,
    "name": "Electronics",
    "slug": "electronics"
  }
}
```

### Error Response

```json
{
  "detail": "Error message here",
  "code": "error_code"
}
```

### Validation Error

```json
{
  "field_name": ["This field is required."],
  "another_field": ["Ensure this value is greater than 0."]
}
```

---

## 🔐 Authentication

### JWT Token Flow

1. **Login** → Receive `access` and `refresh` tokens
2. **Use Access Token** → Include in Authorization header
3. **Token Expires** → Use refresh token to get new access token
4. **Refresh Expires** → User must login again

### Token Lifetimes

- **Access Token**: 1 hour
- **Refresh Token**: 7 days

### Refresh Token

```bash
curl -X POST http://localhost:8000/api/auth/refresh/ \
  -H "Content-Type: application/json" \
  -d '{
    "refresh": "your-refresh-token-here"
  }'

# Response:
{
  "access": "new-access-token"
}
```

---

## 🎨 Schema Customization

To enhance documentation for specific endpoints, use `drf-spectacular` decorators in your views:

```python
from drf_spectacular.utils import extend_schema, OpenApiParameter, OpenApiExample

@extend_schema(
    summary='List Products',
    description='Get paginated list of products with filtering',
    parameters=[
        OpenApiParameter('category', str, description='Filter by category slug'),
        OpenApiParameter('min_price', float, description='Minimum price'),
    ],
    examples=[
        OpenApiExample(
            'Product Response',
            value={'id': 1, 'name': 'Product', 'price': '99.99'},
            response_only=True,
        )
    ],
    tags=['Products'],
)
def list(self, request):
    # ... implementation
```

Refer to [OPENAPI_SCHEMA_EXAMPLES.md](OPENAPI_SCHEMA_EXAMPLES.md) for detailed examples.

---

## 🔧 Configuration

### Spectacular Settings

Located in `config/settings/base.py`:

```python
SPECTACULAR_SETTINGS = {
    'TITLE': 'Modern E-Commerce API',
    'VERSION': '1.0.0',
    'DESCRIPTION': '...',
    # ... more settings
}
```

### REST Framework Settings

```python
REST_FRAMEWORK = {
    'DEFAULT_SCHEMA_CLASS': 'drf_spectacular.openapi.AutoSchema',
    # ... other settings
}
```

---

## 📦 Generating Client SDKs

Use the OpenAPI schema to generate client libraries:

### JavaScript/TypeScript

```bash
npx openapi-generator-cli generate \
  -i http://localhost:8000/api/schema/ \
  -g typescript-axios \
  -o ./client-sdk
```

### Python

```bash
openapi-generator-cli generate \
  -i http://localhost:8000/api/schema/ \
  -g python \
  -o ./python-client
```

### Other Languages

OpenAPI Generator supports 50+ languages including:

- Java
- PHP
- Ruby
- Go
- Swift
- Kotlin
- And more...

---

## 🐛 Troubleshooting

### Schema Not Updating

```bash
# Clear cache
docker-compose exec web python manage.py clear_cache

# Restart server
docker-compose restart web
```

### Authentication Not Working in Swagger

1. Ensure you're using the correct token format: `Bearer <token>`
2. Check token hasn't expired
3. Verify user has necessary permissions

### Endpoints Not Appearing

1. Check URL routing is correct
2. Verify views are properly registered
3. Ensure `DEFAULT_SCHEMA_CLASS` is set in settings

---

## 📚 Additional Resources

- [DRF Spectacular Documentation](https://drf-spectacular.readthedocs.io/)
- [OpenAPI Specification](https://swagger.io/specification/)
- [Swagger UI Documentation](https://swagger.io/tools/swagger-ui/)
- [ReDoc Documentation](https://redocly.com/docs/redoc/)

---

**Last Updated**: January 4, 2026
