# OpenAPI Schema Documentation Examples

This file contains examples of how to enhance serializers with drf-spectacular documentation.

## Example 1: Product Serializer with Full Documentation

```python
from drf_spectacular.utils import extend_schema_serializer, OpenApiExample
from rest_framework import serializers

@extend_schema_serializer(
    examples=[
        OpenApiExample(
            'Product with Multi-Image URLs',
            description='Complete product example with multiple image URLs',
            value={
                'id': 1,
                'name': 'Premium Wireless Headphones',
                'slug': 'premium-wireless-headphones',
                'description': 'High-quality wireless headphones with noise cancellation',
                'short_description': 'Premium audio experience',
                'sku': 'WH-1000XM5',
                'price': '299.99',
                'discount_price': '249.99',
                'final_price': '249.99',
                'discount_percentage': 16.67,
                'stock_quantity': 50,
                'stock_status': 'IN_STOCK',
                'shipping_type': 'SHIP',
                'images': [
                    'https://example.com/images/headphones-front.jpg',
                    'https://example.com/images/headphones-side.jpg',
                    'https://example.com/images/headphones-back.jpg'
                ],
                'primary_image': 'https://example.com/images/headphones-front.jpg',
                'category': {
                    'id': 1,
                    'name': 'Electronics',
                    'slug': 'electronics'
                },
                'rating': 4.5,
                'num_reviews': 120,
                'is_featured': True,
                'is_trending': True
            },
            request_only=False,
            response_only=True,
        ),
        OpenApiExample(
            'Create Product Request',
            description='Example of creating a new product',
            value={
                'name': 'New Product',
                'description': 'Product description here',
                'price': '99.99',
                'stock_quantity': 100,
                'category_slug': 'electronics',
                'brand_id': 1,
                'images': [
                    'https://example.com/image1.jpg',
                    'https://example.com/image2.jpg'
                ],
                'shipping_type': 'SHIP'
            },
            request_only=True,
            response_only=False,
        ),
    ]
)
class ProductSerializer(serializers.ModelSerializer):
    """
    Product serializer with multiple image URL support.

    Products can have multiple images stored as URLs. The first image
    in the list is considered the primary image for display purposes.
    """
    # ... field definitions ...
```

## Example 2: Authentication Serializers

```python
from drf_spectacular.utils import extend_schema_serializer, OpenApiExample

@extend_schema_serializer(
    examples=[
        OpenApiExample(
            'User Login',
            description='Login with email and password to receive JWT tokens',
            value={
                'email': 'user@example.com',
                'password': 'securepassword123'
            },
            request_only=True,
        ),
        OpenApiExample(
            'Login Success Response',
            description='Successful login returns access and refresh tokens',
            value={
                'access': 'eyJ0eXAiOiJKV1QiLCJhbGc...',
                'refresh': 'eyJ0eXAiOiJKV1QiLCJhbGc...',
                'user': {
                    'id': 1,
                    'email': 'user@example.com',
                    'username': 'johndoe',
                    'first_name': 'John',
                    'last_name': 'Doe'
                }
            },
            response_only=True,
        ),
    ]
)
class UserLoginSerializer(serializers.Serializer):
    """Login serializer for JWT authentication."""
    email = serializers.EmailField()
    password = serializers.CharField(write_only=True)
```

## Example 3: View Documentation

```python
from drf_spectacular.utils import extend_schema, OpenApiParameter
from drf_spectacular.types import OpenApiTypes
from rest_framework import generics

class ProductListView(generics.ListAPIView):
    """
    List all products with filtering, search, and pagination.

    Supports filtering by category, price range, brand, and more.
    Results are cached for 10 minutes for optimal performance.
    """

    @extend_schema(
        summary='List Products',
        description='''
        Retrieve a paginated list of products.

        ## Features
        - Search by name, description
        - Filter by category, brand, price range
        - Sort by price, rating, date
        - Cached for 10 minutes

        ## Stock Status
        - `IN_STOCK`: Available for purchase
        - `OUT_OF_STOCK`: Not available
        - `LOW_STOCK`: Less than minimum threshold
        ''',
        parameters=[
            OpenApiParameter(
                name='category',
                type=OpenApiTypes.STR,
                location=OpenApiParameter.QUERY,
                description='Filter by category slug',
                required=False,
            ),
            OpenApiParameter(
                name='min_price',
                type=OpenApiTypes.FLOAT,
                location=OpenApiParameter.QUERY,
                description='Minimum price filter',
                required=False,
            ),
            OpenApiParameter(
                name='max_price',
                type=OpenApiTypes.FLOAT,
                location=OpenApiParameter.QUERY,
                description='Maximum price filter',
                required=False,
            ),
            OpenApiParameter(
                name='search',
                type=OpenApiTypes.STR,
                location=OpenApiParameter.QUERY,
                description='Search in product name and description',
                required=False,
            ),
            OpenApiParameter(
                name='ordering',
                type=OpenApiTypes.STR,
                location=OpenApiParameter.QUERY,
                description='Sort by: price, -price, rating, -rating, created_at',
                required=False,
            ),
        ],
        tags=['Products'],
    )
    def get(self, request, *args, **kwargs):
        return super().get(request, *args, **kwargs)
```

## Example 4: Payment Webhook Documentation

```python
from drf_spectacular.utils import extend_schema, OpenApiExample

class PaymentWebhookView(APIView):
    """Handle payment gateway webhooks."""

    @extend_schema(
        summary='Payment Webhook',
        description='''
        Receive webhook notifications from payment gateways.

        Supported gateways:
        - Stripe
        - Paystack
        - Flutterwave
        - Mobile Money (MoMo)

        The webhook signature is verified before processing.
        ''',
        request={
            'application/json': {
                'type': 'object',
                'properties': {
                    'event': {'type': 'string'},
                    'data': {'type': 'object'}
                }
            }
        },
        examples=[
            OpenApiExample(
                'Stripe Payment Success',
                value={
                    'event': 'payment_intent.succeeded',
                    'data': {
                        'id': 'pi_xxxxx',
                        'amount': 29999,
                        'currency': 'usd',
                        'status': 'succeeded'
                    }
                }
            )
        ],
        responses={
            200: {'description': 'Webhook processed successfully'},
            400: {'description': 'Invalid webhook signature or payload'},
        },
        tags=['Payments'],
    )
    def post(self, request, gateway):
        # ... implementation ...
```

## Example 5: Cart Operations

```python
@extend_schema_serializer(
    examples=[
        OpenApiExample(
            'Add to Cart',
            value={
                'product_id': 1,
                'quantity': 2,
                'variant': {
                    'color': 'Black',
                    'size': 'L'
                }
            },
            request_only=True,
        ),
        OpenApiExample(
            'Cart Response',
            value={
                'id': 1,
                'items': [
                    {
                        'id': 1,
                        'product': {
                            'id': 1,
                            'name': 'Premium Wireless Headphones',
                            'slug': 'premium-wireless-headphones',
                            'price': '299.99',
                            'images': ['https://example.com/image1.jpg']
                        },
                        'quantity': 2,
                        'subtotal': '599.98'
                    }
                ],
                'total': '599.98',
                'item_count': 2
            },
            response_only=True,
        ),
    ]
)
class CartSerializer(serializers.ModelSerializer):
    """Shopping cart with items and totals."""
    # ... fields ...
```

## Usage Instructions

1. **Import Required Utilities:**

```python
from drf_spectacular.utils import (
    extend_schema,
    extend_schema_serializer,
    OpenApiExample,
    OpenApiParameter,
    OpenApiResponse,
)
from drf_spectacular.types import OpenApiTypes
```

2. **For Serializers:**
   Use `@extend_schema_serializer` decorator with examples

3. **For Views:**
   Use `@extend_schema` decorator on view methods

4. **Generate Schema:**

```bash
python manage.py spectacular --color --file schema.yaml
python manage.py spectacular --color --file schema.json --format openapi-json
```

5. **Access Documentation:**

- Swagger UI: http://localhost:8000/api/docs/
- ReDoc: http://localhost:8000/api/redoc/
- OpenAPI Schema: http://localhost:8000/api/schema/

## Tips

1. **Use Examples Liberally:** Examples make your API much easier to understand
2. **Document Query Parameters:** Always document filters, search, and pagination
3. **Include Error Responses:** Document common error cases (400, 401, 403, 404)
4. **Tag Your Endpoints:** Use tags to group related endpoints
5. **Use Markdown:** Description fields support Markdown formatting
6. **Document Authentication:** Clearly indicate which endpoints require authentication
7. **Multi-Image Support:** Always show example arrays for image URLs

## Common Patterns

### List View with Filters

```python
@extend_schema(
    parameters=[
        OpenApiParameter('search', OpenApiTypes.STR, OpenApiParameter.QUERY),
        OpenApiParameter('ordering', OpenApiTypes.STR, OpenApiParameter.QUERY),
    ],
    tags=['Products']
)
```

### Create View

```python
@extend_schema(
    request=ProductSerializer,
    responses={201: ProductSerializer},
    tags=['Products']
)
```

### Update View

```python
@extend_schema(
    request=ProductSerializer,
    responses={200: ProductSerializer},
    tags=['Products']
)
```

### Delete View

```python
@extend_schema(
    responses={204: None},
    tags=['Products']
)
```
