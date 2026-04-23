# DevOps Lab

---

## ออกแบบฐานข้อมูล & Mockup APIs

### 1.1 เครื่องมือและ Tech Stack ที่แนะนำ

| Layer          | เทคโนโลยี                        | เหตุผล                                                    |
|----------------|-----------------------------------|-----------------------------------------------------------|
| **Runtime**    | Node.js 20 LTS                    | Non-blocking I/O เหมาะกับ REST API ที่ต้องรับ request พร้อมกันจำนวนมาก |
| **Framework**  | NestJS 10                         | มี structure ชัดเจน (Module/Controller/Service), รองรับ Dependency Injection, มี built-in Validation Pipe, Guards, Interceptors |
| **ORM**        | Prisma 5                          | Type-safe queries, migration ง่าย, introspection ดี       |
| **Database**   | Mysql                             | ACID compliance, JSON support, Full-text search, เหมาะกับ relational data |
| **Auth**       | JWT (access + refresh token)      | Stateless, scalable, ใช้คู่กับ `@nestjs/jwt` + `passport-jwt` |
| **Validation** | class-validator + class-transformer | ใช้ decorator validate DTO ตรงๆ ใน NestJS               |
| **Docs**       | Swagger (`@nestjs/swagger`)       | Auto-generate API doc จาก DTO/Controller                  |
| **Testing**    | Jest + Supertest                  | Unit test + E2E test ในตัว                                |

**ทางเลือกอื่นที่เหมาะสม:** FastAPI (Python) + SQLAlchemy/SQLModel, Go + Gin + GORM

---

### 1.2 Database Design (ERD)

```
┌──────────────────────────┐       ┌──────────────────────────────┐
│         users             │       │         categories            │
├──────────────────────────┤       ├──────────────────────────────┤
│ id          UUID (PK)     │       │ id          UUID (PK)         │
│ email       VARCHAR UNIQUE│       │ name        VARCHAR            │
│ password    VARCHAR        │       │ slug        VARCHAR UNIQUE     │
│ name        VARCHAR        │       │ created_at  TIMESTAMP          │
│ avatar_url  VARCHAR NULL   │       │ updated_at  TIMESTAMP          │
│ role        ENUM(USER,ADMIN)│      └──────────────────────────────┘
│ created_at  TIMESTAMP      │                    │
│ updated_at  TIMESTAMP      │                    │ 1
└──────────────────────────┘                    │
          │                          ┌──────────┘
          │ 1                        │ M
          │                ┌──────────────────────────────┐
          │                │          products              │
          │                ├──────────────────────────────┤
          │                │ id            UUID (PK)        │
          │                │ name          VARCHAR           │
          │                │ slug          VARCHAR UNIQUE    │
          │                │ description   TEXT              │
          │                │ price         DECIMAL(10,2)     │
          │                │ image_url     VARCHAR NULL      │
          │                │ category_id   UUID (FK)         │
          │                │ is_active     BOOLEAN           │
          │                │ created_at    TIMESTAMP         │
          │                │ updated_at    TIMESTAMP         │
          │                └──────────────────────────────┘
          │                             │
          │ M                           │ 1
          │                             │
     ┌────┴────────────────────────────┴───┐
     │              reviews                  │
     ├───────────────────────────────────────┤
     │ id           UUID (PK)                │
     │ user_id      UUID (FK → users.id)     │
     │ product_id   UUID (FK → products.id)  │
     │ rating       INTEGER (1-5)            │
     │ comment      TEXT                     │
     │ created_at   TIMESTAMP                │
     │ updated_at   TIMESTAMP                │
     └───────────────────────────────────────┘
```

**Constraints & Indexes:**
- `reviews` ไม่มี UNIQUE constraint บน (user_id, product_id) → สมาชิก 1 คนเขียน review สินค้าเดียวกันได้หลายครั้ง
- Index บน `reviews(product_id)` เพื่อ query reviews ของสินค้าเร็วขึ้น
- Index บน `reviews(user_id)` เพื่อ query reviews ของสมาชิกเร็วขึ้น
- Index บน `products(category_id)` เพื่อ filter สินค้าตาม category

---

### 1.3 SQL Schema

```sql
-- ── Schema สำหรับ API (product_review_db) ────
USE product_review_db;
 
CREATE TABLE IF NOT EXISTS users (
    id          CHAR(36)     NOT NULL DEFAULT (UUID()),
    email       VARCHAR(255) NOT NULL UNIQUE,
    password    VARCHAR(255) NOT NULL,
    name        VARCHAR(255) NOT NULL,
    avatar_url  VARCHAR(500),
    role        ENUM('USER','ADMIN') NOT NULL DEFAULT 'USER',
    created_at  DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    updated_at  DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
 
CREATE TABLE IF NOT EXISTS categories (
    id          CHAR(36)     NOT NULL DEFAULT (UUID()),
    name        VARCHAR(255) NOT NULL,
    slug        VARCHAR(255) NOT NULL UNIQUE,
    created_at  DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    updated_at  DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
 
CREATE TABLE IF NOT EXISTS products (
    id           CHAR(36)       NOT NULL DEFAULT (UUID()),
    name         VARCHAR(255)   NOT NULL,
    slug         VARCHAR(255)   NOT NULL UNIQUE,
    description  TEXT,
    price        DECIMAL(10,2)  NOT NULL,
    image_url    VARCHAR(500),
    category_id  CHAR(36)       NOT NULL,
    is_active    TINYINT(1)     NOT NULL DEFAULT 1,
    created_at   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    updated_at   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    CONSTRAINT fk_product_category FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
 
CREATE TABLE IF NOT EXISTS reviews (
    id          CHAR(36)  NOT NULL DEFAULT (UUID()),
    user_id     CHAR(36)  NOT NULL,
    product_id  CHAR(36)  NOT NULL,
    rating      TINYINT   NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment     TEXT      NOT NULL,
    created_at  DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    updated_at  DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    CONSTRAINT fk_review_user    FOREIGN KEY (user_id)    REFERENCES users(id)    ON DELETE CASCADE,
    CONSTRAINT fk_review_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
 
-- Performance indexes
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_products_slug     ON products(slug);
CREATE INDEX idx_reviews_product   ON reviews(product_id);
CREATE INDEX idx_reviews_user      ON reviews(user_id);
CREATE INDEX idx_reviews_created   ON reviews(created_at DESC);
```

---

### 1.4 Mockup APIs (8 Endpoints)

Base URL: `https://api.example.com/v1`

ทุก endpoint ที่ต้อง auth ให้ส่ง Header: `Authorization: Bearer <jwt_token>`

---

#### EP1: POST /auth/register — สมัครสมาชิก

**Request:**
```http
POST /v1/auth/register
Content-Type: application/json

{
  "email": "somchai@example.com",
  "password": "P@ssw0rd123",
  "name": "สมชาย ใจดี"
}
```

**Response: 201 Created**
```json
{
  "status": "success",
  "data": {
    "id": "b1c2d3e4-5678-90ab-cdef-1234567890ab",
    "email": "somchai@example.com",
    "name": "สมชาย ใจดี",
    "role": "USER",
    "created_at": "2026-04-21T10:00:00.000Z"
  }
}
```

**Response: 409 Conflict**
```json
{
  "status": "error",
  "message": "Email already exists"
}
```

---

#### EP2: POST /auth/login — เข้าสู่ระบบ

**Request:**
```http
POST /v1/auth/login
Content-Type: application/json

{
  "email": "somchai@example.com",
  "password": "P@ssw0rd123"
}
```

**Response: 200 OK**
```json
{
  "status": "success",
  "data": {
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "expires_in": 3600,
    "user": {
      "id": "b1c2d3e4-5678-90ab-cdef-1234567890ab",
      "email": "somchai@example.com",
      "name": "สมชาย ใจดี",
      "role": "USER"
    }
  }
}
```

**Response: 401 Unauthorized**
```json
{
  "status": "error",
  "message": "Invalid email or password"
}
```

---

#### EP3: GET /products — ดูรายการสินค้า (Public)

**Request:**
```http
GET /v1/products?page=1&limit=10&category=electronics&sort=price:asc
```

**Response: 200 OK**
```json
{
  "status": "success",
  "data": [
    {
      "id": "a1b2c3d4-0001-0000-0000-000000000001",
      "name": "Mechanical Keyboard TKL",
      "slug": "mechanical-keyboard-tkl",
      "description": "คีย์บอร์ด Mechanical แบบ TKL สวิตช์ Cherry MX Brown",
      "price": 2990.00,
      "image_url": "https://cdn.example.com/products/kb-tkl.jpg",
      "category": {
        "id": "cat-001",
        "name": "Electronics",
        "slug": "electronics"
      },
      "avg_rating": 4.3,
      "review_count": 27,
      "created_at": "2026-03-15T08:00:00.000Z"
    },
    {
      "id": "a1b2c3d4-0001-0000-0000-000000000002",
      "name": "Wireless Mouse Ergonomic",
      "slug": "wireless-mouse-ergonomic",
      "description": "เมาส์ไร้สาย Ergonomic รองรับ Bluetooth 5.0",
      "price": 1290.00,
      "image_url": "https://cdn.example.com/products/mouse-ergo.jpg",
      "category": {
        "id": "cat-001",
        "name": "Electronics",
        "slug": "electronics"
      },
      "avg_rating": 4.7,
      "review_count": 42,
      "created_at": "2026-03-10T12:00:00.000Z"
    }
  ],
  "meta": {
    "page": 1,
    "limit": 10,
    "total": 56,
    "total_pages": 6
  }
}
```

---

#### EP4: GET /products/:slug — ดูรายละเอียดสินค้า (Public)

**Request:**
```http
GET /v1/products/mechanical-keyboard-tkl
```

**Response: 200 OK**
```json
{
  "status": "success",
  "data": {
    "id": "a1b2c3d4-0001-0000-0000-000000000001",
    "name": "Mechanical Keyboard TKL",
    "slug": "mechanical-keyboard-tkl",
    "description": "คีย์บอร์ด Mechanical แบบ TKL สวิตช์ Cherry MX Brown พร้อม RGB Backlight",
    "price": 2990.00,
    "image_url": "https://cdn.example.com/products/kb-tkl.jpg",
    "category": {
      "id": "cat-001",
      "name": "Electronics",
      "slug": "electronics"
    },
    "avg_rating": 4.3,
    "review_count": 27,
    "is_active": true,
    "created_at": "2026-03-15T08:00:00.000Z",
    "updated_at": "2026-04-01T14:30:00.000Z"
  }
}
```

**Response: 404 Not Found**
```json
{
  "status": "error",
  "message": "Product not found"
}
```

---

#### EP5: POST /products/:id/reviews — เขียน Review สินค้า (Auth Required)

**Request:**
```http
POST /v1/products/a1b2c3d4-0001-0000-0000-000000000001/reviews
Authorization: Bearer eyJhbGciOiJIUzI1NiIs...
Content-Type: application/json

{
  "rating": 5,
  "comment": "คีย์บอร์ดคุณภาพดีมาก สวิตช์กดสบาย ไฟ RGB สวย แนะนำเลยครับ"
}
```

**Response: 201 Created**
```json
{
  "status": "success",
  "data": {
    "id": "rev-0001-0000-0000-000000000001",
    "rating": 5,
    "comment": "คีย์บอร์ดคุณภาพดีมาก สวิตช์กดสบาย ไฟ RGB สวย แนะนำเลยครับ",
    "user": {
      "id": "b1c2d3e4-5678-90ab-cdef-1234567890ab",
      "name": "สมชาย ใจดี",
      "avatar_url": null
    },
    "product_id": "a1b2c3d4-0001-0000-0000-000000000001",
    "created_at": "2026-04-21T12:00:00.000Z"
  }
}
```

**Response: 422 Unprocessable Entity**
```json
{
  "status": "error",
  "message": "Validation failed",
  "errors": [
    { "field": "rating", "message": "rating must be between 1 and 5" },
    { "field": "comment", "message": "comment must not be empty" }
  ]
}
```

---

#### EP6: GET /products/:id/reviews — ดู Reviews ของสินค้า (Public)

**Request:**
```http
GET /v1/products/a1b2c3d4-0001-0000-0000-000000000001/reviews?page=1&limit=5&sort=created_at:desc
```

**Response: 200 OK**
```json
{
  "status": "success",
  "data": [
    {
      "id": "rev-0001-0000-0000-000000000001",
      "rating": 5,
      "comment": "คีย์บอร์ดคุณภาพดีมาก สวิตช์กดสบาย ไฟ RGB สวย แนะนำเลยครับ",
      "user": {
        "id": "b1c2d3e4-5678-90ab-cdef-1234567890ab",
        "name": "สมชาย ใจดี",
        "avatar_url": null
      },
      "created_at": "2026-04-21T12:00:00.000Z"
    },
    {
      "id": "rev-0002-0000-0000-000000000002",
      "rating": 4,
      "comment": "ใช้งานดี แต่สาย USB-C สั้นไปหน่อย",
      "user": {
        "id": "c2d3e4f5-6789-01bc-defg-234567890abc",
        "name": "วิภา รักษ์ดี",
        "avatar_url": "https://cdn.example.com/avatars/vipa.jpg"
      },
      "created_at": "2026-04-20T09:30:00.000Z"
    }
  ],
  "meta": {
    "page": 1,
    "limit": 5,
    "total": 27,
    "total_pages": 6,
    "avg_rating": 4.3
  }
}
```

---

#### EP7: DELETE /reviews/:id — ลบ Review ของตัวเอง (Auth Required)

**Request:**
```http
DELETE /v1/reviews/rev-0001-0000-0000-000000000001
Authorization: Bearer eyJhbGciOiJIUzI1NiIs...
```

**Response: 200 OK**
```json
{
  "status": "success",
  "message": "Review deleted successfully"
}
```

**Response: 403 Forbidden**
```json
{
  "status": "error",
  "message": "You can only delete your own reviews"
}
```

---

#### EP8: GET /users/me/reviews — ดู Reviews ทั้งหมดที่ตัวเองเขียน (Auth Required)

**Request:**
```http
GET /v1/users/me/reviews?page=1&limit=10
Authorization: Bearer eyJhbGciOiJIUzI1NiIs...
```

**Response: 200 OK**
```json
{
  "status": "success",
  "data": [
    {
      "id": "rev-0001-0000-0000-000000000001",
      "rating": 5,
      "comment": "คีย์บอร์ดคุณภาพดีมาก สวิตช์กดสบาย ไฟ RGB สวย แนะนำเลยครับ",
      "product": {
        "id": "a1b2c3d4-0001-0000-0000-000000000001",
        "name": "Mechanical Keyboard TKL",
        "slug": "mechanical-keyboard-tkl",
        "image_url": "https://cdn.example.com/products/kb-tkl.jpg"
      },
      "created_at": "2026-04-21T12:00:00.000Z"
    },
    {
      "id": "rev-0003-0000-0000-000000000003",
      "rating": 3,
      "comment": "ใช้ได้เรื่อยๆ คุ้มราคา",
      "product": {
        "id": "a1b2c3d4-0001-0000-0000-000000000002",
        "name": "Wireless Mouse Ergonomic",
        "slug": "wireless-mouse-ergonomic",
        "image_url": "https://cdn.example.com/products/mouse-ergo.jpg"
      },
      "created_at": "2026-04-18T15:45:00.000Z"
    }
  ],
  "meta": {
    "page": 1,
    "limit": 10,
    "total": 8,
    "total_pages": 1
  }
}
```

---

### 1.5 สรุป Endpoints

| #  | Method   | Endpoint                         | Auth?  | Description              |
|----|----------|----------------------------------|--------|--------------------------|
| 1  | POST     | `/v1/auth/register`              | No     | สมัครสมาชิก              |
| 2  | POST     | `/v1/auth/login`                 | No     | เข้าสู่ระบบ              |
| 3  | GET      | `/v1/products`                   | No     | รายการสินค้า (pagination) |
| 4  | GET      | `/v1/products/:slug`             | No     | รายละเอียดสินค้า         |
| 5  | POST     | `/v1/products/:id/reviews`       | Yes    | เขียน Review             |
| 6  | GET      | `/v1/products/:id/reviews`       | No     | ดู Reviews ของสินค้า     |
| 7  | DELETE   | `/v1/reviews/:id`                | Yes    | ลบ Review ของตัวเอง      |
| 8  | GET      | `/v1/users/me/reviews`           | Yes    | ดู Reviews ที่ตัวเองเขียน |

---
---

## Docker Compose + Nginx Multi-Service Deployment

### 2.1 Architecture Overview

```
                        ┌─────────────┐
                        │   Client    │
                        └──────┬──────┘
                               │
                               ▼
                     ┌─────────────────┐
                     │      Nginx      │  Port 80/443
                     │  (Reverse Proxy)│
                     └────┬───┬───┬────┘
                          │   │   │
            ┌─────────────┘   │   └─────────────┐
            ▼                 ▼                  ▼
   ┌────────────────┐ ┌──────────────┐ ┌────────────────┐
   │   Frontend     │ │     CMS      │ │      API       │
   │  (Next.js)     │ │ (WordPress)  │ │   (NestJS)     │
   │  Port 3000     │ │  Port 80     │ │   Port 4000    │
   └────────────────┘ │              │ └───────┬────────┘
                      └──────────────┘
                                               │
                                               ▼
                                      ┌────────────────┐
                                      │   PostgreSQL   │
                                      │   Port 5432    │
                                      └────────────────┘
```

**Domain Routing:**
- `www.example.com` → Frontend (Next.js)
- `cms.example.com` → CMS (WordPress)
- `api.example.com` → API (NestJS)

**Stack ที่เลือก:**
- **Frontend:** Next.js 14 (React / Node.js) → `www.example.com`
- **CMS:** WordPress → `cms.example.com`
- **API:** NestJS 10 (Node.js) → `api.example.com`
- **Database:** Mysql 8
- **Reverse Proxy:** Nginx

---

### 2.2 โครงสร้างไฟล์โปรเจค

```
project/
├── docker-compose.yml
├── .env
├── nginx/
│   └── nginx.conf
├── api/
│   ├── Dockerfile
│   ├── package.json
│   └── src/
│       └── ...
├── cms/
│   ├── Dockerfile
│   ├── package.json
│   └── src/
│       └── ...
├── frontend/
│   ├── Dockerfile
│   ├── package.json
│   └── src/
│       └── ...
└── database/
    └── init.sql
```

---

### 2.3 รายละเอียดไฟล์ทั้งหมด

ดูไฟล์ที่แนบมาด้านล่างนี้:

- `docker-compose.yml` — orchestrate ทุก service
- `nginx/nginx.conf` — reverse proxy แยก domain
- `api/Dockerfile` — build image สำหรับ NestJS API
- `cms/Dockerfile` — build image สำหรับ Laravel + Filament CMS (PHP)
- `cms/docker/nginx.conf` — internal nginx สำหรับ PHP-FPM
- `cms/docker/supervisord.conf` — process manager (php-fpm + nginx)
- `frontend/Dockerfile` — build image สำหรับ Next.js Frontend
- `.env` — environment variables

---

### 2.4 คำอธิบายการทำงาน

**Nginx** ทำหน้าที่เป็น Reverse Proxy รับ traffic ทั้งหมดที่ port 80 จากนั้น route ตาม domain name:

1. Request มาที่ `www.example.com` → proxy ไปที่ container `frontend:3000`
2. Request มาที่ `cms.example.com` → proxy ไปที่ container `cms:1337`
3. Request มาที่ `api.example.com` → proxy ไปที่ container `api:4000`

**Docker Compose** จัดการ container orchestration:

- ทุก service อยู่ใน Docker network เดียวกันชื่อ `app-network` (bridge mode)
- Container สื่อสารกันผ่าน service name เป็น hostname (เช่น `database:3306`)
- `depends_on` + `healthcheck` ทำให้ PostgreSQL พร้อมก่อน API/CMS จะ start
- CMS ใช้ PHP (Laravel + Filament) ส่วน Frontend ใช้ Node.js (Next.js) → **คนละ stack ตามโจทย์**
- CMS container ใช้ Supervisor รัน php-fpm + nginx ภายใน container เดียวกัน
- Volume `mysql_data` เก็บ data ของ database ถาวรแม้ container ถูก recreate

**การ Deploy:**

```bash
# 1. สร้าง .env file ตาม template ที่ให้
# 2. Build และ start ทุก service
docker compose up -d --build

# 3. ดู logs
docker compose logs -f

# 4. Stop ทุก service
docker compose down

# 5. Stop พร้อมลบ volume (ระวัง! ลบ database ด้วย)
docker compose down -v
```

---

## Seed Data — ตัวอย่างสินค้า

เชื่อมต่อ MySQL แล้วรัน query นี้เพื่อเพิ่มข้อมูลตัวอย่าง:

```sql
-- Category
INSERT INTO categories (id, name, slug) VALUES (UUID(), 'Electronics', 'electronics');

-- Products
INSERT INTO products (id, name, slug, description, price, image_url, category_id)
SELECT UUID(),
       'Mechanical Keyboard TKL',
       'mechanical-keyboard-tkl',
       'คีย์บอร์ด Mechanical แบบ TKL สวิตช์ Cherry MX Brown พร้อม RGB Backlight',
       2990.00,
       'https://images.unsplash.com/photo-1587829741301-dc798b83add3?w=600',
       id
FROM categories WHERE slug = 'electronics';

INSERT INTO products (id, name, slug, description, price, image_url, category_id)
SELECT UUID(),
       'Wireless Mouse Ergonomic',
       'wireless-mouse-ergonomic',
       'เมาส์ไร้สาย Ergonomic รองรับ Bluetooth 5.0 ใช้งานได้นาน 60 ชั่วโมง',
       1290.00,
       'https://images.unsplash.com/photo-1527864550417-7fd91fc51a46?w=600',
       id
FROM categories WHERE slug = 'electronics';

INSERT INTO products (id, name, slug, description, price, image_url, category_id)
SELECT UUID(),
       'USB-C Hub 7-in-1',
       'usb-c-hub-7-in-1',
       'USB-C Hub 7 พอร์ต รองรับ HDMI 4K, USB 3.0, SD Card, PD 100W',
       1890.00,
       'https://images.unsplash.com/photo-1625225233840-695456021cde?w=600',
       id
FROM categories WHERE slug = 'electronics';
```