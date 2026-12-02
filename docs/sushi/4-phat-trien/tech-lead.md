# Báo cáo Kỹ thuật & Triển khai: Trang Quản lý Khách hàng (Customer Management - Phương án 2) trên `apps/admin-web`

- **Vai trò thực hiện:** Trưởng nhóm Kỹ thuật (`Tech Lead`)
- **Ngày thực hiện:** 2026-11-29
- **Mã dự án:** `sushi` (`docs/sushi/4-phat-trien/tech-lead.md`)
- **Phạm vi công việc:** Phối hợp giám sát, chuẩn hóa hợp đồng API/Types và triển khai phân hệ **Quản lý Khách hàng (`Customer Management`)** trên cổng quản trị `apps/admin-web`.

---

## 1. Kiến trúc & Hợp đồng Giao diện (API & Data Contracts)

Phân hệ Quản lý Khách hàng (`apps/admin-web/src/features/customers/`) được thiết kế đồng bộ với kiến trúc Feature-Sliced của `features/staff/` và `features/orders/`, kết nối tới 4 endpoint chuẩn qua API Gateway:

| Endpoint | Phương thức | Quyền truy cập (`Roles`) | Tham số / Payload | Phản hồi (`Response`) |
|---|---|---|---|---|
| `/api/customers` | `GET` | `SUPER_ADMIN`, `BRANCH_MANAGER`, `CASHIER` | Query: `search`, `isActive` (`true`/`false`), `page`, `limit` | `ListCustomersResponse` (`{ items: CustomerItem[], total, page, limit }`) |
| `/api/customers/:id` | `GET` | `SUPER_ADMIN`, `BRANCH_MANAGER`, `CASHIER` | Param: `id` (UUID khách hàng) | `CustomerDetail` (thông tin tài khoản + mảng `addresses: CustomerAddressItem[]`) |
| `/api/customers/:id/status` | `PATCH` | `SUPER_ADMIN`, `BRANCH_MANAGER`, `CASHIER` | Param: `id`, Body: `{ isActive: boolean }` | `CustomerItem` (cập nhật trạng thái & thu hồi phiên nếu khóa) |
| `/api/orders/customer/:userId` | `GET` | `SUPER_ADMIN`, `BRANCH_MANAGER`, `CASHIER` | Param: `userId` (UUID khách hàng) | `CustomerOrderHistoryItem[]` (danh sách đơn hàng của khách kèm `items`) |

---

## 2. Danh sách Tệp đã Thêm mới / Chỉnh sửa

### 2.1. Tệp thêm mới
1. [`apps/admin-web/src/features/customers/types.ts`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/admin-web/src/features/customers/types.ts): Định nghĩa `CustomerAddressItem`, `CustomerItem`, `CustomerDetail`, `ListCustomersParams`, `ListCustomersResponse`, `CustomerOrderHistoryItem`.
2. [`apps/admin-web/src/features/customers/api/customers.api.ts`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/admin-web/src/features/customers/api/customers.api.ts): Triển khai `customersApi` (`getCustomersList`, `getCustomerDetail`, `setCustomerStatus`, `getCustomerOrders`) kèm bộ chuẩn hóa dữ liệu sổ địa chỉ (`normalizeAddress`).
3. [`apps/admin-web/src/features/customers/hooks/use-customers.ts`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/admin-web/src/features/customers/hooks/use-customers.ts): Quản lý cache TanStack Query (`customerKeys`, `useCustomersList`, `useCustomerDetail`, `useCustomerOrders`, `useSetCustomerStatus`) và tự động invalidate danh sách/chi tiết khi đổi trạng thái.
4. [`apps/admin-web/src/features/customers/components/customer-management-view.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/admin-web/src/features/customers/components/customer-management-view.tsx): Giao diện quản lý khách hàng chuẩn Obsidian Architectural Theme:
   - Thanh tìm kiếm (`Họ tên`, `Email`, `Số điện thoại`) và bộ lọc trạng thái (`Hoạt động` / `Đã khóa`).
   - Bảng danh sách trên Desktop (`Table`) và danh sách thẻ trên Mobile (`SushiMobileCardList`).
   - Nút **Chi tiết** mở `ResponsiveModalDrawer` gồm thẻ tóm tắt hồ sơ (Tổng số đơn, Tổng chi tiêu hoàn thành, Ngày đăng ký) và 2 tab: **Sổ Địa Chỉ Đã Lưu** (`addresses`) & **Lịch Sử Đơn Đặt Hàng** (`orders`, cho phép bấm xem `OrderDetailModal`).
   - Nút **Khóa / Mở khóa tài khoản** kèm hộp thoại xác nhận (`modal.confirm`).
5. [`apps/admin-web/src/features/customers/index.ts`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/admin-web/src/features/customers/index.ts): Barrel export toàn bộ module `customers`.
6. [`apps/admin-web/src/app/(dashboard)/dashboard/customers/page.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/admin-web/src/app/(dashboard)/dashboard/customers/page.tsx): Route Next.js App Router `/dashboard/customers`.

### 2.2. Tệp chỉnh sửa
1. [`apps/admin-web/src/lib/endpoints.ts`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/admin-web/src/lib/endpoints.ts): Bổ sung nhóm `API_ENDPOINTS.CUSTOMERS` (`ROOT`, `BY_ID`, `STATUS`, `ORDERS_BY_USER`).
2. [`apps/admin-web/src/config/navigation.config.ts`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/admin-web/src/config/navigation.config.ts): Thêm mục điều hướng `customers` (`/dashboard/customers`, nhãn `dashboard.customers`, hiển thị cho `SUPER_ADMIN`, `BRANCH_MANAGER`, `CASHIER`).
3. [`apps/admin-web/src/locales/vi.json`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/admin-web/src/locales/vi.json) & [`apps/admin-web/src/locales/en.json`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/admin-web/src/locales/en.json): Bổ sung khóa `dashboard.customers` và toàn bộ namespace `customersPage` song ngữ Việt - Anh.

---

## 3. Kết quả Kiểm tra Typecheck, Lint & Build (`apps/admin-web`)

- `pnpm exec tsc --noEmit`: **Đạt** (`0` lỗi).
- `pnpm lint`: **Đạt** (`0` lỗi trên toàn bộ phân hệ `customers`).
- `pnpm build`: **Đạt** (`Next.js 16.4.6 (Turbopack)`, pre-render thành công `17/17` static routes bao gồm `/dashboard/customers`).

