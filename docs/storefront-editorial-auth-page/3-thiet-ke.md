# Tài Liệu Đặc Tả Thiết Kế UX/UI Thống Nhất (Unified Design Specification)
**Mã yêu cầu:** `storefront-editorial-auth-page`  
**Dự án:** Hanbi Sushi Storefront (`apps/storefront`)  
**Hạng mục:** Trang Đăng Nhập / Tạo Tài Khoản / Khôi Phục Mật Khẩu Riêng Biệt (`/account`) — Tái thiết kế theo Mẫu Mobile Native Pill UI của Chủ tịch (`1795922989749-yad1e-image.png`) kết hợp Bản sắc Sushi Nhật Bản (Hanbi Sushi) & Loại bỏ hoàn toàn Popup `AuthModal`  
**Nhóm thực hiện:** Trưởng nhóm Thiết kế UX & Chuyên viên Thiết kế UI  
**Tài liệu thành phần:**
- Đặc tả UX: `docs/storefront-editorial-auth-page/3-thiet-ke/thiết-kế-ux.md`
- Đặc tả UI: `docs/storefront-editorial-auth-page/3-thiet-ke/thiet-ke-ui.md`

---

## 1. Tổng Quan Yêu Cầu & Chỉ Đạo Trực Tiếp Của Chủ Tịch (Founder)

1. **Chấm dứt hoàn toàn hành vi mở Popup (`AuthModal`), chuyển 100% sang Trang riêng biệt (`/account`):**
   - Mọi nút bấm **"Đăng nhập"** hoặc **"Tạo tài khoản"** tại `AccountDropdown` (Desktop Header), `Header` Drawer / `BottomNav` (Mobile) và trang `/checkout` đều điều hướng trực tiếp sang trang riêng `/account?mode=login` hoặc `/account?mode=register` (kèm `?redirect=/checkout` khi đi từ trang thanh toán để tự động quay lại sau khi đăng nhập xong).
   - Gỡ bỏ hoàn toàn `<AuthModal />` khỏi `AuthSessionBootstrap` trong `apps/storefront/src/components/providers/query-provider.tsx`.
2. **Thiết kế giao diện Mobile theo mẫu của Chủ tịch gửi (`.agent-media/1795922989749-yad1e-image.png`), custom theo bản sắc Sushi Nhật Bản:**
   - **Bố cục 3 màn hình (`mode=login` | `mode=register` | `mode=forgot`) kiểu Mobile Native Pill Card:**
     - **Nút Back tròn (`<`) ở góc trên bên trái:** Nút tròn `size-10 rounded-full bg-card border border-border/70 shadow-xs` chứa icon `ChevronLeft` để quay lại màn hình trước hoặc quay về `/checkout` / `/`.
     - **Centered Hero Header + Con dấu Triện đỏ Nhật Bản (Hanko Stamp `和`):** Ngay phía trên tiêu đề căn giữa (`Đăng nhập`, `Tạo tài khoản`, `Khôi phục mật khẩu` bằng font `Playfair Display`) đặt một con dấu triện đỏ Nhật Bản `和` (Wa - Hòa) nhỏ gọn tinh tế, kèm 2 dòng mô tả phụ căn giữa.
     - **Các ô nhập liệu dạng Viên Thuốc (Pill Input Fields `h-13 rounded-full`) có Icon bên trái:** Chiều cao `52px` (`h-13`), bo tròn `rounded-full`, nền trắng nổi nhẹ (`bg-card border-border/70 shadow-xs`), bên trái có badge icon tròn nhỏ gọn (`Mail`, `Lock`, `User`, `Phone`), bên phải ô mật khẩu có nút con mắt (`Eye`/`EyeOff`). **Không dùng các dòng `<label>` chữ in hoa đè phía trên** gây rối mắt như form cũ.
     - **Đầy đủ trường theo từng màn hình của ảnh mẫu:**
       - Màn **Đăng nhập (`login`)**: Địa chỉ Email, Mật khẩu, hàng phụ dưới ô mật khẩu gồm checkbox **`Ghi nhớ đăng nhập`** bên trái và nút **`Quên mật khẩu?`** bên phải.
       - Màn **Tạo tài khoản (`register`)**: Họ và tên, Số điện thoại (10 số chuẩn VN), Địa chỉ Email, Mật khẩu, và **Xác nhận mật khẩu** (đồng bộ với ô `Confirm Password` trong ảnh mẫu).
       - Màn **Khôi phục mật khẩu (`forgot`)**: Địa chỉ Email + nút Pill **`Tiếp tục`** + hộp phản hồi hướng dẫn & Hotline hỗ trợ nhanh.
     - **Nút Hành động chính (Primary Pill CTA) màu Đỏ Sơn Mài (`bg-primary rounded-full h-13`):** Thay màu xanh lá trong ảnh mẫu bằng màu **Đỏ Cinnabar / Sơn Mài Nhật Bản (`--primary`)** với bóng đổ mềm `shadow-md shadow-primary/20`.
     - **Bỏ thanh Tab ở trên đầu — Chuyển chế độ bằng dòng link căn giữa ngay dưới nút CTA:**
       - Dưới nút Đăng nhập: `Chưa có tài khoản? ` + **`Đăng ký ngay`** (`text-primary font-semibold`).
       - Dưới nút Tạo tài khoản: `Đã có tài khoản? ` + **`Đăng nhập tại đây`** (`text-primary font-semibold`).
     - **Khu vực chân Card ("Hoặc tiếp tục không cần tài khoản"):** Đường kẻ mảnh ngang `border-t` kèm dòng chữ nhỏ căn giữa và cặp nút Pill nổi `rounded-full bg-card shadow-xs` (**Đặt món ngay / Thanh toán Khách** & **Tra cứu đơn**).
3. **Ẩn Header & BottomNav trên Mobile khi đang ở màn hình Đăng nhập / Đăng ký (`/account` khi `!isAuthenticated`)** để màn hình di động sạch sẽ, tập trung 100% giống hệt một ứng dụng native như ảnh mẫu của Chủ tịch. Trên Desktop (`>= 1024px`), chiếc **Clean Pill Auth Card** này được đặt ở cột phải (`lg:col-span-6`), kết hợp hài hòa với cột trái nhiếp ảnh Sushi Nhật Bản (`FIG. 01` + Triện `和` + 3 đặc quyền `01–03`).

---

## 2. Danh Sách Màn Hình & Điểm Chạm Cần Thi Công

| STT | Màn hình / Component | Đường dẫn File (`apps/storefront/src/...`) | Thay đổi thiết kế UX/UI chính |
| :---: | :--- | :--- | :--- |
| 1 | **Khung Bố cục Xác thực (`AccountAuthSplitView` & `AccountView`)** | `components/account/account-view.tsx` | Hỗ trợ 3 chế độ `mode=login\|register\|forgot` và tham số `?redirect=`; trên Mobile hiển thị duy nhất **Clean Japanese Pill Auth Card** (kèm nút Back tròn `<`, triện đỏ `和`, tiêu đề căn giữa); trên Desktop kết hợp cột trái nhiếp ảnh Sushi `FIG. 01` (xóa hoàn toàn nền đen `#0b0e14`, màu vàng `#d4a853` và `blur-3xl`). |
| 2 | **Biểu mẫu Pill UI (`AuthFormPanel`)** | `components/auth/auth-form-panel.tsx` | Xóa thanh Segmented Tab ở đầu; chuyển toàn bộ ô nhập sang **Pill Input (`h-13 rounded-full bg-card shadow-xs`)** có badge icon tròn bên trái (`Mail`, `Lock`, `User`, `Phone`), bỏ `<label>` rời phía trên; thêm hàng *Ghi nhớ đăng nhập* + *Quên mật khẩu?*, thêm ô *Xác nhận mật khẩu* ở màn Tạo tài khoản, thêm màn *Khôi phục mật khẩu*; nút Pill CTA đỏ Cinnabar `h-13 rounded-full`; dòng chuyển đổi chế độ ở ngay dưới nút CTA. |
| 3 | **Ẩn Header & BottomNav trên Mobile Auth** | `components/layout/header.tsx`, `components/layout/bottom-nav.tsx` | Bổ sung điều kiện `(pathname === "/account" && !isAuthenticated)` vào `isMinimalMobile` (`header.tsx`) và `isMinimalFlow` (`bottom-nav.tsx`) để trên Mobile màn hình Đăng nhập/Đăng ký sạch sẽ 100% như ảnh mẫu. |
| 4 | **Menu Tài khoản Desktop (`AccountDropdown`)** | `components/layout/account-dropdown.tsx` | Thay nút `onClick={() => openAuthModal("login")}` bằng `<Button asChild><Link href="/account?mode=login">`. |
| 5 | **Banner Gợi ý Đăng nhập tại Checkout (`CheckoutView`)** | `components/checkout/checkout-view.tsx` | Thay nút `onClick={() => openAuthModal("login")}` ở Bước 1 bằng `<Button asChild><Link href="/account?mode=login&redirect=/checkout">`. |
| 6 | **Global Query Provider (`AuthSessionBootstrap`)** | `components/providers/query-provider.tsx` | Gỡ bỏ `<AuthModal />` khỏi cây render toàn cục. |

---

## 3. Phác Thảo Bố Cục ASCII (Wireframes)

### 3.1. Mobile (`< 1024px`) — 3 Màn Hình Clean Pill Auth Card Theo Đúng Mẫu Chủ Tịch

```
[MÀN 1: ĐĂNG NHẬP (?mode=login)]                [MÀN 2: TẠO TÀI KHOẢN (?mode=register)]
+-------------------------------------------+   +-------------------------------------------+
|  ( < )                    HANBI SUSHI • 和 |   |  ( < )                    HANBI SUSHI • 和 |
|                                           |   |                                           |
|                   [ 和 ]                  |   |                   [ 和 ]                  |
|                 Đăng nhập                 |   |               Tạo tài khoản               |
|   Nhập email và mật khẩu để truy cập sổ   |   |   Đăng ký thành viên Hanbi Sushi để lưu   |
|    địa chỉ cùng lịch sử đặt món của bạn.  |   |    địa chỉ giao nhanh và theo dõi đơn.    |
|                                           |   |                                           |
|  ,-------------------------------------.  |   |  ,-------------------------------------.  |
| (  (✉)  Địa chỉ email của bạn           ) |   | (  (👤) Họ và tên (VD: Nguyễn Văn An)   ) |
|  `-------------------------------------'  |   |  `-------------------------------------'  |
|  ,-------------------------------------.  |   |  ,-------------------------------------.  |
| (  (🔒) Mật khẩu                   [👁] ) |   | (  (📞) Số điện thoại nhận hàng (10 số) ) |
|  `-------------------------------------'  |   |  `-------------------------------------'  |
|                                           |   |  ,-------------------------------------.  |
|   [x] Ghi nhớ đăng nhập   Quên mật khẩu?  |   | (  (✉)  Địa chỉ email                   ) |
|                                           |   |  `-------------------------------------'  |
|  ,-------------------------------------.  |   |  ,-------------------------------------.  |
| (               Đăng nhập               ) |   | (  (🔒) Mật khẩu (tối thiểu 8 ký tự)[👁]) |
|  `-------------------------------------'  |   |  `-------------------------------------'  |
|  (Pill CTA: rounded-full, h-13, bg-primary)|   |  ,-------------------------------------.  |
|                                           |   | (  (🔒) Xác nhận lại mật khẩu      [👁] ) |
|       Chưa có tài khoản? Đăng ký ngay     |   |  `-------------------------------------'  |
|                                           |   |  ,-------------------------------------.  |
|  ---------------------------------------  |   | (             Tạo tài khoản             ) |
|     Hoặc tiếp tục không cần tài khoản     |   |  `-------------------------------------'  |
|                                           |   |      Đã có tài khoản? Đăng nhập tại đây   |
|    ( 🛍 Đặt món ngay )  ( 📦 Tra cứu đơn ) |   |  ---------------------------------------  |
+-------------------------------------------+   |     Hoặc tiếp tục không cần tài khoản     |
                                                |    ( 🛍 Đặt món ngay )  ( 📦 Tra cứu đơn ) |
[MÀN 3: KHÔI PHỤC MẬT KHẨU (?mode=forgot)]      +-------------------------------------------+
+-------------------------------------------+
|  ( < )  (Bấm quay lại màn Đăng nhập)      |
|                   [ 和 ]                  |
|             Khôi phục mật khẩu            |
|   Nhập địa chỉ email đã đăng ký để nhận   |
|     hướng dẫn đặt lại mật khẩu tài khoản. |
|  ,-------------------------------------.  |
| (  (✉)  Nhập địa chỉ email đã đăng ký   ) |
|  `-------------------------------------'  |
|  ,-------------------------------------.  |
| (                Tiếp tục               ) |
|  `-------------------------------------'  |
|      Đã nhớ mật khẩu? Quay lại đăng nhập  |
+-------------------------------------------+
```

### 3.2. Desktop (`>= 1024px`) — Bố Cục 2 Cột Hài Hòa (Japanese Editorial Showcase + Pill Auth Card)

```
+--------------------------------------------------------------------------------------------------+
| HEADER: [Logo Hanbi Sushi]         Trang chủ   Thực đơn   Tra cứu đơn   Liên hệ    [🔍] [☼] [🛒] [👤] |
+--------------------------------------------------------------------------------------------------+
|                                                                                                  |
|  CỘT TRÁI (Chỉ hiển thị trên Desktop lg:col-span-6)    CỘT PHẢI (Clean Japanese Pill Auth Card)  |
|  +-----------------------------------------------+    +---------------------------------------+  |
|  | FIG. 01      NGHỆ THUẬT SUSHI & SASHIMI TƯƠI  |    |  ( < )                HANBI SUSHI • 和 |  |
|  | +-------------------------------------------+ |    |                 [ 和 ]                |  |
|  | |                                           | |    |               Đăng nhập               |  |
|  | |       [ ẢNH NHIẾP ẢNH SUSHI THẬT ]        | |    |    Nhập email và mật khẩu để truy cập |  |
|  | |         (SafeImage - aspect 5/4)          | |    |     sổ địa chỉ cùng lịch sử đặt món.  |  |
|  | |                                           | |    |                                       |  |
|  | +-------------------------------------------+ |    |  ,---------------------------------.  |  |
|  |     +---------------------------------------+ |    | (  (✉)  Địa chỉ email của bạn       ) |  |
|  |     | [和]  ĐẶC QUYỀN THÀNH VIÊN • 会員     | |    |  `---------------------------------'  |  |
|  |     |       Trọn vẹn hương vị chuẩn Nhật    | |    |  ,---------------------------------.  |  |
|  |     | ------------------------------------- | |    | (  (🔒) Mật khẩu               [👁] ) |  |
|  |     | “Mỗi phần sushi trao tay là sự hòa    | |    |  `---------------------------------'  |  |
|  |     |  quyện giữa nguyên liệu tươi sống...” | |    |  [x] Ghi nhớ          Quên mật khẩu?  |  |
|  |     +---------------------------------------+ |    |                                       |  |
|  |                                               |    |  ,---------------------------------.  |  |
|  | --------------------------------------------- |    | (             Đăng nhập             ) |  |
|  | 01 | Lưu sổ địa chỉ giao nhanh 1 chạm         |    |  `---------------------------------'  |  |
|  | --------------------------------------------- |    |     Chưa có tài khoản? Đăng ký ngay   |  |
|  | 02 | Lưu trữ & theo dõi toàn bộ lịch sử đơn   |    |  -----------------------------------  |  |
|  | --------------------------------------------- |    |    Hoặc tiếp tục không cần tài khoản  |  |
|  | 03 | Chăm sóc & đặc quyền thành viên Hanbi    |    |   ( 🛍 Đặt món ngay ) ( 📦 Tra cứu )  |  |
|  +-----------------------------------------------+    +---------------------------------------+  |
+--------------------------------------------------------------------------------------------------+
```

---

## 4. Biến CSS, Bảng Màu OKLCH, Kiểu Chữ & Thông Số Component

### 4.1. Bảng Màu OKLCH Chuẩn (`globals.css`)
- **Nền Soft Card Auth (`AccountAuthCard`):** `rounded-[28px] sm:rounded-[32px] border border-border/70 bg-muted/35 dark:bg-card/90 p-6 sm:p-8 shadow-sm` (Tạo nền giấy Washi xám kem dịu nhẹ ở Light Mode để các ô Pill Input màu trắng `bg-card` nổi lên giống hệt ảnh mẫu Chủ tịch gửi).
- **Bề mặt Pill Input & Nút Back tròn:** `bg-card border border-border/70 shadow-xs`.
- **Điểm nhấn Đỏ Sơn Mài (`--primary`):** `oklch(0.55 0.22 27)` (Light) / `oklch(0.62 0.22 28)` (Dark) — áp dụng cho nút Pill CTA chính, con dấu Hanko `和`, chữ link `Đăng ký ngay` / `Đăng nhập tại đây`, và vòng focus của Pill Input.
- **Loại bỏ triệt để:** Không dùng màu vàng `#d4a853`, không dùng nền đen `#0b0e14`, không dùng `blur-3xl`.

### 4.2. Kiểu Chữ & Quy Chuẩn Class Tailwind
- **Nút Back tròn `<`:** `flex size-10 items-center justify-center rounded-full border border-border/70 bg-card text-foreground shadow-xs transition-all hover:border-primary/40 hover:text-primary active:scale-95 cursor-pointer`
- **Con dấu Triện đỏ Hanko `和`:** `mx-auto mb-3 flex size-10 items-center justify-center rounded-xl border border-primary/30 bg-primary/8 font-serif text-lg font-bold text-primary shadow-2xs select-none`
- **Tiêu đề màn hình (`H1`):** `font-serif text-2xl sm:text-[28px] font-bold tracking-tight text-foreground text-center leading-tight`
- **Mô tả phụ 2 dòng:** `mt-2 mx-auto max-w-[300px] text-center text-xs sm:text-[13px] leading-relaxed text-muted-foreground`
- **Pill Input (`h-13 rounded-full`):**
  - Badge Icon bên trái: `pointer-events-none absolute left-4 flex size-7 items-center justify-center rounded-full bg-muted/70 text-muted-foreground transition-colors group-focus-within:bg-primary/10 group-focus-within:text-primary`
  - Input: `h-13 w-full rounded-full border border-border/70 bg-card pl-13 pr-5 text-sm text-foreground placeholder:text-muted-foreground/75 shadow-xs transition-all hover:border-border focus-visible:border-primary/70 focus-visible:ring-3 focus-visible:ring-primary/12 focus-visible:outline-none` (thêm `pr-12` cho ô mật khẩu).
- **Pill CTA Button:** `mt-2 h-13 w-full rounded-full bg-primary px-6 text-sm sm:text-[15px] font-semibold text-primary-foreground shadow-md shadow-primary/20 transition-all hover:bg-primary/90 hover:shadow-lg hover:shadow-primary/25 active:scale-[0.99] cursor-pointer`

---

## 5. Trạng Thái Component, Tương Tác & Lưu Ý Mobile

1. **Trạng thái Đang Tải Phiên (Initial Session Skeleton):** Hiển thị khung Skeleton bo góc `rounded-[28px]` khớp kích thước với Pill Auth Card để không giật trang (Zero CLS).
2. **Trạng thái Trống / Mặc định (`login` | `register` | `forgot`):** Đồng bộ với query `?mode=` trên URL; khi chuyển đổi giữa `login`, `register` và `forgot`, luôn bảo toàn tham số `?redirect=` nếu có.
3. **Trạng thái Đang Gửi (Submitting):** Khóa các ô Pill Input và nút bấm (`disabled={isSubmitting}`), hiển thị `Loader2` xoay mượt trên nút Pill CTA.
4. **Trạng thái Lỗi (Validation / API Error):**
   - Hiển thị hộp báo lỗi bo tròn mềm mại `rounded-2xl border border-destructive/30 bg-destructive/10 px-4 py-3 text-xs sm:text-sm text-destructive` (`role="alert"`).
   - Kiểm tra chặt chẽ ở màn `register`: Họ tên >= 2 ký tự, SĐT chuẩn 10 số VN (`VIETNAM_PHONE_REGEX`), Email hợp lệ, Mật khẩu >= 8 ký tự, và **Xác nhận mật khẩu trùng khớp 100%**.
5. **Trạng thái Thành Công & Điều Hướng Tự Động:**
   - Sau khi đăng nhập hoặc tạo tài khoản thành công: làm mới cache `customerAddresses` & `myOrders`, bắn toast chào mừng.
   - Nếu có `?redirect=/checkout` (hoặc đường dẫn nội bộ hợp lệ bắt đầu bằng `/`), gọi `router.push(redirect)` để đưa khách quay lại ngay trang Thanh toán. Nếu không có, hiển thị `AccountDashboard` ngay tại `/account`.
6. **Lưu ý Mobile & Khả năng tiếp cận (WCAG 2.1 AA):**
   - Mỗi ô Pill Input tuy không hiển thị `<label>` rời phía trên nhưng **bắt buộc có `aria-label` đầy đủ** (`aria-label="Địa chỉ email"`, `aria-label="Mật khẩu"`, `aria-label="Họ và tên"`, `aria-label="Số điện thoại"`, `aria-label="Xác nhận lại mật khẩu"`).
   - Trên Mobile, khi chưa đăng nhập tại `/account`, ẩn `Header` và `BottomNav` để giao diện sạch và thoáng 100% như ảnh mẫu của Chủ tịch; ngay khi đăng nhập xong (`isAuthenticated = true`), `Header` và `BottomNav` tự động hiện lại bình thường.
