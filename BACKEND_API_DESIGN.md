# E-Commerce Backend API Design

## Overview

This document outlines the complete REST API design for the e-commerce application backend. The API is designed to support a full-featured e-commerce platform with user authentication, product management, shopping cart, orders, reviews, admin dashboard, and delivery management.

## Base URL

```
http://localhost:8080/api/v1
```

## Authentication

The API uses JWT (JSON Web Tokens) with a dual-token strategy for enhanced security:

- **Access Token**: Short-lived (15-30 minutes), used for API authorization
- **Refresh Token**: Long-lived (7-30 days), used to obtain new access tokens

All protected endpoints require the access token in the Authorization header:

```
Authorization: Bearer <access_token>
```

### Token Refresh Flow

1. Client receives both access_token and refresh_token on login/register
2. Client stores both tokens securely (access_token in memory, refresh_token in httpOnly cookie or secure storage)
3. When access_token expires, client uses refresh_token to get new tokens
4. If refresh_token is expired/invalid, user must login again

## API Endpoints

### 1. Authentication & Users

#### 🔹 Endpoint

POST /api/v1/auth/register

#### 🔹 Description

Register a new user account with email, password, and basic profile information.

#### 🔹 Auth Required

Public

#### 🔹 Request JSON

```json
{
  "firstName": "John",
  "lastName": "Doe",
  "email": "user@example.com",
  "password": "password123",
  "phone": "+1234567890"
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "User registered successfully",
  "user": {
    "id": 1,
    "firstName": "John",
    "lastName": "Doe",
    "email": "user@example.com",
    "phone": "+1234567890",
    "role": "CUSTOMER",
    "isActive": true,
    "createdAt": "2024-01-01T00:00:00Z"
  },
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "expiresIn": 900
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Email already exists",
  "errors": {
    "email": "User with this email already exists"
  }
}
```

#### 🔹 Frontend Usage Notes

- Store accessToken in memory, refreshToken in secure storage
- Redirect to email verification if required
- Handle validation errors by displaying field-specific messages

#### 🔹 Endpoint

POST /api/v1/auth/login

#### 🔹 Description

Authenticate user with email and password, return JWT tokens.

#### 🔹 Auth Required

Public

#### 🔹 Request JSON

```json
{
  "email": "user@example.com",
  "password": "password123"
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Login successful",
  "user": {
    "id": 1,
    "firstName": "John",
    "lastName": "Doe",
    "email": "user@example.com",
    "role": "CUSTOMER"
  },
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "expiresIn": 900
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Invalid credentials"
}
```

#### 🔹 Frontend Usage Notes

- Store tokens securely as above
- Set user context in app state
- Redirect to dashboard/home page

#### 🔹 Endpoint

POST /api/v1/auth/refresh

#### 🔹 Description

Refresh access token using refresh token.

#### 🔹 Auth Required

Public (with refresh token)

#### 🔹 Request JSON

```json
{
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "expiresIn": 900
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Invalid refresh token"
}
```

#### 🔹 Frontend Usage Notes

- Automatically call this when access token expires
- Update stored tokens
- Handle logout if refresh fails

#### 🔹 Endpoint

POST /api/v1/auth/logout

#### 🔹 Description

Logout user and invalidate tokens.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

```json
{}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Logged out successfully"
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Invalid token"
}
```

#### 🔹 Frontend Usage Notes

- Clear all stored tokens
- Reset user context
- Redirect to login page

#### 🔹 Endpoint

POST /api/v1/auth/forgot-password

#### 🔹 Description

Send password reset email to user.

#### 🔹 Auth Required

Public

#### 🔹 Request JSON

```json
{
  "email": "user@example.com"
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Password reset email sent"
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "User not found"
}
```

#### 🔹 Frontend Usage Notes

- Show success message
- Redirect to reset password page with token

#### 🔹 Endpoint

POST /api/v1/auth/reset-password

#### 🔹 Description

Reset user password using reset token.

#### 🔹 Auth Required

Public

#### 🔹 Request JSON

```json
{
  "token": "reset_token_here",
  "password": "newpassword123"
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Password reset successfully"
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Invalid or expired token"
}
```

#### 🔹 Frontend Usage Notes

- Validate password strength
- Redirect to login page

#### 🔹 Endpoint

PUT /api/v1/auth/change-password

#### 🔹 Description

Change authenticated user's password.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

```json
{
  "currentPassword": "oldpassword123",
  "newPassword": "newpassword123"
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Password changed successfully"
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Current password is incorrect"
}
```

#### 🔹 Frontend Usage Notes

- Require current password confirmation
- Show success message

#### 🔹 Endpoint

GET /api/v1/auth/profile

#### 🔹 Description

Get current user profile information.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "user": {
    "id": 1,
    "firstName": "John",
    "lastName": "Doe",
    "email": "user@example.com",
    "phone": "+1234567890",
    "avatar": "avatar.jpg",
    "role": "CUSTOMER",
    "isActive": true,
    "createdAt": "2024-01-01T00:00:00Z"
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "User not found"
}
```

#### 🔹 Frontend Usage Notes

- Display user info in profile page
- Allow editing of certain fields

#### 🔹 Endpoint

PUT /api/v1/auth/profile

#### 🔹 Description

Update current user profile information.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

```json
{
  "firstName": "John",
  "lastName": "Doe",
  "phone": "+1234567890"
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Profile updated successfully",
  "user": {
    /* updated user object */
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Validation error",
  "errors": {
    "phone": "Invalid phone number format"
  }
}
```

#### 🔹 Frontend Usage Notes

- Update local user state
- Show success message

### 2. Categories

#### 🔹 Endpoint

POST /api/v1/categories

#### 🔹 Description

Create a new product category (Admin only).

#### 🔹 Auth Required

Admin

#### 🔹 Request JSON

```json
{
  "name": "Electronics",
  "description": "Electronic devices and gadgets",
  "parentId": null,
  "image": "category-image.jpg",
  "isActive": true
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Category created successfully",
  "category": {
    "id": 1,
    "name": "Electronics",
    "slug": "electronics",
    "description": "Electronic devices and gadgets",
    "parentId": null,
    "image": "category-image.jpg",
    "isActive": true,
    "createdAt": "2024-01-01T00:00:00Z"
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Category name already exists"
}
```

#### 🔹 Frontend Usage Notes

- Admin panel: Add to category management
- Refresh category list after creation

#### 🔹 Endpoint

PUT /api/v1/categories/{id}

#### 🔹 Description

Update an existing category (Admin only).

#### 🔹 Auth Required

Admin

#### 🔹 Request JSON

```json
{
  "name": "Electronics & Gadgets",
  "description": "Updated description",
  "isActive": true
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Category updated successfully",
  "category": {
    /* updated category object */
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Category not found"
}
```

#### 🔹 Frontend Usage Notes

- Admin panel: Update category form
- Refresh category data

#### 🔹 Endpoint

DELETE /api/v1/categories/{id}

#### 🔹 Description

Delete a category (Admin only).

#### 🔹 Auth Required

Admin

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Category deleted successfully"
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Cannot delete category with products"
}
```

#### 🔹 Frontend Usage Notes

- Confirm deletion
- Remove from category list

#### 🔹 Endpoint

GET /api/v1/categories

#### 🔹 Description

Get all categories with optional filtering.

#### 🔹 Auth Required

Public

#### 🔹 Request JSON

N/A (Query params: ?parentId=1&isActive=true)

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "categories": [
    {
      "id": 1,
      "name": "Electronics",
      "slug": "electronics",
      "description": "Electronic devices",
      "parentId": null,
      "image": "electronics.jpg",
      "isActive": true,
      "subcategories": [
        {
          "id": 2,
          "name": "Smartphones",
          "slug": "smartphones",
          "parentId": 1
        }
      ]
    }
  ],
  "total": 1
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "No categories found"
}
```

#### 🔹 Frontend Usage Notes

- Display category navigation
- Build category tree structure

#### 🔹 Endpoint

GET /api/v1/categories/featured

#### 🔹 Description

Get featured categories (limit 6).

#### 🔹 Auth Required

Public

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "categories": [
    /* array of 6 featured categories */
  ]
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "No featured categories"
}
```

#### 🔹 Frontend Usage Notes

- Display on homepage
- Cache for performance

#### 🔹 Endpoint

GET /api/v1/categories/{id}

#### 🔹 Description

Get category details by ID.

#### 🔹 Auth Required

Public

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "category": {
    "id": 1,
    "name": "Electronics",
    "description": "Electronic devices",
    "image": "electronics.jpg",
    "subcategories": [],
    "products": [
      /* paginated products */
    ]
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Category not found"
}
```

#### 🔹 Frontend Usage Notes

- Display category page with products
- Show subcategories

### 3. Products

#### 🔹 Endpoint

POST /api/v1/products

#### 🔹 Description

Create a new product (Admin only).

#### 🔹 Auth Required

Admin

#### 🔹 Request JSON

```json
{
  "name": "iPhone 15",
  "description": "Latest iPhone model",
  "price": 999.99,
  "originalPrice": 1199.99,
  "categoryId": 1,
  "sku": "IPH15-128",
  "stock": 100,
  "stockStatus": "IN_STOCK",
  "fulfillmentType": "SHIPPED",
  "condition": "NEW",
  "images": ["image1.jpg", "image2.jpg"],
  "tags": ["smartphone", "apple"],
  "isActive": true,
  "featured": true
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Product created successfully",
  "product": {
    /* product object */
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Validation error",
  "errors": {
    "sku": "SKU already exists"
  }
}
```

#### 🔹 Frontend Usage Notes

- Admin panel: Product creation form
- Handle file uploads for images

#### 🔹 Endpoint

PUT /api/v1/products/{id}

#### 🔹 Description

Update an existing product (Admin only).

#### 🔹 Auth Required

Admin

#### 🔹 Request JSON

```json
{
  "name": "iPhone 15 Pro",
  "price": 1099.99,
  "stock": 50
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Product updated successfully",
  "product": {
    /* updated product */
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Product not found"
}
```

#### 🔹 Frontend Usage Notes

- Admin panel: Product edit form
- Update product list

#### 🔹 Endpoint

DELETE /api/v1/products/{id}

#### 🔹 Description

Delete a product (Admin only).

#### 🔹 Auth Required

Admin

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Product deleted successfully"
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Product not found"
}
```

#### 🔹 Frontend Usage Notes

- Confirm deletion
- Remove from product list

#### 🔹 Endpoint

GET /api/v1/products

#### 🔹 Description

Get paginated list of products with filters.

#### 🔹 Auth Required

Public

#### 🔹 Request JSON

N/A (Query params: ?page=1&limit=20&category=1&search=iphone&minPrice=100&maxPrice=1000&rating=4&inStock=true&sortBy=price&sortOrder=asc)

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "products": [
    {
      "id": 1,
      "name": "iPhone 15",
      "price": 999.99,
      "originalPrice": 1199.99,
      "image": "iphone.jpg",
      "rating": 4.5,
      "reviews": 25,
      "stockStatus": "IN_STOCK",
      "discount": 17
    }
  ],
  "total": 100,
  "page": 1,
  "limit": 20,
  "totalPages": 5
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "No products found"
}
```

#### 🔹 Frontend Usage Notes

- Display product grid/list
- Implement pagination
- Apply filters and sorting

#### 🔹 Endpoint

GET /api/v1/products/{id}

#### 🔹 Description

Get product details by ID.

#### 🔹 Auth Required

Public

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "product": {
    "id": 1,
    "name": "iPhone 15",
    "description": "Latest iPhone model",
    "price": 999.99,
    "originalPrice": 1199.99,
    "images": ["image1.jpg", "image2.jpg"],
    "category": "Smartphones",
    "sku": "IPH15-128",
    "stock": 100,
    "stockStatus": "IN_STOCK",
    "rating": 4.5,
    "reviews": 25,
    "tags": ["smartphone", "apple"],
    "isActive": true
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Product not found"
}
```

#### 🔹 Frontend Usage Notes

- Display product detail page
- Load reviews and related products

#### 🔹 Endpoint

GET /api/v1/products/search

#### 🔹 Description

Search products with query.

#### 🔹 Auth Required

Public

#### 🔹 Request JSON

N/A (Query params: ?q=iphone&page=1&limit=20)

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "products": [
    /* search results */
  ],
  "total": 50,
  "query": "iphone"
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "No products found for search query"
}
```

#### 🔹 Frontend Usage Notes

- Implement search autocomplete
- Show search results with highlighting

### 4. Tags

#### 🔹 Endpoint

POST /api/v1/tags

#### 🔹 Description

Create a new tag (Admin only).

#### 🔹 Auth Required

Admin

#### 🔹 Request JSON

```json
{
  "name": "Smartphone",
  "description": "Mobile phones",
  "color": "#FF5733"
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Tag created successfully",
  "tag": {
    "id": 1,
    "name": "Smartphone",
    "slug": "smartphone",
    "description": "Mobile phones",
    "color": "#FF5733"
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Tag name already exists"
}
```

#### 🔹 Frontend Usage Notes

- Admin panel: Tag management

#### 🔹 Endpoint

POST /api/v1/products/{productId}/tags

#### 🔹 Description

Assign tag to product (Admin only).

#### 🔹 Auth Required

Admin

#### 🔹 Request JSON

```json
{
  "tagId": 1
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Tag assigned to product"
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Tag already assigned"
}
```

#### 🔹 Frontend Usage Notes

- Admin panel: Product tag assignment

#### 🔹 Endpoint

DELETE /api/v1/products/{productId}/tags/{tagId}

#### 🔹 Description

Remove tag from product (Admin only).

#### 🔹 Auth Required

Admin

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Tag removed from product"
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Tag not assigned to product"
}
```

#### 🔹 Frontend Usage Notes

- Admin panel: Remove tag from product

#### 🔹 Endpoint

GET /api/v1/tags/{tagId}/products

#### 🔹 Description

Get products by tag.

#### 🔹 Auth Required

Public

#### 🔹 Request JSON

N/A (Query params: ?page=1&limit=20)

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "products": [
    /* products with this tag */
  ],
  "total": 25,
  "tag": {
    "id": 1,
    "name": "Smartphone"
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Tag not found"
}
```

#### 🔹 Frontend Usage Notes

- Display products by tag
- Tag-based filtering

### 5. Wishlist

#### 🔹 Endpoint

POST /api/v1/wishlist

#### 🔹 Description

Add product to user's wishlist.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

```json
{
  "productId": 1
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Product added to wishlist",
  "wishlistItem": {
    "id": 1,
    "productId": 1,
    "productName": "iPhone 15",
    "productImage": "iphone.jpg",
    "productPrice": 999.99,
    "addedAt": "2024-01-01T00:00:00Z"
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Product already in wishlist"
}
```

#### 🔹 Frontend Usage Notes

- Update wishlist count in header
- Show success notification

#### 🔹 Endpoint

DELETE /api/v1/wishlist/{productId}

#### 🔹 Description

Remove product from wishlist.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Product removed from wishlist"
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Product not in wishlist"
}
```

#### 🔹 Frontend Usage Notes

- Update wishlist UI
- Update count

#### 🔹 Endpoint

GET /api/v1/wishlist

#### 🔹 Description

Get user's wishlist with count.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

N/A (Query params: ?page=1&limit=20)

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "wishlist": [
    {
      "id": 1,
      "productId": 1,
      "productName": "iPhone 15",
      "productImage": "iphone.jpg",
      "productPrice": 999.99,
      "inStock": true,
      "addedAt": "2024-01-01T00:00:00Z"
    }
  ],
  "total": 5,
  "count": 5
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Wishlist is empty"
}
```

#### 🔹 Frontend Usage Notes

- Display wishlist page
- Show count in navigation

#### 🔹 Endpoint

POST /api/v1/wishlist/apply-to-cart

#### 🔹 Description

Add all wishlist items to cart.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

```json
{
  "productIds": [1, 2, 3]
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Wishlist items added to cart",
  "addedCount": 3
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Some items could not be added"
}
```

#### 🔹 Frontend Usage Notes

- Redirect to cart page
- Show success message

### 6. Cart

#### 🔹 Endpoint

POST /api/v1/cart/items

#### 🔹 Description

Add item to cart.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

```json
{
  "productId": 1,
  "quantity": 2
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Item added to cart",
  "cartItem": {
    "id": 1,
    "productId": 1,
    "productName": "iPhone 15",
    "productImage": "iphone.jpg",
    "quantity": 2,
    "price": 999.99,
    "total": 1999.98
  },
  "cartSummary": {
    "itemCount": 3,
    "subtotal": 2999.97,
    "shipping": 10.0,
    "tax": 240.0,
    "total": 3249.97
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Product out of stock"
}
```

#### 🔹 Frontend Usage Notes

- Update cart count in header
- Show cart summary

#### 🔹 Endpoint

PUT /api/v1/cart/items/{itemId}

#### 🔹 Description

Update cart item quantity.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

```json
{
  "quantity": 3
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Cart item updated",
  "cartItem": {
    /* updated item */
  },
  "cartSummary": {
    /* updated summary */
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Insufficient stock"
}
```

#### 🔹 Frontend Usage Notes

- Update item quantity in cart
- Recalculate totals

#### 🔹 Endpoint

DELETE /api/v1/cart/items/{itemId}

#### 🔹 Description

Remove item from cart.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Item removed from cart",
  "cartSummary": {
    /* updated summary */
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Item not found in cart"
}
```

#### 🔹 Frontend Usage Notes

- Remove item from cart UI
- Update totals

#### 🔹 Endpoint

GET /api/v1/cart

#### 🔹 Description

Get user's cart with summary.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "cart": {
    "items": [
      {
        "id": 1,
        "productId": 1,
        "productName": "iPhone 15",
        "productImage": "iphone.jpg",
        "quantity": 2,
        "price": 999.99,
        "total": 1999.98
      }
    ],
    "summary": {
      "itemCount": 2,
      "subtotal": 1999.98,
      "shipping": 10.0,
      "tax": 160.0,
      "total": 2169.98
    }
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Cart is empty"
}
```

#### 🔹 Frontend Usage Notes

- Display cart page
- Show cart summary

#### 🔹 Endpoint

DELETE /api/v1/cart

#### 🔹 Description

Clear entire cart.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Cart cleared"
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Cart already empty"
}
```

#### 🔹 Frontend Usage Notes

- Clear cart UI
- Reset cart count

### 7. Orders

#### 🔹 Endpoint

POST /api/v1/orders

#### 🔹 Description

Place a new order (checkout).

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

```json
{
  "items": [
    {
      "productId": 1,
      "quantity": 2
    }
  ],
  "shippingAddress": {
    "firstName": "John",
    "lastName": "Doe",
    "phone": "+1234567890",
    "street": "123 Main St",
    "town": "New York",
    "region": "NY",
    "zipCode": "10001"
  },
  "deliveryMethod": "BUS_STATION",
  "busStationId": 1,
  "paymentMethod": "stripe"
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Order placed successfully",
  "order": {
    "id": 1,
    "orderNumber": "ORD-2024-001",
    "status": "PENDING",
    "total": 2019.98,
    "createdAt": "2024-01-01T00:00:00Z"
  },
  "paymentUrl": "https://checkout.stripe.com/pay/..."
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Some items are out of stock"
}
```

#### 🔹 Frontend Usage Notes

- Redirect to payment page
- Clear cart after successful order

#### 🔹 Endpoint

GET /api/v1/orders

#### 🔹 Description

Get user's order history.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

N/A (Query params: ?page=1&limit=10&status=completed)

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "orders": [
    {
      "id": 1,
      "orderNumber": "ORD-2024-001",
      "status": "COMPLETED",
      "total": 2019.98,
      "itemCount": 2,
      "createdAt": "2024-01-01T00:00:00Z"
    }
  ],
  "total": 5,
  "page": 1,
  "totalPages": 1
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "No orders found"
}
```

#### 🔹 Frontend Usage Notes

- Display order history page
- Filter by status

#### 🔹 Endpoint

GET /api/v1/orders/{id}

#### 🔹 Description

Get order details.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "order": {
    "id": 1,
    "orderNumber": "ORD-2024-001",
    "status": "COMPLETED",
    "items": [
      {
        "productId": 1,
        "productName": "iPhone 15",
        "quantity": 2,
        "price": 999.99,
        "total": 1999.98
      }
    ],
    "shippingAddress": {
      /* address object */
    },
    "deliveryDetails": {
      "method": "BUS_STATION",
      "busStationName": "Central Station",
      "fee": 10.0
    },
    "subtotal": 1999.98,
    "shipping": 10.0,
    "tax": 160.0,
    "total": 2169.98,
    "trackingNumber": "TRK123456",
    "timeline": [
      {
        "status": "PENDING",
        "timestamp": "2024-01-01T10:00:00Z",
        "description": "Order placed"
      },
      {
        "status": "COMPLETED",
        "timestamp": "2024-01-01T12:00:00Z",
        "description": "Order delivered"
      }
    ],
    "createdAt": "2024-01-01T10:00:00Z"
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Order not found"
}
```

#### 🔹 Frontend Usage Notes

- Display order detail page
- Show tracking information

#### 🔹 Endpoint

GET /api/v1/orders/{id}/tracking

#### 🔹 Description

Get order tracking information.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "tracking": {
    "orderNumber": "ORD-2024-001",
    "status": "IN_TRANSIT",
    "estimatedDelivery": "2024-01-05T00:00:00Z",
    "trackingNumber": "TRK123456",
    "carrier": "Local Delivery",
    "timeline": [
      {
        "status": "PENDING",
        "timestamp": "2024-01-01T10:00:00Z",
        "description": "Order placed",
        "location": "Warehouse"
      },
      {
        "status": "IN_TRANSIT",
        "timestamp": "2024-01-02T08:00:00Z",
        "description": "Package in transit",
        "location": "Distribution Center"
      }
    ]
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Tracking information not available"
}
```

#### 🔹 Frontend Usage Notes

- Display tracking timeline
- Show current status

#### 🔹 Endpoint

PUT /api/v1/orders/{id}/cancel

#### 🔹 Description

Cancel an order.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

```json
{
  "reason": "Changed my mind"
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Order cancelled successfully"
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Order cannot be cancelled at this stage"
}
```

#### 🔹 Frontend Usage Notes

- Confirm cancellation
- Update order status

#### 🔹 Endpoint

PUT /api/v1/admin/orders/{id}/status

#### 🔹 Description

Update order status (Admin only).

#### 🔹 Auth Required

Admin

#### 🔹 Request JSON

```json
{
  "status": "SHIPPED",
  "trackingNumber": "TRK123456"
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Order status updated"
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Invalid status transition"
}
```

#### 🔹 Frontend Usage Notes

- Admin panel: Order management
- Send notification to user

#### 🔹 Endpoint

POST /api/v1/orders/{id}/refund

#### 🔹 Description

Process refund for order (Admin only).

#### 🔹 Auth Required

Admin

#### 🔹 Request JSON

```json
{
  "amount": 999.99,
  "reason": "Product damaged"
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Refund processed successfully",
  "refundId": "REF-001"
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Refund amount exceeds order total"
}
```

#### 🔹 Frontend Usage Notes

- Admin panel: Refund processing
- Update order status

### 8. Delivery & Address

#### 🔹 Endpoint

POST /api/v1/user/addresses

#### 🔹 Description

Add a new delivery address.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

```json
{
  "type": "HOME",
  "label": "Home",
  "firstName": "John",
  "lastName": "Doe",
  "phone": "+1234567890",
  "street": "123 Main St",
  "town": "New York",
  "region": "NY",
  "zipCode": "10001",
  "isDefault": true
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Address added successfully",
  "address": {
    "id": 1,
    "type": "HOME",
    "label": "Home",
    "firstName": "John",
    "lastName": "Doe",
    "phone": "+1234567890",
    "street": "123 Main St",
    "town": "New York",
    "region": "NY",
    "zipCode": "10001",
    "isDefault": true
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Validation error",
  "errors": {
    "phone": "Invalid phone number"
  }
}
```

#### 🔹 Frontend Usage Notes

- Add to address book
- Set as default if requested

#### 🔹 Endpoint

PUT /api/v1/user/addresses/{id}

#### 🔹 Description

Update delivery address.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

```json
{
  "label": "Work",
  "street": "456 Office St"
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Address updated successfully",
  "address": {
    /* updated address */
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Address not found"
}
```

#### 🔹 Frontend Usage Notes

- Update address form
- Refresh address list

#### 🔹 Endpoint

DELETE /api/v1/user/addresses/{id}

#### 🔹 Description

Delete delivery address.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Address deleted successfully"
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Cannot delete default address"
}
```

#### 🔹 Frontend Usage Notes

- Confirm deletion
- Remove from address list

#### 🔹 Endpoint

GET /api/v1/user/addresses

#### 🔹 Description

Get user's saved addresses.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "addresses": [
    {
      "id": 1,
      "type": "HOME",
      "label": "Home",
      "firstName": "John",
      "lastName": "Doe",
      "phone": "+1234567890",
      "street": "123 Main St",
      "town": "New York",
      "region": "NY",
      "zipCode": "10001",
      "isDefault": true
    }
  ]
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "No addresses found"
}
```

#### 🔹 Frontend Usage Notes

- Display address book
- Show default address

#### 🔹 Endpoint

PUT /api/v1/user/addresses/{id}/default

#### 🔹 Description

Set address as default.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Default address updated"
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Address not found"
}
```

#### 🔹 Frontend Usage Notes

- Update address list
- Mark address as default

#### 🔹 Endpoint

GET /api/v1/delivery/regions

#### 🔹 Description

Get all delivery regions.

#### 🔹 Auth Required

Public

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "regions": [
    {
      "id": 1,
      "name": "Greater Accra",
      "code": "GA"
    }
  ]
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "No regions found"
}
```

#### 🔹 Frontend Usage Notes

- Populate region dropdown
- Cache for performance

#### 🔹 Endpoint

GET /api/v1/delivery/regions/{regionId}/towns

#### 🔹 Description

Get towns in a region.

#### 🔹 Auth Required

Public

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "towns": [
    {
      "id": 1,
      "name": "Accra",
      "regionId": 1
    }
  ]
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Region not found"
}
```

#### 🔹 Frontend Usage Notes

- Populate town dropdown based on region

#### 🔹 Endpoint

GET /api/v1/delivery/towns/{townId}/stations

#### 🔹 Description

Get bus stations in a town.

#### 🔹 Auth Required

Public

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "stations": [
    {
      "id": 1,
      "name": "Central Station",
      "address": "123 Station Rd",
      "townId": 1
    }
  ]
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Town not found"
}
```

#### 🔹 Frontend Usage Notes

- Show bus station options for delivery

#### 🔹 Endpoint

GET /api/v1/delivery/fees

#### 🔹 Description

Get delivery fees.

#### 🔹 Auth Required

Public

#### 🔹 Request JSON

N/A (Query params: ?townId=1&method=BUS_STATION)

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "fees": [
    {
      "id": 1,
      "townId": 1,
      "method": "BUS_STATION",
      "fee": 5.0,
      "estimatedDays": 2
    },
    {
      "id": 2,
      "townId": 1,
      "method": "HOME_DELIVERY",
      "fee": 15.0,
      "estimatedDays": 1
    }
  ]
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "No delivery fees found"
}
```

#### 🔹 Frontend Usage Notes

- Calculate shipping costs
- Show delivery options

### 9. Payments

#### 🔹 Endpoint

POST /api/v1/payments/initiate

#### 🔹 Description

Initiate payment for order.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

```json
{
  "orderId": 1,
  "paymentMethod": "stripe",
  "returnUrl": "https://example.com/payment/success"
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "paymentUrl": "https://checkout.stripe.com/pay/...",
  "paymentId": "pay_123456789",
  "expiresAt": "2024-01-01T01:00:00Z"
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Payment method not supported"
}
```

#### 🔹 Frontend Usage Notes

- Redirect to payment gateway
- Handle payment completion

#### 🔹 Endpoint

POST /api/v1/payments/verify

#### 🔹 Description

Verify payment completion.

#### 🔹 Auth Required

Public (with payment token)

#### 🔹 Request JSON

```json
{
  "paymentId": "pay_123456789",
  "orderId": 1
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Payment verified successfully",
  "order": {
    "id": 1,
    "status": "PAID",
    "total": 2019.98
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Payment verification failed"
}
```

#### 🔹 Frontend Usage Notes

- Update order status
- Show success page

#### 🔹 Endpoint

GET /api/v1/payments/status/{paymentId}

#### 🔹 Description

Get payment status.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "payment": {
    "id": "pay_123456789",
    "status": "COMPLETED",
    "amount": 2019.98,
    "currency": "USD",
    "method": "stripe",
    "createdAt": "2024-01-01T00:00:00Z"
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Payment not found"
}
```

#### 🔹 Frontend Usage Notes

- Check payment status
- Update UI accordingly

#### 🔹 Endpoint

POST /api/v1/payments/webhook/stripe

#### 🔹 Description

Handle Stripe webhook for payment status updates.

#### 🔹 Auth Required

None (Webhook)

#### 🔹 Request JSON

```json
{
  "id": "evt_123456789",
  "type": "payment_intent.succeeded",
  "data": {
    "object": {
      "id": "pi_123456789",
      "amount": 201998,
      "currency": "usd",
      "status": "succeeded"
    }
  }
}
```

#### 🔹 Response JSON (Success)

```json
{
  "received": true
}
```

#### 🔹 Response JSON (Error)

```json
{
  "error": "Invalid webhook signature"
}
```

#### 🔹 Frontend Usage Notes

- Not applicable (server-side only)

### 10. Reviews & Ratings

#### 🔹 Endpoint

POST /api/v1/products/{productId}/reviews

#### 🔹 Description

Add review for product.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

```json
{
  "rating": 5,
  "title": "Excellent product!",
  "comment": "Great quality and fast delivery.",
  "images": ["review1.jpg"]
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Review added successfully",
  "review": {
    "id": 1,
    "rating": 5,
    "title": "Excellent product!",
    "comment": "Great quality and fast delivery.",
    "images": ["review1.jpg"],
    "isVerifiedPurchase": true,
    "helpfulCount": 0,
    "createdAt": "2024-01-01T00:00:00Z"
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "You have already reviewed this product"
}
```

#### 🔹 Frontend Usage Notes

- Show review form after purchase
- Upload images if supported

#### 🔹 Endpoint

PUT /api/v1/reviews/{reviewId}

#### 🔹 Description

Update user's review.

#### 🔹 Auth Required

Authenticated (Review owner)

#### 🔹 Request JSON

```json
{
  "rating": 4,
  "title": "Good product",
  "comment": "Updated review content"
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Review updated successfully",
  "review": {
    /* updated review */
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Review not found or not owned by user"
}
```

#### 🔹 Frontend Usage Notes

- Allow editing own reviews
- Update review display

#### 🔹 Endpoint

DELETE /api/v1/reviews/{reviewId}

#### 🔹 Description

Delete user's review.

#### 🔹 Auth Required

Authenticated (Review owner)

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Review deleted successfully"
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Review not found"
}
```

#### 🔹 Frontend Usage Notes

- Confirm deletion
- Remove from review list

#### 🔹 Endpoint

GET /api/v1/products/{productId}/reviews

#### 🔹 Description

Get product reviews.

#### 🔹 Auth Required

Public

#### 🔹 Request JSON

N/A (Query params: ?page=1&limit=10&sortBy=recent&rating=5)

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "reviews": [
    {
      "id": 1,
      "userName": "John Doe",
      "userAvatar": "avatar.jpg",
      "rating": 5,
      "title": "Excellent product!",
      "comment": "Great quality and fast delivery.",
      "images": ["review1.jpg"],
      "isVerifiedPurchase": true,
      "helpfulCount": 12,
      "createdAt": "2024-01-01T00:00:00Z"
    }
  ],
  "total": 25,
  "averageRating": 4.5,
  "ratingDistribution": {
    "5": 15,
    "4": 5,
    "3": 3,
    "2": 1,
    "1": 1
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "No reviews found"
}
```

#### 🔹 Frontend Usage Notes

- Display reviews on product page
- Show rating breakdown

#### 🔹 Endpoint

GET /api/v1/products/{productId}/rating

#### 🔹 Description

Get product rating summary.

#### 🔹 Auth Required

Public

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "averageRating": 4.5,
  "totalReviews": 25,
  "ratingDistribution": {
    "5": 15,
    "4": 5,
    "3": 3,
    "2": 1,
    "1": 1
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "No ratings found"
}
```

#### 🔹 Frontend Usage Notes

- Display star rating on product cards
- Show rating distribution

#### 🔹 Endpoint

POST /api/v1/reviews/{reviewId}/helpful

#### 🔹 Description

Mark review as helpful.

#### 🔹 Auth Required

Authenticated

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Review marked as helpful",
  "helpfulCount": 13
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Already marked as helpful"
}
```

#### 🔹 Frontend Usage Notes

- Update helpful count
- Disable button after voting

#### 🔹 Endpoint

PUT /api/v1/admin/reviews/{reviewId}/status

#### 🔹 Description

Moderate review (Admin only).

#### 🔹 Auth Required

Admin

#### 🔹 Request JSON

```json
{
  "status": "APPROVED"
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Review status updated"
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Invalid status"
}
```

#### 🔹 Frontend Usage Notes

- Admin panel: Review moderation
- Update review visibility

### 11. Analytics (Admin)

#### 🔹 Endpoint

GET /api/v1/admin/analytics/revenue

#### 🔹 Description

Get revenue analytics.

#### 🔹 Auth Required

Admin

#### 🔹 Request JSON

N/A (Query params: ?startDate=2024-01-01&endDate=2024-01-31&period=daily)

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "analytics": {
    "totalRevenue": 15499.5,
    "totalOrders": 150,
    "averageOrderValue": 103.33,
    "revenueByPeriod": [
      {
        "date": "2024-01-01",
        "revenue": 500.0,
        "orders": 5
      }
    ]
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "No data found for the specified period"
}
```

#### 🔹 Frontend Usage Notes

- Admin dashboard: Revenue charts
- Display KPIs

#### 🔹 Endpoint

GET /api/v1/admin/analytics/orders

#### 🔹 Description

Get orders analytics by date range.

#### 🔹 Auth Required

Admin

#### 🔹 Request JSON

N/A (Query params: ?startDate=2024-01-01&endDate=2024-01-31)

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "analytics": {
    "totalOrders": 150,
    "completedOrders": 140,
    "pendingOrders": 5,
    "cancelledOrders": 5,
    "ordersByStatus": {
      "PENDING": 5,
      "COMPLETED": 140,
      "CANCELLED": 5
    },
    "ordersByDate": [
      {
        "date": "2024-01-01",
        "count": 10
      }
    ]
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "No orders found"
}
```

#### 🔹 Frontend Usage Notes

- Admin dashboard: Order statistics
- Status distribution charts

#### 🔹 Endpoint

GET /api/v1/admin/analytics/top-products

#### 🔹 Description

Get top-selling products.

#### 🔹 Auth Required

Admin

#### 🔹 Request JSON

N/A (Query params: ?limit=10&period=30days)

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "products": [
    {
      "productId": 1,
      "productName": "iPhone 15",
      "soldQuantity": 50,
      "revenue": 49995.0,
      "orders": 45
    }
  ]
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "No sales data found"
}
```

#### 🔹 Frontend Usage Notes

- Admin dashboard: Top products list
- Performance metrics

#### 🔹 Endpoint

GET /api/v1/admin/analytics/dashboard

#### 🔹 Description

Get dashboard KPIs.

#### 🔹 Auth Required

Admin

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "dashboard": {
    "totalRevenue": 15499.5,
    "totalOrders": 150,
    "totalProducts": 250,
    "totalUsers": 1200,
    "totalReviews": 450,
    "averageRating": 4.2,
    "recentOrders": [
      {
        "id": 1,
        "orderNumber": "ORD-2024-001",
        "customerName": "John Doe",
        "total": 999.99,
        "status": "COMPLETED",
        "createdAt": "2024-01-01T00:00:00Z"
      }
    ],
    "lowStockProducts": [
      {
        "id": 1,
        "name": "Product A",
        "stock": 2
      }
    ]
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Dashboard data not available"
}
```

#### 🔹 Frontend Usage Notes

- Admin dashboard: Main KPIs
- Overview metrics

### 12. Contact & Support

#### 🔹 Endpoint

POST /api/v1/contact/messages

#### 🔹 Description

Submit contact message.

#### 🔹 Auth Required

Public

#### 🔹 Request JSON

```json
{
  "name": "John Doe",
  "email": "john@example.com",
  "subject": "Order inquiry",
  "message": "I have a question about my order ORD-2024-001",
  "orderNumber": "ORD-2024-001"
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Message sent successfully",
  "messageId": 1
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Validation error",
  "errors": {
    "email": "Invalid email format"
  }
}
```

#### 🔹 Frontend Usage Notes

- Contact form submission
- Show success message

#### 🔹 Endpoint

GET /api/v1/admin/contact/messages

#### 🔹 Description

Get contact messages (Admin only).

#### 🔹 Auth Required

Admin

#### 🔹 Request JSON

N/A (Query params: ?page=1&limit=20&status=unread)

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "messages": [
    {
      "id": 1,
      "name": "John Doe",
      "email": "john@example.com",
      "subject": "Order inquiry",
      "message": "I have a question about my order",
      "orderNumber": "ORD-2024-001",
      "status": "UNREAD",
      "createdAt": "2024-01-01T00:00:00Z"
    }
  ],
  "total": 25
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "No messages found"
}
```

#### 🔹 Frontend Usage Notes

- Admin panel: Customer support
- Message management

#### 🔹 Endpoint

PUT /api/v1/admin/contact/messages/{id}/reply

#### 🔹 Description

Reply to contact message (Admin only).

#### 🔹 Auth Required

Admin

#### 🔹 Request JSON

```json
{
  "reply": "Thank you for your inquiry. Your order is being processed.",
  "status": "REPLIED"
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Reply sent successfully"
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Message not found"
}
```

#### 🔹 Frontend Usage Notes

- Admin panel: Reply to messages
- Update message status

### 13. Subscriptions

#### 🔹 Endpoint

POST /api/v1/newsletter/subscribe

#### 🔹 Description

Subscribe to newsletter.

#### 🔹 Auth Required

Public

#### 🔹 Request JSON

```json
{
  "email": "user@example.com",
  "name": "John Doe"
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Successfully subscribed to newsletter"
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Email already subscribed"
}
```

#### 🔹 Frontend Usage Notes

- Newsletter signup form
- Show success message

#### 🔹 Endpoint

POST /api/v1/newsletter/unsubscribe

#### 🔹 Description

Unsubscribe from newsletter.

#### 🔹 Auth Required

Public

#### 🔹 Request JSON

```json
{
  "email": "user@example.com",
  "token": "unsubscribe_token"
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Successfully unsubscribed"
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Invalid unsubscribe token"
}
```

#### 🔹 Frontend Usage Notes

- Unsubscribe link in emails
- Confirmation page

#### 🔹 Endpoint

GET /api/v1/admin/newsletter/subscribers

#### 🔹 Description

Get newsletter subscribers (Admin only).

#### 🔹 Auth Required

Admin

#### 🔹 Request JSON

N/A (Query params: ?page=1&limit=100)

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "subscribers": [
    {
      "id": 1,
      "email": "user@example.com",
      "name": "John Doe",
      "subscribedAt": "2024-01-01T00:00:00Z",
      "isActive": true
    }
  ],
  "total": 1200
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "No subscribers found"
}
```

#### 🔹 Frontend Usage Notes

- Admin panel: Subscriber management
- Export functionality

### 14. Social Links & Footer Management

#### 🔹 Endpoint

GET /api/v1/public/social-links

#### 🔹 Description

Get active social media links.

#### 🔹 Auth Required

Public

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "socialLinks": [
    {
      "platform": "facebook",
      "url": "https://facebook.com/store",
      "icon": "fab fa-facebook",
      "isActive": true
    },
    {
      "platform": "instagram",
      "url": "https://instagram.com/store",
      "icon": "fab fa-instagram",
      "isActive": true
    }
  ]
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "No social links configured"
}
```

#### 🔹 Frontend Usage Notes

- Display social links in footer
- Cache for performance

#### 🔹 Endpoint

PUT /api/v1/admin/social-links/{platform}

#### 🔹 Description

Update social link (Admin only).

#### 🔹 Auth Required

Admin

#### 🔹 Request JSON

```json
{
  "url": "https://facebook.com/newstore",
  "isActive": true
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "Social link updated successfully"
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Invalid platform"
}
```

#### 🔹 Frontend Usage Notes

- Admin panel: Social media management
- Update footer links

#### 🔹 Endpoint

GET /api/v1/public/app-download-links

#### 🔹 Description

Get app download links.

#### 🔹 Auth Required

Public

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "appLinks": {
    "android": {
      "url": "https://play.google.com/store/apps/details?id=com.store.app",
      "isActive": true
    },
    "ios": {
      "url": "https://apps.apple.com/app/store/id123456789",
      "isActive": true
    }
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "App download links not configured"
}
```

#### 🔹 Frontend Usage Notes

- Display download buttons
- Mobile app promotion

#### 🔹 Endpoint

PUT /api/v1/admin/app-download-links/{platform}

#### 🔹 Description

Update app download link (Admin only).

#### 🔹 Auth Required

Admin

#### 🔹 Request JSON

```json
{
  "url": "https://play.google.com/store/apps/details?id=com.store.app.v2",
  "isActive": true
}
```

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "message": "App download link updated successfully"
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Invalid platform"
}
```

#### 🔹 Frontend Usage Notes

- Admin panel: App store management
- Update download links

#### 🔹 Endpoint

GET /api/v1/public/legal-pages

#### 🔹 Description

Get legal page links.

#### 🔹 Auth Required

Public

#### 🔹 Request JSON

N/A

#### 🔹 Response JSON (Success)

```json
{
  "success": true,
  "legalPages": {
    "privacy": {
      "title": "Privacy Policy",
      "url": "/privacy-policy",
      "isActive": true
    },
    "terms": {
      "title": "Terms of Service",
      "url": "/terms-of-service",
      "isActive": true
    }
  }
}
```

#### 🔹 Response JSON (Error)

```json
{
  "success": false,
  "message": "Legal pages not configured"
}
```

#### 🔹 Frontend Usage Notes

- Display in footer
- Link to legal documents

## Error Responses

All API endpoints return consistent error responses:

```json
{
  "success": false,
  "message": "Error description",
  "errors": {
    "field": "Field-specific error message"
  }
}
```

## Pagination

Paginated endpoints return:

```json
{
  "success": true,
  "data": [
    /* array of items */
  ],
  "total": 100,
  "page": 1,
  "limit": 20,
  "totalPages": 5
}
```

## Rate Limiting

- Public endpoints: 100 requests per minute per IP
- Authenticated endpoints: 1000 requests per minute per user
- Admin endpoints: 500 requests per minute per admin

## CORS Configuration

Allow origins: frontend domain, admin domain
Allow methods: GET, POST, PUT, DELETE, OPTIONS
Allow headers: Content-Type, Authorization

## Security Considerations

### JWT Token Security

1. **Access Tokens**: Short-lived (15-30 minutes), used for API authorization
2. **Refresh Tokens**: Long-lived (7-30 days), stored securely, used to obtain new access tokens
3. **Token Rotation**: Refresh tokens are rotated on each refresh for enhanced security
4. **Secure Storage**: Access tokens stored in memory, refresh tokens in httpOnly cookies (recommended) or secure localStorage
5. **Automatic Refresh**: Frontend automatically refreshes expired access tokens using refresh tokens

### Authentication Security

1. Passwords hashed with bcrypt (12 rounds minimum)
2. JWT tokens signed with strong secrets (256-bit keys minimum)
3. Refresh tokens stored in database with hashed values for revocation
4. Account lockout after failed login attempts
5. Password reset tokens expire within 15 minutes

### API Security

1. Input validation and sanitization on all endpoints
2. SQL injection prevention with parameterized queries
3. XSS protection with input sanitization
4. CSRF protection for state-changing operations
5. Rate limiting: 100 req/min (public), 1000 req/min (authenticated), 500 req/min (admin)
6. File upload restrictions (images only, 5MB max, content-type validation)
7. HTTPS required in production with HSTS headers
8. CORS configured for specific origins only

### Data Protection

1. Sensitive data encrypted at rest
2. PII data masked in logs
3. GDPR compliance for user data deletion
4. Audit logging for admin operations

## Database Schema Overview

### Core Tables

- users
- user_refresh_tokens (for JWT refresh token storage and revocation)
- products
- categories
- orders
- order_items
- cart_items
- wishlists
- reviews
- user_addresses
- regions
- towns
- bus_stations
- delivery_fees
- social_links
- app_download_links
- help_links
- chat_configs
- contact_messages
- subscribers
- legal_documents

### Indexes

- Products: category_id, price, rating, created_at, is_active
- Orders: user_id, status, created_at, tracking_number
- Reviews: product_id, user_id, status, rating, created_at
- Refresh Tokens: user_id, expires_at, is_revoked
- Users: email (unique), role, created_at

This API design provides a complete foundation for the e-commerce platform, supporting all frontend features with proper authentication, authorization, and data management.</content>
<parameter name="filePath">c:\Users\TimothyNlenjibi\Downloads\spring-boot-ecommence-main (2)\front-end\front\frontend\BACKEND_API_DESIGN.md
