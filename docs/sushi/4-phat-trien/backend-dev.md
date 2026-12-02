# Báo cáo Triển khai Hệ thống Tài khoản Khách hàng (Phương án 2) — Hanbi Sushi Backend

- **Vai trò thực hiện:** Lập trình viên Backend (`Backend Dev`)
- **Ngày thực hiện:** 2026-11-29
- **Phạm vi:** `E:\Workspace\DuAnCaNhan\sushi-platform\apps\api`
- **Giả định hợp lý (Assumption):** Đường dẫn báo cáo mặc định `docs/<ma>/4-phat-trien/backend-dev.md` dùng mã dự án `<ma> = sushi` tại `E:\Workspace\DuAnCaNhan\sushi-platform\docs\sushi\4-phat-trien\backend-dev.md` (đồng bộ với `docs/sushi/4-phat-trien/frontend-dev.md`).

---

## 1. Tóm tắt kiến trúc & Quyết định chính

Triển khai trọn gói **Phương án 2 (Registered Customer)** song song với **Guest Checkout** trên kiến trúc microservices NestJS (`api-gateway`, `identity-service`, `ordering-service`) và PostgreSQL multi-schema:

1. **Prisma Schema & Migration (`prisma/`):**
   - Thêm model `CustomerAddress` (`identity.customer_addresses`) liên kết `User` (`onDelete: Cascade`) kèm index `(user_id, is_default)`.
   - Thêm cột optional `userId` (`ordering.orders.user_id`) kèm index `(user_id, created_at)` để gắn đơn hàng với khách đã đăng nhập trong khi vẫn giữ `user_id = NULL` cho khách vãng lai.
   - Áp dụng SQL idempotent trực tiếp qua `npx prisma db execute` (do 9 migration trước đó trong repo đã áp dụng ngoài bảng `_prisma_migrations`) và tái sinh Prisma Client (`v6.4.1`).

2. **Identity Service (`apps/identity-service`):**
   - `RegisterDto`: bổ sung trường optional `phone` (trim chuỗi rỗng về `undefined`, max 30 ký tự, regex số điện thoại).
   - `AuthService.register` & `AuthController.register`: lưu `phone`, tạo JWT access/refresh token ngay trong `$transaction`, thiết lập cookie `access_token` và `refresh_token` tương tự `login`, trả về `{ user, tokens }` để khách đăng ký xong được đăng nhập ngay. `login` bổ sung trường `phone` trong `user`.
   - `AuthController` + `AuthService` (bảo vệ bởi `JwtAuthGuard`):
     - `PATCH /auth/profile`: cập nhật `fullName`, `phone`.
     - `GET /auth/addresses`, `POST /auth/addresses`, `PATCH /auth/addresses/:id`, `DELETE /auth/addresses/:id`: quản lý sổ địa chỉ cá nhân, kiểm tra quyền sở hữu `userId`, tự động đặt mặc định cho địa chỉ đầu tiên, unset mặc định cũ khi đặt địa chỉ mới làm mặc định, và tự đôn địa chỉ mới nhất còn lại lên mặc định nếu xóa địa chỉ mặc định hiện tại.
   - Module `Customers` (`CustomersController` + `CustomersService`, bảo vệ bởi `@Roles('SUPER_ADMIN', 'BRANCH_MANAGER', 'CASHIER')` & `RolesGuard`):
     - `GET /customers`: lọc `role = 'CUSTOMER'`, tìm kiếm `search` (`fullName`, `email`, `phone`), lọc `isActive`, phân trang `page`/`limit`, kèm số lượng địa chỉ `_count.addresses`.
     - `GET /customers/:id`: chi tiết khách hàng kèm danh sách `addresses` (404 nếu không phải `CUSTOMER`).
     - `PATCH /customers/:id/status`: khóa/mở khóa tài khoản; khi khóa sẽ tăng `tokenVersion`, thu hồi toàn bộ `refreshToken` chưa thu hồi, phát `SessionStateService.publish` và ghi `AuditLog`.

3. **API Gateway (`apps/api-gateway/src/main.ts`):**
   - Bổ sung reverse proxy `/api/customers` → `${identityServiceUrl}/customers${path}` kèm `handleProxyAuth` (tách `x-user-*` giả mạo và gắn claim JWT đã xác thực).

4. **Ordering Service (`apps/ordering-service`):**
   - `POST /orders`: đọc `@Headers('x-user-id')` từ API Gateway; nếu là UUID hợp lệ thì truyền vào `orderingService.createOrder(dto, userId)` để lưu `orders.user_id`; nếu khách vãng lai thì giữ nguyên `userId = null`.
   - `GET /orders/my-orders` (`@UseGuards(JwtAuthGuard)`): trả về lịch sử đơn hàng của khách đang đăng nhập (`items`, `branch`, `statusHistories`, sắp xếp `createdAt: 'desc'`, phân trang, đã strip `accessTokenHash` và `idempotencyFingerprint`).
   - `GET /orders/customer/:userId` (`@Roles('SUPER_ADMIN', 'BRANCH_MANAGER', 'CASHIER')`, `@UseGuards(RolesGuard)`): trả về danh sách đơn hàng của khách hàng kèm `summary` (`totalOrders`, `activeOrders`, `completedOrders`, `totalSpent` tính tổng `totalAmount` các đơn chưa hủy).

---

## 2. Danh sách tệp đã sửa / tạo mới

- [schema.prisma](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/api/prisma/schema.prisma)
- [migration.sql](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/api/prisma/migrations/20261129100000_customer_accounts_and_addresses/migration.sql)
- [register.dto.ts](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/api/apps/identity-service/src/dto/register.dto.ts)
- [customer-profile.dto.ts](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/api/apps/identity-service/src/dto/customer-profile.dto.ts)
- [auth.service.ts](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/api/apps/identity-service/src/auth.service.ts)
- [auth.controller.ts](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/api/apps/identity-service/src/auth.controller.ts)
- [customers.dto.ts](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/api/apps/identity-service/src/customers/dto/customers.dto.ts)
- [customers.service.ts](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/api/apps/identity-service/src/customers/customers.service.ts)
- [customers.controller.ts](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/api/apps/identity-service/src/customers/customers.controller.ts)
- [identity-service.module.ts](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/api/apps/identity-service/src/identity-service.module.ts)
- [main.ts](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/api/apps/api-gateway/src/main.ts)
- [ordering.controller.ts](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/api/apps/ordering-service/src/ordering.controller.ts)
- [ordering.service.ts](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/api/apps/ordering-service/src/ordering.service.ts)
- Các tệp unit test đã cập nhật / thêm mới:
  - [auth.service.spec.ts](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/api/apps/identity-service/src/auth.service.spec.ts)
  - [customers.service.spec.ts](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/api/apps/identity-service/src/customers/customers.service.spec.ts)
  - [ordering.controller.spec.ts](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/api/apps/ordering-service/src/ordering.controller.spec.ts)
  - [ordering.security.spec.ts](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/api/apps/ordering-service/src/ordering.security.spec.ts)
  - [ordering.service.spec.ts](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/api/apps/ordering-service/src/ordering.service.spec.ts)

---

## 3. Kết quả kiểm chứng

- **`npx prisma validate`:** Đạt (`The schema at prisma\schema.prisma is valid`).
- **`npx prisma db execute` (`20261129100000_customer_accounts_and_addresses/migration.sql`):** Thực thi thành công lên Neon PostgreSQL.
- **`npx prisma generate`:** Thành công (`Generated Prisma Client (v6.4.1)`).
- **`pnpm build`:** Biên dịch thành công cả 5 ứng dụng (`api-gateway`, `identity-service`, `catalog-service`, `inventory-service`, `ordering-service`).
- **`pnpm test`:** **34/34 test suites passed, 318/318 tests passed** (bao gồm các test mới cho đăng ký + cấp cookie/token, hồ sơ & sổ địa chỉ khách hàng, quản lý khách hàng cho Admin, gắn `userId` khi đặt đơn, `/orders/my-orders` và `/orders/customer/:userId`).
- **Dịch vụ dev:** Đã khởi động lại `pnpm dev` trong `apps/api` để các service chạy trên Prisma Client và mã nguồn mới.
