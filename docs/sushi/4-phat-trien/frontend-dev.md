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


---

## TÍNH NĂNG TÀI KHOẢN KHÁCH HÀNG (PHƯƠNG ÁN 2 — GUEST & MEMBER SONG SONG) — `apps/storefront` (2026-11-29)

- **Vai trò thực hiện:** Lập trình viên Frontend (`Frontend Dev`)
- **Phạm vi:** Chỉ chỉnh sửa mã nguồn Storefront (`apps/storefront`), giữ nguyên `apps/api` (thuộc `Backend Dev`). Hỗ trợ song song cả **Khách đặt món không cần đăng nhập (Guest)** và **Khách hàng thành viên** qua HttpOnly JWT cookies (`credentials: "include"`).

### 1. Giả định & Đối chiếu Hợp đồng API
- **Đường dẫn báo cáo:** Tiếp tục ghi tại [`docs/sushi/4-phat-trien/frontend-dev.md`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/docs/sushi/4-phat-trien/frontend-dev.md) (`<ma> = sushi`); lệnh kiểm tra chạy trực tiếp trong `apps/storefront` do `pnpm-workspace.yaml` gốc không khai báo `packages:`.
- **Hợp đồng `CustomerAddress` & Endpoint Auth:** Gửi đúng trường được Backend whitelist (`{ label, recipientName, recipientPhone, address, ward, district, province, isDefault }`) tới `/api/auth/addresses`, `/api/auth/profile`, `/api/auth/change-password`, `/api/auth/me`, `/api/auth/login`, `/api/auth/register`, `/api/auth/refresh`, `/api/auth/logout`, và `/api/orders/my-orders` (`{ items, total, page, limit }`); chuẩn hóa phòng thủ cả trường chuẩn lẫn biến thể kế thừa khi đọc phản hồi.

### 2. Tệp đã Thêm mới / Chỉnh sửa

#### Tệp thêm mới
1. [`apps/storefront/src/lib/auth-store.ts`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/lib/auth-store.ts): Zustand store `useAuthStore` quản lý phiên (`syncSession` chống gọi trùng, `login`, `register` tự đăng nhập nối tiếp nếu không có `tokens`, `logout`, điều khiển `authModalOpen` / `authModalTab`).
2. [`apps/storefront/src/hooks/use-auth.ts`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/hooks/use-auth.ts): Hook `useAuth()` tự đồng bộ phiên `/api/auth/me` một lần khi khởi động.
3. [`apps/storefront/src/components/auth/auth-modal.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/components/auth/auth-modal.tsx): Modal **Đăng nhập** & **Tạo tài khoản** đồng bộ thẩm mỹ Storefront, kiểm tra Email / SĐT (`VIETNAM_PHONE_REGEX`) / mật khẩu >= 8 ký tự, kèm nút cho phép tiếp tục đặt món như Khách.
4. [`apps/storefront/src/components/account/account-view.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/components/account/account-view.tsx) & [`apps/storefront/src/app/account/page.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/app/account/page.tsx): Trang `/account` bọc `<Suspense>`, gồm trạng thái mời đăng nhập cho Khách và 3 tab cho Thành viên: **Hồ sơ cá nhân** (sửa tên/SĐT, đổi mật khẩu), **Sổ địa chỉ** (CRUD + đặt mặc định + tích hợp `AddressSelectionModal` chọn Phường/Xã TP.HCM), **Lịch sử đơn hàng** (`useMyOrders`, badge trạng thái và link `/track-order`).

#### Tệp chỉnh sửa
1. [`apps/storefront/src/types/api.types.ts`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/types/api.types.ts): Bổ sung types `CustomerProfile`, `CustomerAuthResponse`, `LoginCustomerPayload`, `RegisterCustomerPayload`, `UpdateCustomerProfilePayload`, `ChangeCustomerPasswordPayload`, `CustomerAddress`, `CustomerAddressPayload`, `CustomerOrderItem`.
2. [`apps/storefront/src/lib/api.ts`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/lib/api.ts): Bổ sung `fetchAuthApi` (`credentials: "include"`, tự động xếp hàng refresh 401 qua `/api/auth/refresh`), bộ API auth/profile/address/my-orders và gắn `credentials: "include"` cho `createOrder`, `trackOrder`, `cancelGuestOrder`.
3. [`apps/storefront/src/hooks/use-queries.ts`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/hooks/use-queries.ts): Thêm `queryKeys.customerAddresses`, `queryKeys.myOrders`, `useCustomerAddresses`, `useMyOrders`.
4. [`apps/storefront/src/components/providers/query-provider.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/components/providers/query-provider.tsx): Gắn `AuthSessionBootstrap` (`useAuth()`) và `<AuthModal />` toàn cục bên trong `QueryClientProvider`.
5. [`apps/storefront/src/components/layout/account-dropdown.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/components/layout/account-dropdown.tsx): Giữ nguyên tiện ích Guest kèm CTA **"Đăng nhập / Tạo tài khoản"**; khi đã đăng nhập hiển thị tên, email/SĐT, huy hiệu **"Thành viên"**, liên kết `/account`, `/account?tab=orders`, `/track-order` và nút **"Đăng xuất"** dọn cache React Query.
6. [`apps/storefront/src/components/checkout/checkout-view.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/components/checkout/checkout-view.tsx): Tích hợp tự động điền thông tin người nhận & địa chỉ mặc định (dạng draft nullable, không ghi đè trường người dùng đã nhập và kích hoạt tính phí ship tự động), bộ chọn nhanh **"Sổ địa chỉ của tôi"**, gợi ý đăng nhập nhẹ nhàng cho Guest và invalidate `myOrders` sau `createOrder`.

### 3. Kết quả Kiểm tra sau Chỉnh sửa cuối (`apps/storefront`)
- `pnpm exec tsc --noEmit`: **Đạt** (`0` lỗi).
- `pnpm lint`: **Đạt** (`eslint`, `0` lỗi, tuân thủ `react-hooks/set-state-in-effect`).
- `pnpm build`: **Đạt** (`Next.js 16.4.6 (Turbopack)`, build thành công `11/11` static/partial-prerender routes bao gồm `/account`).
- Unit test Store & Auth API (`node --experimental-strip-types --test`, mock `fetch` trong scratch): **Đạt `5/5`** (`createOrder` `credentials: "include"`, `fetchMyOrders` unwrap `{ items }`, refresh 401 `/api/auth/refresh` + retry `/api/auth/me`, chuẩn hóa `fetchCustomerAddresses`, và luồng `useAuthStore` `register`/`login`/`syncSession`/`logout`).


---

## NÂNG CẤP UX/UI MOBILE NAVIGATION & TRANG ĐĂNG NHẬP / ĐĂNG KÝ `/account` (2026-11-29)

- **Vai trò thực hiện:** Lập trình viên Frontend (`Frontend Dev`)
- **Phạm vi:** `apps/storefront` (theo chỉ đạo Chủ tịch qua Tech Lead).

### 1. Các tệp thêm mới & chỉnh sửa
1. [`apps/storefront/src/components/layout/bottom-nav.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/components/layout/bottom-nav.tsx):
   - Thay thế tab thứ 4 (`Giỏ hàng`) bằng tab **"Tài khoản"** trỏ tới `/account` với icon `User` (từ `lucide-react`) vì Header Mobile đã có sẵn nút Giỏ hàng kèm badge số lượng.
   - Đánh dấu active khi `pathname.startsWith("/account")`, `"/login"` hoặc `"/register"`; hiển thị chấm tròn xanh (`bg-emerald-500`) khi `isMounted && isAuthenticated`.
2. [`apps/storefront/src/components/layout/header.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/components/layout/header.tsx):
   - Bổ sung thẻ truy cập nhanh **Tài khoản thành viên (`/account`)** trong Mobile Drawer Menu (`Sheet` bên trái): hiển thị tên khách hàng, email, huy hiệu **"Thành viên"** & chấm trạng thái khi đã đăng nhập, hoặc thẻ CTA **"Đăng nhập / Tạo tài khoản"** khi là khách vãng lai.
3. [`apps/storefront/src/components/auth/auth-form-panel.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/components/auth/auth-form-panel.tsx) *(Mới)* & [`apps/storefront/src/components/auth/auth-modal.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/components/auth/auth-modal.tsx):
   - Tách toàn bộ form **Đăng nhập / Tạo tài khoản** (tab chuyển đổi mượt mà, icon dẫn hướng, ẩn/hiện mật khẩu, validate đầu vào, invalidation cache React Query) thành `AuthFormPanel` dùng chung giữa `/account` và `AuthModal`, không trùng lặp logic.
   - Đồng bộ `AuthModal` với phần header nền tối `#0b0e14` họa tiết `seigaiha` từ `japanese-patterns.ts` và điểm nhấn vàng `#d4a853`.
4. [`apps/storefront/src/components/account/account-view.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/components/account/account-view.tsx):
   - Thiết kế lại trạng thái chưa đăng nhập thành **Full-page Split Layout (`AccountAuthSplitView`)**:
     - Cột trái / Banner Mobile nền tối `#0b0e14` kết hợp họa tiết `getJapanesePatternDataUri("seigaiha", 0.18, "#d4a853")`, tiêu đề serif và 3 đặc quyền thành viên (*Lưu sổ địa chỉ giao nhanh 1 chạm*, *Theo dõi & lưu trữ toàn bộ lịch sử đơn mua*, *Ưu đãi & chăm sóc thành viên Hanbi*).
     - Cột phải render trực tiếp `<AuthFormPanel />` đồng bộ query `?mode=login` / `?mode=register`, kèm liên kết *"Tiếp tục với tư cách Khách vãng lai →"* (`/menu`) và *"Tra cứu đơn hàng bằng mã đơn →"* (`/track-order`).

### 2. Giả định hợp lý & Kiểm tra chất lượng (`apps/storefront`)
- **Giả định:** Giữ tab thứ 4 trên `BottomNav` luôn là `"Tài khoản"` kể cả khi cửa hàng tắt đặt món trực tuyến (vì Header Mobile đã chuyển nút Giỏ hàng sang nút Hotline gọi món, giúp khách vẫn quản lý được tài khoản và lịch sử đơn hàng).
- `pnpm exec tsc --noEmit`: **Đạt** (`0` lỗi).
- `pnpm lint`: **Đạt** (`eslint`, `0` lỗi).
- `pnpm build`: **Đạt** (`Next.js 16.4.6 (Turbopack)`, `11/11` routes bao gồm `/account`).
- Unit test (`node --experimental-strip-types --test`, mock `fetch` trong scratch): **Đạt `5/5`** (kiểm tra hồi quy auth/checkout/address API).


---

## CHUYỂN ĐỔI DEDICATED PAGE `/account` & TÁI THIẾT KẾ JAPANESE EDITORIAL (`storefront-editorial-auth-page`, 2026-11-29)

- **Vai trò thực hiện:** Lập trình viên Frontend (`Frontend Dev`)
- **Tài liệu thiết kế đối chiếu:**
  - [`docs/storefront-editorial-auth-page/3-thiet-ke/thiết-kế-ux.md`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/docs/storefront-editorial-auth-page/3-thiet-ke/thiết-kế-ux.md)
  - [`docs/storefront-editorial-auth-page/3-thiet-ke/thiet-ke-ui.md`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/docs/storefront-editorial-auth-page/3-thiet-ke/thiet-ke-ui.md)

### 1. Gỡ bỏ hoàn toàn Popup `AuthModal` & Điều hướng `?redirect=`
1. [`apps/storefront/src/components/providers/query-provider.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/components/providers/query-provider.tsx): Gỡ `<AuthModal />` khỏi `AuthSessionBootstrap` (chỉ giữ `useAuth()` đồng bộ phiên). *(Ghi chú quy trình: tệp [`auth-modal.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/components/auth/auth-modal.tsx) được vô hiệu hóa trả về `null` và không còn được import/mount thay vì xóa tệp trên đĩa để tuân thủ quy tắc xin phép khi xóa tệp).*
2. [`apps/storefront/src/components/layout/account-dropdown.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/components/layout/account-dropdown.tsx): Chuyển popover sang `rounded-lg shadow-lg`, thay nút popup bằng `<Link href="/account?mode=login">` kèm link phụ `<Link href="/account?mode=register">`.
3. [`apps/storefront/src/components/checkout/checkout-view.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/components/checkout/checkout-view.tsx): Chuyển thanh gợi ý khách vãng lai sang `rounded-lg border-l-2 border-l-primary/70`, dẫn tới `/account?mode=login&redirect=/checkout` và `/account?mode=register&redirect=/checkout` thay cho `openAuthModal`.
4. [`apps/storefront/src/lib/auth-store.ts`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/lib/auth-store.ts): Bổ sung `resolveSafeRedirectPath` chỉ cho phép đường dẫn nội bộ tương đối (`/...`, chặn `//`, `https://`, `\`). Khi đổi tab tại `/account`, bảo toàn tham số `redirect`; sau khi đăng nhập/đăng ký thành công sẽ `router.push(safeRedirect)` nếu hợp lệ.
5. [`apps/storefront/src/components/layout/header.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/components/layout/header.tsx): Đồng bộ thẻ truy cập nhanh trong Mobile Drawer sang `rounded-lg` và `/account?mode=login` cho khách.

### 2. Thiết kế chuẩn Japanese Editorial / Magazine Craft (Loại bỏ AI Slop)
1. [`apps/storefront/src/components/auth/auth-form-panel.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/components/auth/auth-form-panel.tsx):
   - Chuyển sang **Underline Editorial Tabs** (`border-b border-border/70`, active `border-b-2 border-primary -mb-px`), banner lỗi `rounded-lg border-l-2 border-l-destructive`, input `rounded-lg h-11 px-3.5` (loại bỏ toàn bộ icon bên trái input, giữ nút `Eye`/`EyeOff` bên phải ô mật khẩu với `aria-pressed`), và nút Submit phẳng `rounded-lg` kèm mũi tên `ArrowRight`.
2. [`apps/storefront/src/components/account/account-view.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/components/account/account-view.tsx):
   - Loại bỏ hoàn toàn `#d4a853`, `#0b0e14`, `seigaiha`, `blur-3xl`, `Sparkles`, pill badge, `rounded-3xl`/`rounded-2xl`.
   - **`AccountAuthSplitView`**: Grid `max-w-6xl`, `lg:grid-cols-12 gap-10 lg:gap-14 items-start`; Mobile đưa cột Form lên trước (`order-1 lg:order-2`) và cột Visual Editorial xuống dưới (`order-2 lg:order-1`).
   - **Cột Trái:** Khung ảnh `SafeImage` (`Fig. 01`, `aspect-[16/10] sm:aspect-[5/4]`, fallback `/images/placeholder-dish.svg`, ưu tiên ảnh từ `useStoreConfig().brandStory.craftTiles[0]`), thẻ Con dấu Kanji `和` đặt lệch góc chồng cạnh dưới ảnh, và danh sách 3 đặc quyền **Editorial Spec List** (`01`, `02`, `03` `font-serif italic` + `border-l-2 border-primary/70`).
   - **Cột Phải:** Thẻ form `rounded-lg`, eyebrow `h-px w-8 bg-primary`, tiêu đề H1 serif, `<AuthFormPanel />`, và lối tắt gạch chân tạp chí tới `/checkout` (nếu có `redirect`), `/menu`, `/track-order`.
   - **`AccountDashboard` & các Tab:** Đồng bộ toàn bộ sang `rounded-lg`, gỡ badge `Sparkles` và icon bên trái input ở `ProfileTab`, chuyển thanh điều hướng sang Underline Editorial Tabs.

### 3. Kết quả Kiểm định (`apps/storefront`)
- Scan kiểm tra trong 6 tệp tài khoản/xác thực/thanh toán: Không còn `#d4a853`, `#0b0e14`, `blur-3xl`, `openAuthModal` hay `<AuthModal`.
- `pnpm exec tsc --noEmit`: **Đạt** (`0` lỗi).
- `pnpm lint`: **Đạt** (`eslint`, `0` lỗi).
- Unit test (`node --experimental-strip-types --test`, mock `fetch` trong scratch): **Đạt `6/6`** (gồm test `resolveSafeRedirectPath` chặn open redirect).
- `pnpm build`: **Đạt** (`Next.js 16.4.6 (Turbopack)`, `11/11` routes gồm `/account`).


---

## CẬP NHẬT AUTH CARD THEO MẪU MOBILE CỦA CHỦ TỊCH (JAPANESE WASHI & CINNABAR PILL CRAFT, 2026-11-29)

- **Vai trò thực hiện:** Lập trình viên Frontend (`Frontend Dev`)
- **Tài liệu & Mẫu tham chiếu:**
  - [`docs/storefront-editorial-auth-page/3-thiet-ke/thiết-kế-ux.md`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/docs/storefront-editorial-auth-page/3-thiet-ke/thiết-kế-ux.md)
  - [`docs/storefront-editorial-auth-page/3-thiet-ke/thiet-ke-ui.md`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/docs/storefront-editorial-auth-page/3-thiet-ke/thiet-ke-ui.md)
  - Hình mẫu Mobile: `E:\Workspace\DuAnCaNhan\sushi-platform\.agent-media\1795922989749-yad1e-image.png`

### 1. Hạng mục đã triển khai
1. **Hỗ trợ 3 chế độ xác thực (`login` | `register` | `forgot`)**:
   - [`apps/storefront/src/lib/auth-store.ts`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/lib/auth-store.ts): Cập nhật `AuthMode = "login" | "register" | "forgot"` (giữ alias `AuthModalTab` tương thích).
2. **Ẩn Header & BottomNav trên Mobile khi chưa đăng nhập tại `/account`**:
   - [`apps/storefront/src/components/layout/header.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/components/layout/header.tsx) & [`apps/storefront/src/components/layout/bottom-nav.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/components/layout/bottom-nav.tsx): Khi `pathname === "/account"` và `!isAuthenticated`, ẩn `Header` (`hidden md:block`) và `BottomNav` (trả về `null`) trên màn hình di động để giữ không gian Full-screen Native App; tự hiển thị lại ngay khi đăng nhập thành công.
3. **Auth Card dạng Pill Nhật Bản (`AuthFormPanel`)**:
   - [`apps/storefront/src/components/auth/auth-form-panel.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/components/auth/auth-form-panel.tsx): Bỏ thanh tab trên đầu; đặt nút Back tròn `<` góc trái trên (`forgot -> login`; `login`/`register -> redirect || "/"`), con dấu Hanko đỏ `和`, tiêu đề Serif + mô tả căn giữa. Dùng `PillInputField` (`h-13 rounded-full`) kèm `<label className="sr-only">`, `aria-label` và icon badge tròn bên trái (`Mail`, `Lock`, `User`, `Phone`), hàng **"Ghi nhớ đăng nhập" + "Quên mật khẩu?"**, màn **Tạo tài khoản** có ô **Xác nhận mật khẩu**, màn **Quên mật khẩu** xác nhận email kèm Hotline hỗ trợ, nút CTA `h-13 rounded-full bg-primary`, link chuyển chế độ inline dưới CTA, và 2 nút pill **"Đặt món vãng lai"** + **"Tra cứu đơn mua"** ở chân card.
4. **Bố cục Đáp ứng & Đồng bộ Pill**:
   - [`apps/storefront/src/components/account/account-view.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/components/account/account-view.tsx): Mobile (`< 1024px`) ẩn cột Editorial (`hidden lg:flex`), chỉ hiện Soft Card (`max-w-[440px] rounded-[28px] sm:rounded-[32px] bg-muted/35 dark:bg-card/90`); Desktop (`>= 1024px`) ghép đôi cột Visual Editorial (`Fig. 01`, triện `和`, `01–03`) bên trái và Soft Pill Auth Card bên phải.
   - [`apps/storefront/src/components/layout/account-dropdown.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/components/layout/account-dropdown.tsx) & [`apps/storefront/src/components/checkout/checkout-view.tsx`](file:///E:/Workspace/DuAnCaNhan/sushi-platform/apps/storefront/src/components/checkout/checkout-view.tsx): Cập nhật nút điều hướng sang dạng Pill `rounded-full`.

### 2. Giả định & Kết quả Kiểm định (`apps/storefront`)
- **Giả định:** Màn **"Quên mật khẩu"** xử lý xác nhận định dạng email phía client và hiển thị hướng dẫn khôi phục kèm Hotline từ `useStoreConfig()` do backend chưa có endpoint reset-password token qua email; nút **Ghi nhớ đăng nhập** giữ trạng thái tùy chọn giao diện (không lưu mật khẩu xuống `localStorage`).
- Scan kiểm tra trong 6 tệp tài khoản/xác thực/thanh toán: `0` kết quả `#d4a853`, `#0b0e14`, `blur-3xl`, `openAuthModal`, `<AuthModal`.
- `pnpm exec tsc --noEmit`: **Đạt** (`0` lỗi).
- `pnpm lint`: **Đạt** (`eslint`, `0` lỗi).
- Unit test (`node --experimental-strip-types --test`, mock `fetch` trong scratch): **Đạt `7/7`** (gồm `AuthMode` 3 trạng thái & `resolveSafeRedirectPath`).
- `pnpm build`: **Đạt** (`Next.js 16.4.6 (Turbopack)`, `11/11` routes gồm `/account`).
