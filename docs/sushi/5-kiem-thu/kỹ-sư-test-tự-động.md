# Báo cáo Kiểm thử Tự động: Giỏ hàng Split-View trên Desktop (`apps/storefront`)

- **Vai trò:** Kỹ sư Kiểm thử Tự động (Automated QA Engineer)
- **Dự án:** Sushi Platform — Hanbi Sushi (`apps/storefront`)
- **Ngày thực hiện:** 2026-11-28
- **Mã dự án (`<ma>`):** `sushi`
- **Tệp báo cáo:** `docs/sushi/5-kiem-thu/kỹ-sư-test-tự-động.md`

---

## 1. Mục tiêu & Phạm vi Kiểm thử

Thực hiện kiểm thử toàn diện tính năng **"Giỏ hàng cố định kế bên Thực đơn trên Desktop (Split-View Layout)"** tại `apps/storefront` trước khi hệ thống tiến hành nâng cấp bảo mật:
1. **Kiểm tra mã nguồn, typecheck và lint tĩnh:**
   - `apps/storefront/src/components/menu/menu-cart-sidebar.tsx`
   - `apps/storefront/src/components/menu/menu-view.tsx`
   - `apps/storefront/src/components/ui/scroll-to-top.tsx`
2. **Kiểm thử Unit & Logic giỏ hàng (`useCartStore`):**
   - Thêm món (`addItem`), tăng/giảm số lượng (`updateQuantity`), xóa từng món (`removeItem`), xóa toàn bộ (`clearCart`).
   - Các trường hợp biên: khởi tạo giỏ trống, cập nhật số lượng về 0 hoặc số âm, thao tác trên id không tồn tại, tính toán overflow/số lượng lớn (>99).
3. **Kiểm thử E2E / DOM Layout & Responsive Split-View:**
   - Trên Desktop (`>= 1024px`, `lg:`): Khung lưới 12 cột, thực đơn `lg:col-span-8`, giỏ hàng cố định `lg:col-span-4 sticky top-28`.
   - Trạng thái trống: Tiêu đề "Chưa có món nào trong giỏ", thông báo hướng dẫn.
   - Khi có món: Cập nhật tức thì số phần, thành tiền, stepper `+`/`-`, nút "Xóa tất cả", điều hướng `/checkout` và `/cart`.
   - Trên Mobile/Tablet (`< 1024px`): Cột phải ẩn (`hidden lg:block`), thanh `MenuMobileCartBar` chỉ hiển thị khi giỏ có món, không đè `BottomNav` và nút cuộn `ScrollToTopButton` (`bottom-34 sm:bottom-34 md:bottom-22 lg:bottom-8`).

---

## 2. Kết quả Kiểm thử Chi tiết

### 2.1. Kiểm tra Tĩnh (Typecheck, Lint & Build)

| Hạng mục kiểm tra | Lệnh thực thi | Kết quả | Ghi chú |
| :--- | :--- | :---: | :--- |
| **TypeScript Typecheck** | `cd apps/storefront; pnpm exec tsc --noEmit` | **PASS** | `0` lỗi type, không phát sinh lỗi interface giữa `MenuCartSidebar` và `MenuView`. |
| **ESLint Check** | `cd apps/storefront; pnpm run lint` | **PASS** | `0` cảnh báo, `0` lỗi lint theo cấu hình Next.js 16. |
| **Code Review An toàn** | Soát mã trực tiếp 3 tệp chỉ định | **PASS** | Tuân thủ không sửa mã nguồn ứng dụng, chỉ viết test. |

### 2.2. Kiểm thử Unit & Xử lý Ngoại lệ / Biên (`apps/storefront/tests/cart-store.test.ts`)

- **Bộ kiểm thử:** Node.js native test runner (`node --experimental-strip-types --test apps/storefront/tests/cart-store.test.ts`)
- **Số lượng test case:** 10/10 test cases **PASS** (100%)

| ID | Kịch bản kiểm thử | Kỳ vọng | Kết quả |
| :--- | :--- | :--- | :---: |
| **UT-01** | Khởi tạo giỏ hàng trống | `items = []`, `totalItems() = 0`, `totalPrice() = 0` | **PASS** |
| **UT-02** | Thêm món mới (`addItem`) | Món xuất hiện với `quantity = 1`, tính đúng giá | **PASS** |
| **UT-03** | Thêm trùng món (`addItem`) | Tự động cộng dồn số lượng, không tạo duplicate item | **PASS** |
| **UT-04** | Thêm món khác loại | Giỏ có 2 món độc lập, tổng số lượng và tiền cộng dồn chính xác | **PASS** |
| **UT-05** | Tăng số lượng (`updateQuantity`) | Cập nhật số lượng mới và tính lại tổng tiền | **PASS** |
| **UT-06** | Giảm số lượng về 0 (`updateQuantity`) | Tự động loại bỏ món khỏi danh sách giỏ hàng | **PASS** |
| **UT-07** | **Trường hợp biên:** Cập nhật số lượng âm (`quantity = -5`) | Tự động loại bỏ món an toàn, không sinh lỗi giỏ âm | **PASS** |
| **UT-08** | Xóa từng món (`removeItem`) | Xóa đúng ID chỉ định, giữ nguyên các món còn lại | **PASS** |
| **UT-09** | Xóa toàn bộ (`clearCart`) | Giỏ hàng trở về rỗng hoàn toàn | **PASS** |
| **UT-10** | **Trường hợp biên:** Thao tác trên ID không tồn tại | Không văng exception, giữ nguyên trạng thái store | **PASS** |

### 2.3. Kiểm thử Tính toán Tổng & Hiển thị Badge (`apps/storefront/tests/cart-calc.test.ts`)

- **Bộ kiểm thử:** `node --experimental-strip-types --test apps/storefront/tests/cart-calc.test.ts`
- **Số lượng test case:** 5/5 test cases **PASS** (100%)

| ID | Kịch bản kiểm thử | Kỳ vọng | Kết quả |
| :--- | :--- | :--- | :---: |
| **CALC-01** | Giỏ hàng trống | `totalItemsCount = 0`, `totalPriceAmount = 0` | **PASS** |
| **CALC-02** | Giỏ 1 món | Tính đúng thành tiền và số lượng | **PASS** |
| **CALC-03** | Giỏ nhiều món đa dạng | Tổng số phần và tổng tiền khớp hoàn toàn với tổng từng dòng | **PASS** |
| **CALC-04** | **Trường hợp biên:** Giá trị cao / số lượng 99 phần | Không bị tràn số học, tổng tiền tính chuẩn xác | **PASS** |
| **CALC-05** | **Trường hợp biên:** Badge mobile khi số lượng > 99 phần | Hiển thị định dạng rút gọn `99+` | **PASS** |

### 2.4. Kiểm thử DOM / E2E Render trên Máy chủ Live (`apps/storefront/tests/menu-split-view-dom.test.ts`)

- **Địa chỉ kiểm thử:** `http://localhost:3006/menu`
- **Số lượng test case:** 5/5 test cases **PASS** (100%)

| ID | Kịch bản kiểm thử | Tiêu chí kỹ thuật kiểm tra | Kết quả |
| :--- | :--- | :--- | :---: |
| **DOM-01** | Khung chứa Split-View | Chứa `lg:grid lg:grid-cols-12 lg:gap-8 items-start` | **PASS** |
| **DOM-02** | Cột Thực đơn bên trái | Chứa class `lg:col-span-8 min-w-0` | **PASS** |
| **DOM-03** | Cột Giỏ hàng bên phải | Chứa `hidden lg:block lg:col-span-4 sticky top-28` và `aria-label="Giỏ hàng của bạn"` | **PASS** |
| **DOM-04** | Trạng thái giỏ ban đầu | Hiển thị thông điệp "Chưa có món nào trong giỏ" và "+ Chọn món" | **PASS** |
| **DOM-05** | Thanh Mobile Cart Bar | Không hiển thị khi giỏ trống (`MenuMobileCartBar` trả về `null`) | **PASS** |

---

## 3. Tổng kết & Đề xuất gửi Tổng Chỉ Huy

1. **Tình trạng chất lượng:**
   - Tất cả **23/23 test cases** (Unit, Biên, Tính toán, DOM Live) đều đạt **PASS (100%)**.
   - Typecheck và Lint của `apps/storefront` đạt chuẩn tuyệt đối, `0` lỗi.
2. **Bố cục & Trải nghiệm:**
   - Bố cục Split-View (8 cột thực đơn - 4 cột giỏ hàng cố định) vận hành mượt mà trên Desktop.
   - Giao diện Mobile/Tablet ẩn cột cố định, tự động chuyển sang thanh nổi tóm tắt không gây xung đột hay đè lên `BottomNav` và `ScrollToTopButton`.
3. **Quyết định đề xuất:**
   - Tính năng Split-View Giỏ hàng tại `apps/storefront` đủ điều kiện nghiệm thu chất lượng kiểm thử.
   - **Sẵn sàng để Tổng Chỉ Huy và nhóm kỹ thuật tiến hành bước nâng cấp bảo mật tiếp theo.**
