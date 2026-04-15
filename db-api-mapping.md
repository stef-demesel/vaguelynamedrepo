# **Online Bookstore API**

## **Complementary Analysis Document**

**Document Version:** 1.0

**Document Type:** Functional / Technical Analysis

**Scope:** Complementary API documentation for the Online Bookstore kata

---

## **1. Introduction**

### **1.1 Purpose**

This document provides complementary information for the Online Bookstore REST API.
It supplements the OpenAPI specification by describing:

* field mappings between the API and the database
* data conversions between API and database models
* error handling principles and response structures
* acceptance criteria for successful requests and edge case handling

---

### **1.2 Scope**

This document covers the following functional areas:

* customer registration
* authentication
* book browsing and book details
* order creation and order retrieval
* role-based behavior for administrators
* availability and delivery estimation

---

### **1.3 Architectural Context**

The solution is designed as a RESTful API backed by a Microsoft SQL Server database.

| Layer          | Responsibility                                                   |
| -------------- | ---------------------------------------------------------------- |
| API Layer      | Request validation, authentication, response formatting          |
| Service Layer  | Business logic, pricing, availability calculation, authorization |
| Database Layer | Persistent storage of business data                              |

The API does not expose database structures directly. Instead, it uses DTOs and derived objects to provide stable and consumer-friendly contracts.

---

## **2. Functional Overview**

### **2.1 Main API Capabilities**

The API supports the following user-facing operations:

* register a customer account
* authenticate and obtain a JWT token
* log out
* browse and search books
* retrieve book details
* place an order
* retrieve order overview and order details

### **2.2 Administrative Behavior**

Administrative access is handled through role-based authorization, not a separate API namespace.

Examples:

* `POST /books` is restricted to administrators
* `GET /orders` returns:

  * only the authenticated customer’s orders for regular users
  * all orders for administrators

---

## **3. Field Mapping**

### **3.1 Field Mapping Principles**

The following principles apply to all mappings:

* API field names follow JSON naming conventions
* database field names follow SQL Server naming conventions
* nested API objects are often assembled from multiple tables
* calculated values are derived in the service layer, not stored directly as API structures
* snapshot values are stored where historical consistency is required

---

## **4. Customer Domain Mapping**

### **4.1 Customer Registration — `POST /customers`**

#### **4.1.1 Request Field Mapping**

| API Field                           | Database Table | Database Column | Notes                                  |
| ----------------------------------- | -------------- | --------------- | -------------------------------------- |
| `email`                             | `Customers`    | `Email`         | Unique customer email                  |
| `password`                          | `Customers`    | `PasswordHash`  | Stored as hashed value                 |
| `firstName`                         | `Customers`    | `FirstName`     | Direct mapping                         |
| `lastName`                          | `Customers`    | `LastName`      | Direct mapping                         |
| `isAdmin`                           | `Customers`    | `IsAdmin`       | Public registration must force `false` |
| `defaultShippingAddress.street`     | `Addresses`    | `Street`        | Stored in address table                |
| `defaultShippingAddress.city`       | `Addresses`    | `City`          | Stored in address table                |
| `defaultShippingAddress.postalCode` | `Addresses`    | `PostalCode`    | Stored in address table                |
| `defaultShippingAddress.country`    | `Addresses`    | `Country`       | Stored in address table                |

#### **4.1.2 Relationship Mapping**

| Purpose                  | Database Table      | Notes                        |
| ------------------------ | ------------------- | ---------------------------- |
| Link customer to address | `CustomerAddresses` | Created with `IsDefault = 1` |

#### **4.1.3 Response Field Mapping**

| API Field                           | Database Table | Database Column |
| ----------------------------------- | -------------- | --------------- |
| `customerId`                        | `Customers`    | `CustomerId`    |
| `email`                             | `Customers`    | `Email`         |
| `firstName`                         | `Customers`    | `FirstName`     |
| `lastName`                          | `Customers`    | `LastName`      |
| `isAdmin`                           | `Customers`    | `IsAdmin`       |
| `defaultShippingAddress.addressId`  | `Addresses`    | `AddressId`     |
| `defaultShippingAddress.street`     | `Addresses`    | `Street`        |
| `defaultShippingAddress.city`       | `Addresses`    | `City`          |
| `defaultShippingAddress.postalCode` | `Addresses`    | `PostalCode`    |
| `defaultShippingAddress.country`    | `Addresses`    | `Country`       |
| `createdAt`                         | `Customers`    | `CreatedAt`     |

---

## **5. Authentication Mapping**

### **5.1 Login — `POST /auth/login`**

#### **5.1.1 Request Field Mapping**

| API Field  | Database Table | Database Column | Notes                               |
| ---------- | -------------- | --------------- | ----------------------------------- |
| `email`    | `Customers`    | `Email`         | Used to locate the customer         |
| `password` | `Customers`    | `PasswordHash`  | Compared after hashing/verification |

#### **5.1.2 Response Field Mapping**

| API Field             | Source                 | Notes                                         |
| --------------------- | ---------------------- | --------------------------------------------- |
| `accessToken`         | Service layer          | JWT generated after successful authentication |
| `expiresIn`           | Service layer          | Token lifetime in seconds                     |
| `customer.customerId` | `Customers.CustomerId` | Direct mapping                                |
| `customer.email`      | `Customers.Email`      | Direct mapping                                |
| `customer.firstName`  | `Customers.FirstName`  | Direct mapping                                |
| `customer.lastName`   | `Customers.LastName`   | Direct mapping                                |
| `customer.isAdmin`    | `Customers.IsAdmin`    | Role flag                                     |

### **5.2 Logout — `POST /auth/logout`**

No database update is required in the current scope because authentication is JWT-based and stateless.

---

## **6. Book Domain Mapping**

### **6.1 Book Overview — `GET /books`**

#### **6.1.1 Root-Level Fields**

| API Field | Database Table | Database Column |
| --------- | -------------- | --------------- |
| `bookId`  | `Books`        | `BookId`        |
| `title`   | `Books`        | `Title`         |
| `price`   | `Books`        | `Price`         |

#### **6.1.2 Publisher Object Mapping**

| API Field               | Database Table | Database Column | Notes                              |
| ----------------------- | -------------- | --------------- | ---------------------------------- |
| `publisher.publisherId` | `Publishers`   | `PublisherId`   | Joined through `Books.PublisherId` |
| `publisher.name`        | `Publishers`   | `Name`          | Joined through `Books.PublisherId` |

#### **6.1.3 Author Object Mapping**

| API Field            | Database Table | Database Column | Notes                                |
| -------------------- | -------------- | --------------- | ------------------------------------ |
| `authors[].authorId` | `Authors`      | `AuthorId`      | Joined through `BookAuthors`         |
| `authors[].name`     | Derived        | N/A             | Concatenation of first and last name |

#### **6.1.4 Genre Object Mapping**

| API Field          | Database Table | Database Column | Notes                       |
| ------------------ | -------------- | --------------- | --------------------------- |
| `genres[].genreId` | `Genres`       | `GenreId`       | Joined through `BookGenres` |
| `genres[].name`    | `Genres`       | `Name`          | Direct mapping              |

#### **6.1.5 Availability Object Mapping**

| API Field                            | Source  | Notes                                           |
| ------------------------------------ | ------- | ----------------------------------------------- |
| `availability.status`                | Derived | Based on stock and future deliveries            |
| `availability.estimatedDeliveryDate` | Derived | Based on stock, deliveries, or fallback setting |

---

### **6.2 Book Detail — `GET /books/{bookId}`**

#### **6.2.1 Root-Level Fields**

| API Field       | Database Table | Database Column |
| --------------- | -------------- | --------------- |
| `bookId`        | `Books`        | `BookId`        |
| `title`         | `Books`        | `Title`         |
| `description`   | `Books`        | `Description`   |
| `isbn`          | `Books`        | `ISBN`          |
| `price`         | `Books`        | `Price`         |
| `publishedDate` | `Books`        | `PublishedDate` |

#### **6.2.2 Author Detail Mapping**

| API Field             | Database Table | Database Column |
| --------------------- | -------------- | --------------- |
| `authors[].authorId`  | `Authors`      | `AuthorId`      |
| `authors[].firstName` | `Authors`      | `FirstName`     |
| `authors[].lastName`  | `Authors`      | `LastName`      |

#### **6.2.3 Availability Detail Mapping**

| API Field                                       | Source                                       | Notes                                  |
| ----------------------------------------------- | -------------------------------------------- | -------------------------------------- |
| `availability.status`                           | Derived                                      | `IN_STOCK`, `INCOMING`, or `BACKORDER` |
| `availability.quantityAvailable`                | `Inventory.QuantityAvailable`                | Current available stock                |
| `availability.estimatedDeliveryDate`            | Derived                                      | Derived business value                 |
| `availability.nextAvailableSupply.type`         | Derived                                      | `DELIVERY` or `FALLBACK`               |
| `availability.nextAvailableSupply.expectedDate` | `Deliveries.ExpectedDate` / derived fallback | Earliest relevant date                 |
| `availability.nextAvailableSupply.quantity`     | `DeliveryItems.Quantity`                     | Nullable for fallback logic            |

---

### **6.3 Book Creation — `POST /books`**

| API Field     | Database Table | Database Column | Notes                |
| ------------- | -------------- | --------------- | -------------------- |
| `title`       | `Books`        | `Title`         | Direct mapping       |
| `description` | `Books`        | `Description`   | Direct mapping       |
| `isbn`        | `Books`        | `ISBN`          | Unique when provided |
| `price`       | `Books`        | `Price`         | Stored as decimal    |
| `publisherId` | `Books`        | `PublisherId`   | Foreign key          |
| `authorIds[]` | `BookAuthors`  | `AuthorId`      | One row per author   |
| `genreIds[]`  | `BookGenres`   | `GenreId`       | One row per genre    |

---

## **7. Order Domain Mapping**

### **7.1 Order Creation — `POST /orders`**

#### **7.1.1 Root Order Mapping**

| API Field           | Database Table | Database Column     | Notes                                 |
| ------------------- | -------------- | ------------------- | ------------------------------------- |
| `customerId`        | `Orders`       | `CustomerId`        | Derived from JWT, not client input    |
| `shippingAddressId` | `Orders`       | `ShippingAddressId` | Must belong to customer               |
| `orderDate`         | `Orders`       | `OrderDate`         | System-generated                      |
| `status`            | `Orders`       | `Status`            | System-generated                      |
| `shippingCost`      | `Orders`       | `ShippingCost`      | Snapshot copied from `SystemSettings` |

#### **7.1.2 Order Item Mapping**

| API Field           | Database Table | Database Column | Notes                       |
| ------------------- | -------------- | --------------- | --------------------------- |
| `items[].bookId`    | `OrderItems`   | `BookId`        | Direct mapping              |
| `items[].quantity`  | `OrderItems`   | `Quantity`      | Direct mapping              |
| `items[].unitPrice` | `OrderItems`   | `UnitPrice`     | Snapshot from `Books.Price` |

#### **7.1.3 Response Item Mapping**

| API Field       | Source        | Notes                          |
| --------------- | ------------- | ------------------------------ |
| `items[].title` | `Books.Title` | Joined via `OrderItems.BookId` |
| `items[].total` | Derived       | `unitPrice × quantity`         |

#### **7.1.4 Pricing Object Mapping**

| API Field              | Source                    | Notes                     |
| ---------------------- | ------------------------- | ------------------------- |
| `pricing.subtotal`     | Derived from `OrderItems` | Sum of line totals        |
| `pricing.shippingCost` | `Orders.ShippingCost`     | Snapshot value            |
| `pricing.total`        | Derived                   | `subtotal + shippingCost` |

#### **7.1.5 Shipping Object Mapping**

| API Field                        | Source                     | Notes                       |
| -------------------------------- | -------------------------- | --------------------------- |
| `shipping.addressId`             | `Orders.ShippingAddressId` | Direct mapping              |
| `shipping.estimatedDeliveryDate` | Derived                    | Based on availability logic |

---

### **7.2 Order Overview — `GET /orders`**

| API Field               | Source                    | Notes                        |
| ----------------------- | ------------------------- | ---------------------------- |
| `orderId`               | `Orders.OrderId`          | Direct mapping               |
| `customerId`            | `Orders.CustomerId`       | Returned for admin use cases |
| `orderDate`             | `Orders.OrderDate`        | Direct mapping               |
| `status`                | `Orders.Status`           | Direct mapping               |
| `itemCount`             | Derived from `OrderItems` | Count of order line items    |
| `pricing.subtotal`      | Derived                   | Sum of line totals           |
| `pricing.shippingCost`  | `Orders.ShippingCost`     | Snapshot value               |
| `pricing.total`         | Derived                   | Final order amount           |
| `estimatedDeliveryDate` | Derived                   | Order-level estimate         |

---

### **7.3 Order Detail — `GET /orders/{orderId}`**

#### **7.3.1 Order Item Detail Mapping**

| API Field           | Database Table | Database Column        | Notes                          |
| ------------------- | -------------- | ---------------------- | ------------------------------ |
| `items[].bookId`    | `OrderItems`   | `BookId`               | Direct mapping                 |
| `items[].title`     | `Books`        | `Title`                | Joined via `OrderItems.BookId` |
| `items[].quantity`  | `OrderItems`   | `Quantity`             | Direct mapping                 |
| `items[].unitPrice` | `OrderItems`   | `UnitPrice`            | Snapshot value                 |
| `items[].total`     | Derived        | `UnitPrice × Quantity` |                                |

#### **7.3.2 Shipping Address Detail Mapping**

| API Field                        | Database Table | Database Column           |
| -------------------------------- | -------------- | ------------------------- |
| `shipping.address.street`        | `Addresses`    | `Street`                  |
| `shipping.address.city`          | `Addresses`    | `City`                    |
| `shipping.address.postalCode`    | `Addresses`    | `PostalCode`              |
| `shipping.address.country`       | `Addresses`    | `Country`                 |
| `shipping.estimatedDeliveryDate` | Derived        | Service layer calculation |

---

## **8. Conversion Rules**

### **8.1 Security Conversions**

| API Field  | Database Storage | Conversion                                       |
| ---------- | ---------------- | ------------------------------------------------ |
| `password` | `PasswordHash`   | Plain text password is hashed before persistence |
| JWT token  | N/A              | Generated from authenticated customer data       |

### **8.2 Data Type Conversions**

| API Representation | Database Representation | Notes                                       |
| ------------------ | ----------------------- | ------------------------------------------- |
| JSON number        | `DECIMAL(10,2)`         | Used for prices and shipping cost           |
| JSON string date   | `DATE` / `DATETIME2`    | Returned in ISO 8601 format                 |
| JSON boolean       | `BIT`                   | Used for `isAdmin`, `isActive`, `isDefault` |
| JSON integer       | `INT IDENTITY`          | Used for primary keys and foreign keys      |

### **8.3 Derived Object Conversions**

The following API objects are assembled in the service layer rather than stored as nested objects in the database:

* `publisher`
* `authors`
* `genres`
* `availability`
* `nextAvailableSupply`
* `pricing`
* `shipping.address`

### **8.4 Name Conversions**

When an endpoint uses an author display name:

* API value is derived from `Authors.FirstName + ' ' + Authors.LastName`

### **8.5 Pricing Snapshot Conversions**

At order creation time:

* `Books.Price` is copied to `OrderItems.UnitPrice`
* `SystemSettings.SHIPPING_COST` is copied to `Orders.ShippingCost`

This ensures historical consistency even if catalog prices or shipping settings change later.

### **8.6 Availability Conversions**

Availability fields are not persisted as a single database object. They are derived from:

* `Inventory`
* `Deliveries`
* `DeliveryItems`
* `SystemSettings.DEFAULT_DELIVERY_DAYS`

---

## **9. Error Handling**

### **9.1 Error Handling Principles**

The API uses a standardized error response model to ensure consistency across all endpoints.

General principles:

* all error responses are returned as JSON
* HTTP status codes reflect the error category
* internal implementation details are not exposed
* validation errors return field-level details
* business rule violations are separated from technical failures

---

### **9.2 Standard Error Response**

#### **9.2.1 Generic Error Format**

```json
{
  "error": "ERROR_CODE",
  "message": "Human-readable explanation"
}
```

#### **9.2.2 Validation Error Format**

```json
{
  "error": "VALIDATION_ERROR",
  "message": "One or more validation errors occurred",
  "details": [
    {
      "field": "email",
      "message": "Email is required"
    },
    {
      "field": "password",
      "message": "Password must be at least 8 characters"
    }
  ]
}
```

---

### **9.3 Error Categories**

#### **9.3.1 Validation Errors — `400 Bad Request`**

Returned when:

* required fields are missing
* field formats are invalid
* values are outside allowed ranges
* query parameter values are malformed

Examples:

* invalid email format
* `page` less than 1
* non-numeric `genreIds` format
* quantity less than 1

#### **9.3.2 Authentication Errors — `401 Unauthorized`**

Returned when:

* access token is missing
* access token is invalid
* access token is expired

#### **9.3.3 Authorization Errors — `403 Forbidden`**

Returned when:

* authenticated user lacks required permissions
* customer tries to access another customer’s order
* non-admin attempts to create a book

#### **9.3.4 Not Found Errors — `404 Not Found`**

Returned when:

* requested book does not exist
* requested order does not exist
* referenced address does not exist
* referenced entity cannot be found

#### **9.3.5 Conflict Errors — `409 Conflict`**

Returned when:

* email already exists
* requested action violates a business rule
* stock constraints prevent requested operation

Examples:

* `EMAIL_ALREADY_EXISTS`
* `INSUFFICIENT_STOCK`

#### **9.3.6 Internal Server Errors — `500 Internal Server Error`**

Returned for unexpected technical failures not covered by business or validation logic.

---

### **9.4 Exception Handling Approach**

Unhandled technical exceptions are mapped to a generic internal error response.
The API must not expose:

* stack traces
* database error messages
* internal framework details

Technical details should instead be logged server-side.

---

## **10. Acceptance Criteria**

### **10.1 What Constitutes a Successful API Request**

A request is considered successful when all of the following conditions are met:

* the request is syntactically valid
* all required fields are provided
* field values meet validation rules
* the user is authenticated where required
* the user is authorized to perform the operation
* the requested resource exists, where applicable
* all business rules are satisfied

Examples:

* a valid registration request creates a customer and returns `201 Created`
* a valid order request creates an order and returns the created order payload
* a valid book query returns a paginated list, even if empty

---

### **10.2 Expected Response Formats**

#### **10.2.1 Success Responses**

All successful responses return JSON.

Typical response shapes:

**Collection response**

```json
{
  "data": [],
  "pagination": {
    "page": 1,
    "pageSize": 10,
    "totalItems": 0,
    "totalPages": 0
  }
}
```

**Single resource response**

```json
{
  "bookId": 1,
  "title": "Example Book"
}
```

**Action response**

```json
{
  "message": "Successfully logged out"
}
```

#### **10.2.2 Error Responses**

All error responses return JSON using one of the standard error structures described in Section 9.

---

### **10.3 Edge Case Handling**

#### **10.3.1 Empty Search Results**

When no matching books or orders are found:

* the API returns `200 OK`
* the `data` array is empty
* pagination metadata is still returned

#### **10.3.2 Invalid Query Parameters**

When filters or pagination parameters are invalid:

* the API returns `400 Bad Request`
* the response includes field-level validation details where applicable

#### **10.3.3 Out-of-Stock Books**

The system assumes books can always be restocked. Therefore:

* book availability may return `BACKORDER`
* estimated delivery date falls back to configured default delivery days when no planned delivery exists

For order creation, the implementation may either:

* allow ordering with delivery estimation
* or block based on defined business rules

For this design, the API supports delivery estimation for unavailable books.

#### **10.3.4 Missing Resources**

When a requested entity is not present:

* the API returns `404 Not Found`
* no partial object is returned

#### **10.3.5 Unauthorized Access to Orders**

When a non-admin user attempts to retrieve another customer’s order:

* the API returns `403 Forbidden`

#### **10.3.6 Pagination Boundaries**

* page numbers lower than 1 are invalid
* page size values above the configured maximum are rejected or capped according to implementation rules
* response structure remains consistent

---

### **10.4 Endpoint-Level Acceptance Summary**

| Endpoint                | Success Criteria                                                                                      |
| ----------------------- | ----------------------------------------------------------------------------------------------------- |
| `POST /customers`       | Customer is created, password is hashed, default address is stored, response returns created customer |
| `POST /auth/login`      | Credentials are valid, JWT is returned, customer info is returned                                     |
| `POST /auth/logout`     | Request is authenticated and success message is returned                                              |
| `GET /books`            | Paginated result returned with filters applied correctly                                              |
| `GET /books/{bookId}`   | Full book details returned with derived availability                                                  |
| `POST /books`           | Admin user creates book and related genre/author links                                                |
| `POST /orders`          | Authenticated customer creates order, prices are snapshotted, total is calculated correctly           |
| `GET /orders`           | Paginated order overview returned; scope depends on user role                                         |
| `GET /orders/{orderId}` | Full order details returned with correct authorization checks                                         |

---

## **11. Design Considerations and Boundaries**

### **11.1 Current Scope Boundaries**

To keep the exercise focused, the following are intentionally not implemented:

* email verification
* password recovery
* VAT calculation
* dynamic shipping pricing
* free shipping thresholds
* shipment splitting
* warehouse picking workflow
* payment processing

### **11.2 Important Design Decisions**

Key design choices made in this solution:

* shipping cost is stored on the order as a snapshot
* unit price is stored on each order item as a snapshot
* availability is derived from inventory and deliveries
* admin behavior is controlled through authorization, not separate URLs
* error handling is standardized
* validation errors provide field-level detail

[< back](./README.md)