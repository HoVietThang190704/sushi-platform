# Tài liệu Phát triển Tổng hợp: Trang Quản lý Khách hàng (Customer Management - Phương án 2)

- **Mã dự án:** `sushi`
- **Giai đoạn:** 4 - Phát triển (`docs/sushi/4-phat-trien.md`)
- **Trưởng nhóm Kỹ thuật (Tech Lead):** Phụ trách kiến trúc, hợp đồng API/Types và tích hợp `apps/admin-web`
- **Ngày cập nhật:** 2026-11-29

---

## 1. Danh sách Tệp Thêm mới & Chỉnh sửa

### 1.1. Tệp thêm mới trên `apps/admin-web`
1. [`apps/admin-web/src/features/customers/types.ts`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/admin-web/src/features/customers/types.ts): Định nghĩa kiểu dữ liệu `CustomerAddressItem`, `CustomerItem`, `CustomerDetail`, `ListCustomersParams`, `ListCustomersResponse` và `CustomerOrderHistoryItem`.
2. [`apps/admin-web/src/features/customers/api/customers.api.ts`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/admin-web/src/features/customers/api/customers.api.ts): Kết nối 4 endpoint Backend (`GET /api/customers`, `GET /api/customers/:id`, `PATCH /api/customers/:id/status`, `GET /api/orders/customer/:userId`) kèm hàm chuẩn hóa địa chỉ `normalizeAddress`.
3. [`apps/admin-web/src/features/customers/hooks/use-customers.ts`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/admin-web/src/features/customers/hooks/use-customers.ts): Các React Query hooks (`useCustomersList`, `useCustomerDetail`, `useCustomerOrders`, `useSetCustomerStatus`) kèm cơ chế tự động làm mới cache.
4. [`apps/admin-web/src/features/customers/components/customer-management-view.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/admin-web/src/features/customers/components/customer-management-view.tsx): Giao diện quản lý khách hàng thành viên (bảng Desktop, thẻ Mobile, tìm kiếm, lọc trạng thái, khóa/mở khóa tài khoản, Drawer/Modal xem chi tiết Sổ địa chỉ & Lịch sử đơn hàng tích hợp `OrderDetailModal`).
5. [`apps/admin-web/src/features/customers/index.ts`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/admin-web/src/features/customers/index.ts): Barrel export cho module `features/customers`.
6. [`apps/admin-web/src/app/(dashboard)/dashboard/customers/page.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/admin-web/src/app/(dashboard)/dashboard/customers/page.tsx): Trang `/dashboard/customers` trên cổng quản trị.

### 1.2. Tệp chỉnh sửa trên `apps/admin-web`
1. [`apps/admin-web/src/lib/endpoints.ts`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/admin-web/src/lib/endpoints.ts): Bổ sung nhóm endpoint `CUSTOMERS` (`ROOT`, `BY_ID`, `STATUS`, `ORDERS_BY_USER`).
2. [`apps/admin-web/src/config/navigation.config.ts`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/admin-web/src/config/navigation.config.ts): Thêm mục **"Khách hàng" (`customers`)** dẫn tới `/dashboard/customers`, phân quyền hiển thị cho `SUPER_ADMIN`, `BRANCH_MANAGER`, `CASHIER`.
3. [`apps/admin-web/src/locales/vi.json`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/admin-web/src/locales/vi.json) & [`apps/admin-web/src/locales/en.json`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/admin-web/src/locales/en.json): Bổ sung đầy đủ từ khóa song ngữ Việt - Anh (`dashboard.customers` và toàn bộ đối tượng `customersPage`).

---

## 2. Hướng dẫn Chạy thử (Verification Guide)

1. Khởi chạy hệ thống Backend API Gateway (`http://localhost:3000`) và cổng quản trị `apps/admin-web` (`http://localhost:3005`):
   ```powershell
   cd apps/admin-web
   pnpm dev
   ```
2. Đăng nhập bằng tài khoản có vai trò `SUPER_ADMIN`, `BRANCH_MANAGER` hoặc `CASHIER`.
3. Trên thanh điều hướng bên trái (Sidebar), chọn mục **Khách hàng** (`/dashboard/customers`):
   - Kiểm tra tìm kiếm theo Họ tên / Email / Số điện thoại và lọc theo trạng thái (`Hoạt động` / `Đã khóa`).
   - Bấm **Chi tiết** trên một khách hàng để mở bảng thông tin chi tiết gồm 2 tab: **Sổ Địa Chỉ Đã Lưu** và **Lịch Sử Đơn Đặt Hàng** (bấm vào từng đơn để xem `OrderDetailModal`).
   - Bấm biểu tượng **Khóa / Mở khóa** để thay đổi trạng thái hoạt động của tài khoản khách hàng.

---

## 3. Bảng Ánh xạ Tiêu chí Nghiệm thu (Acceptance Criteria Mapping)

| STT | Tiêu chí nghiệm thu | Trạng thái | Tệp thực hiện |
|---|---|---|---|
| 1 | Kết nối `GET /api/customers` (`search`, `isActive`, `page`, `limit`), `GET /api/customers/:id`, `PATCH /api/customers/:id/status`, `GET /api/orders/customer/:userId` | **Đạt** | `src/lib/endpoints.ts`, `src/features/customers/api/customers.api.ts`, `src/features/customers/hooks/use-customers.ts` |
| 2 | Thêm mục "Khách hàng" (Customers) vào `navigation.config.ts` cho `SUPER_ADMIN`, `BRANCH_MANAGER`, `CASHIER` | **Đạt** | `src/config/navigation.config.ts` |
| 3 | Bảng danh sách khách hàng hiển thị Họ tên, Email, SĐT, Trạng thái, Ngày đăng ký, nút Xem chi tiết (Sổ địa chỉ & Lịch sử đơn) và Khóa/Mở khóa | **Đạt** | `src/features/customers/components/customer-management-view.tsx`, `src/app/(dashboard)/dashboard/customers/page.tsx` |
| 4 | Bổ sung song ngữ đầy đủ vào `vi.json` và `en.json` | **Đạt** | `src/locales/vi.json`, `src/locales/en.json` |
| 5 | Kiểm tra build / typecheck của `admin-web` không có lỗi | **Đạt** | `pnpm exec tsc --noEmit` (0 lỗi), `pnpm lint` (0 lỗi), `pnpm build` (17/17 static pages) |

---

## 4. Kết quả Chạy Kiểm tra (Test & Build Results)

- **TypeScript Typecheck (`pnpm exec tsc --noEmit`):** Thành công (`0` lỗi).
- **ESLint (`pnpm lint`):** Thành công (`0` lỗi).
- **Production Build (`pnpm build`):** Thành công trên `Next.js 16.4.6 (Turbopack)`, kết xuất tĩnh 17/17 routes bao gồm `/dashboard/customers`.
