# Báo cáo Kiểm thử Split-View Giỏ hàng `/menu` & Nâng cấp Bảo mật Next.js — Hanbi Sushi

- **Vai trò thực hiện:** Lập trình viên Frontend (`Frontend Dev`)
- **Ngày thực hiện:** 2026-11-28
- **Giả định hợp lý (Assumption):** Đường dẫn báo cáo mặc định `docs/<ma>/4-phat-trien/frontend-dev.md` tiếp tục được cập nhật tại `E:\Workspace\DuAnCaNhan\sushi-platform\docs\sushi\4-phat-trien\frontend-dev.md` (`<ma> = sushi`). Do `sushi-platform/pnpm-workspace.yaml` chỉ khai báo `allowBuilds` (không có `packages:` để dùng `--filter storefront`), các lệnh kiểm tra sau nâng cấp được chạy trực tiếp trong `apps/storefront` và `apps/admin-web`.

---

## BƯỚC 1 — Kết quả Kiểm thử Giao diện & Chức năng Giỏ hàng `/menu`

### 1.1. Unit Test Store (`useCartStore`)
- Thực thi bằng `node --experimental-strip-types --test` trên `apps/storefront/src/lib/cart-store.ts` (mock `localStorage` trong scratch test):
  - Trạng thái khởi tạo trống (`items = []`, `totalItems() = 0`, `totalPrice() = 0`).
  - `addItem` cộng dồn số lượng đúng khi thêm trùng món; `updateQuantity(id, 0)` tự động xóa món; `removeItem` xóa đúng món chỉ định; `clearCart` làm trống toàn bộ giỏ; `totalItems()` và `totalPrice()` khớp 100% (`1/1 test pass`).

### 1.2. Kiểm thử E2E trình duyệt thực tế (`http://localhost:3006/menu` + API `:3000`)
- Thực thi qua Playwright (Chromium headless) với `0 console error`, `0 page error`:
  - **Desktop (`1440x900`) — Bố cục & Empty State:**
    - Xác nhận wrapper `lg:grid-cols-12`, cột trái `lg:col-span-8` hiển thị lưới 3 cột (`gridColsCount = 3`), `9` món/trang (`ITEMS_PER_PAGE = 9`).
    - Cột phải `MenuCartSidebar` (`aside[aria-label="Giỏ hàng của bạn"]`) hiển thị bên phải (`asideRect.left: 964 >= gridRect.right: 932`), `position: sticky`, `top: 112px` (`top-28`). Khi cuộn `600px`, sidebar bám cố định tại `top: 112px` và không đè thanh lọc danh mục (`catRect.right: 932 < asideRect.left: 964`).
    - Trạng thái trống hiển thị đúng `"Giỏ hàng của bạn"`, `"0 phần"`, `"Chưa có món nào trong giỏ"` và câu gợi ý `"+ Chọn món"`. Thanh `MenuMobileCartBar` ẩn hoàn toàn trên Desktop.
  - **Desktop — Nghiệp vụ Giỏ hàng trực tiếp:**
    - Thêm món 1 (`35.000đ`) -> sidebar hiện `1 phần`, `"Bao bì & đá gel giữ lạnh: Miễn phí"`, `"Tạm tính (1 phần): 35.000 đ"`, nút `"Tiến hành đặt hàng"` (`/checkout`) và `"Xem chi tiết giỏ hàng"` (`/cart`).
    - Tăng số lượng món 1 trong sidebar -> tổng lên `2 phần` (`70.000 đ`), stepper ở thẻ món bên trái đồng bộ tức thì lên `2`.
    - Thêm món 2 (`49.000đ`) -> `3 phần` (`119.000 đ`); giảm món 1 -> `2 phần` (`84.000 đ`); xóa món 2 bằng nút `Trash2` -> `1 phần` (`35.000 đ`); bấm `"Xóa tất cả"` -> trở về Empty State `0 phần`.
    - Chuyển Dark/Light mode -> nền thẻ sidebar đổi tương thích (`lab(100 0 0)` vs `lab(6.14 -0.38 -5.17)`). Dữ liệu persist trong `localStorage` (`sushi-storefront-cart`).
  - **Mobile (`390x844`) & Tablet (`768x1024`) — Responsive & Chống đè:**
    - Mobile (`390x844`): `MenuCartSidebar` ẩn (`display: none`); `MenuMobileCartBar` hiện ở đáy (`top: 722, bottom: 780`), không đè `BottomNav` (`top: 844`) và khi cuộn `600px`, `ScrollToTopButton` (`top: 664, bottom: 708`) nằm phía trên, không đè nút `"Đặt hàng"`.
    - Tablet (`768x1024`): lưới 3 cột, `BottomNav` ẩn (`md:hidden`), `MenuMobileCartBar` hiện tại `top: 949.5..1008`, `ScrollToTopButton` nằm phía trên (`top: 884.6..932.3`), không chồng lấn.

---

## BƯỚC 2 — Nâng cấp Bảo mật Next.js & Kiểm tra sau Nâng cấp

### 2.1. Phiên bản trước & sau nâng cấp
- **`apps/storefront`** ([package.json](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/package.json), [pnpm-lock.yaml](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/pnpm-lock.yaml)):
  - `next`: `16.4.2` → **`16.4.6`**
  - `eslint-config-next`: `16.4.2` → **`16.4.6`**
- **`apps/admin-web`** ([package.json](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/admin-web/package.json), [pnpm-lock.yaml](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/admin-web/pnpm-lock.yaml)):
  - `next`: `16.4.2` → **`16.4.6`** (cùng dính phiên bản `16.4.2` nên đã vá đồng bộ)
  - `eslint-config-next`: `16.4.2` → **`16.4.6`**

### 2.2. Kết quả chạy kiểm tra sau nâng cấp
- **`apps/storefront`:**
  - `pnpm exec tsc --noEmit`: **Đạt** (`0` lỗi).
  - `pnpm lint`: **Đạt** (`0` lỗi, `0` cảnh báo).
  - `pnpm build`: **Đạt** (`Next.js 16.4.6 (Turbopack)`, hết cảnh báo lỗ hổng bảo mật, `10/10` static pages).
- **`apps/admin-web`:**
  - `pnpm exec tsc --noEmit`: **Đạt** (`0` lỗi).
  - `pnpm lint`: **Đạt** (`0` lỗi, `5` cảnh báo pre-existing tại `order-detail-modal.tsx`, `branch-management-view.tsx`, `shipping-management-view.tsx`).
  - `pnpm build`: **Đạt** (`Next.js 16.4.6 (Turbopack)`, `16/16` static pages).
- **Lưu ý vận hành:** Đã khởi động lại 2 tiến trình dev (`storefront` cổng `3006` và `admin-web` cổng `3005`) trên phiên bản `Next.js 16.4.6`, xác nhận `http://localhost:3006/menu` và `http://localhost:3005` phản hồi HTTP `200`, đồng thời chạy lại toàn bộ kịch bản Playwright E2E trên `Next.js 16.4.6` đạt 100% (`0 console error`, `0 page error`).


---

## ĐỢT TÁI THIẾT KẾ JAPANESE CULINARY EDITORIAL & CRAFT (2026-11-28)

### 1. Các tệp đã tái thiết kế
1. `E:\Workspace\DuAnCaNhan\sushi-platform\apps\storefront\src\components\home\brand-story-section.tsx`
2. `E:\Workspace\DuAnCaNhan\sushi-platform\apps\storefront\src\components\home\order-steps-section.tsx`
3. `E:\Workspace\DuAnCaNhan\sushi-platform\apps\storefront\src\components\layout\account-dropdown.tsx`

### 2. Quyết định thiết kế & kỹ thuật chính
- **`BrandStorySection` (Asymmetric Editorial Showcase):** Loại bỏ thẻ Gradient đỏ và 3 hộp tròn SaaS. Giữ nguyên `id="brand-story"` và toàn bộ trường CMS từ `useStoreConfig().brandStory` (`cardKanji`, `cardBadge`, `cardTitle`, `cardQuote`, `cardSignature`, `storyLabel`, `storyHeading`, `storyParagraph1/2`, `pillars`, `craftTiles`). Cột trái (`lg:col-span-6`) bố cục 2 ảnh bất đối xứng (`Fig. 01` tỉ lệ `5/4`, `Fig. 02` tỉ lệ `4/3` đặt lệch góc) cùng thẻ con dấu Kanji nền thanh lịch (`bg-background/95 dark:bg-card/95 backdrop-blur-md`). Cột phải (`lg:col-span-6`) hiển thị tiêu đề `font-serif`, nội dung thoáng ('Ma - 間'), 3 cam kết dạng **Editorial Spec List** (`01`, `02`, `03` với `border-l-2 border-primary/70` và đường chia mảnh `divide-y`), kèm CTA `"Khám phá thực đơn đặc trưng"` dẫn `/menu`.
- **`OrderStepsSection` (Minimalist Editorial Process Strip):** Bỏ 3 Card SaaS, giảm chiều cao dọc (~35–40% với `py-9 md:py-12`), đặt tiêu đề `font-serif` bên trái ngang hàng link `"Xem thực đơn & Đặt món"` bên phải trên Desktop, kết nối 3 bước trên dải liền mạch (`border-y divide-y md:divide-x`) kèm nhãn `STEP 01..03` và thời gian cam kết (`~1 phút`, `Tự động định tuyến`, `30–45 phút`).
- **`AccountDropdown` (Clean Order & Utility Popover):** Loại bỏ badge `Guest`, bỏ các ô màu xanh/đỏ và mục `"Thực đơn trực tuyến"` trùng Header; thay bằng header `"Khách đặt món trực tuyến"`, thẻ đơn gần nhất (nếu có `recentOrder`), và 3 tiện ích đơn sắc (`Tra cứu & Theo dõi đơn hàng`, `Giỏ hàng hiện tại` đồng bộ `useCartStore`, `Tổng đài hỗ trợ đơn hàng` từ `useStoreConfig().contactPhone`).

### 3. Kết quả kiểm tra sau chỉnh sửa
- `pnpm exec tsc --noEmit`: **Đạt** (0 lỗi).
- `pnpm lint`: **Đạt** (0 lỗi, 0 cảnh báo).
- `pnpm build`: **Đạt** (`Next.js 16.4.6 (Turbopack)`, `10/10` static pages).
