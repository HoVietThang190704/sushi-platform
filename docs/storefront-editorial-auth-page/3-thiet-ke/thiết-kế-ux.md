# Đặc Tả Thiết Kế Trải Nghiệm Người Dùng (UX Design Specification)
**Mã yêu cầu:** `storefront-editorial-auth-page`  
**Hạng mục:** Trang Đăng Nhập / Đăng Ký / Khôi Phục Mật Khẩu Riêng Biệt (`/account`) — Giao diện Mobile Native-like Pill Card theo mẫu của Chủ tịch kết hợp phong cách Sushi Nhật Bản (Hanbi Sushi)  
**Người lập:** Trưởng nhóm Thiết kế UX  
**Tài liệu tham chiếu:** Hình mẫu Chủ tịch gửi (`E:\Workspace\DuAnCaNhan\sushi-platform\.agent-media\1795922989749-yad1e-image.png`), `brand-story-section.tsx`, `header.tsx`, `bottom-nav.tsx`, `account-view.tsx`, `auth-form-panel.tsx`  
**Ngày cập nhật:** 29/11/2026

---

## 1. Bối Cảnh, Phân Tích Mẫu Của Chủ Tịch & Định Hướng UX

### 1.1. Hai chỉ đạo cốt lõi từ Chủ tịch (Founder)
1. **Loại bỏ hoàn toàn Popup (`AuthModal`), chuyển 100% sang Trang riêng biệt (`/account`):**
   - Mọi điểm bấm "Đăng nhập" hoặc "Tạo tài khoản" tại `AccountDropdown` (Desktop), `Header` Drawer / `BottomNav` (Mobile) và trang `/checkout` đều điều hướng trực tiếp sang trang riêng `/account?mode=login` hoặc `/account?mode=register` (kèm `?redirect=/checkout` khi đi từ trang thanh toán).
2. **Thiết kế giao diện Mobile theo mẫu Chủ tịch gửi (`1795922989749-yad1e-image.png`), tùy biến theo bản sắc Sushi Nhật Bản:**
   - Hình ảnh mẫu của Chủ tịch gồm 3 màn hình di động (`Log in`, `Create Account`, `Forgot Password`) theo ngôn ngữ **Clean Mobile App Card**:
     - **Tập trung 100% vào một tác vụ duy nhất trên Mobile:** Không nhồi nhét cột ảnh dài dòng trên mobile, không dùng thanh Tab chuyển đổi ở phía trên đầu biểu mẫu, ẩn Header & BottomNav rườm rà khi khách đang ở màn hình xác thực trên di động để tạo không gian toàn màn hình sạch sẽ như ứng dụng native.
     - **Nút Back tròn (`<`) ở góc trên bên trái:** Giúp khách quay lại trang trước đó (`/checkout`, `/menu`, hoặc `/`) chỉ bằng một chạm nhẹ nhàng.
     - **Tiêu đề & Mô tả căn giữa (Centered Hero Header) + Triện đỏ Hanko `和`:** Đặt con dấu triện đỏ Nhật Bản `和` (Wa - Hòa) nhỏ gọn tinh tế ngay phía trên tiêu đề căn giữa (**"Đăng nhập"**, **"Tạo tài khoản"**, **"Quên mật khẩu"**) kèm 2 dòng mô tả ngắn gọn, ấm áp.
     - **Các ô nhập liệu (Input Fields) dạng Pill (`rounded-full h-13`) có Icon bên trái:** Ô nhập liệu cao thoáng (`52px`), bo tròn mềm mại như viên đá cuội Nhật Bản, nền nổi nhẹ (`bg-card` + `shadow-xs`), có icon nhỏ gọn bên trái (`Mail`, `Lock`, `User`, `Phone`), placeholder trực quan (không đặt label chữ in hoa phía trên gây rối mắt) và nút mắt (`Eye`/`EyeOff`) bên phải ô mật khẩu.
     - **Đầy đủ trường theo từng màn hình của mẫu:**
       - Màn **Đăng nhập (`mode=login`)**: Email, Mật khẩu, hàng phụ gồm checkbox **"Ghi nhớ đăng nhập"** bên trái và nút **"Quên mật khẩu?"** bên phải.
       - Màn **Tạo tài khoản (`mode=register`)**: Họ và tên, Số điện thoại (bắt buộc cho giao hàng Sushi TP.HCM), Địa chỉ Email, Mật khẩu, và **Xác nhận mật khẩu** (đúng như ô `Confirm Password` trong ảnh mẫu).
       - Màn **Quên mật khẩu (`mode=forgot`)**: Ô nhập Địa chỉ Email + nút **"Tiếp tục"** để nhận hướng dẫn hỗ trợ khôi phục mật khẩu.
     - **Nút Hành động chính (Primary CTA) dạng Pill màu Đỏ Sơn Mài (`bg-primary rounded-full h-13`):** Thay màu xanh lá trong ảnh mẫu bằng màu **Đỏ Cinnabar / Sơn Mài Nhật Bản (`--primary`)** đặc trưng của cổng Torii Hanbi Sushi.
     - **Chuyển đổi chế độ bằng dòng link căn giữa ngay dưới nút CTA (Inline Switch Link):**
       - Dưới nút Đăng nhập: `Chưa có tài khoản? ` + **`Đăng ký ngay`**
       - Dưới nút Tạo tài khoản: `Đã có tài khoản? ` + **`Đăng nhập tại đây`**
     - **Khối phân cách ở phần chân (`Hoặc tiếp tục đặt món nhanh`):** Đường kẻ mảnh ngang `border-t` kèm các nút tròn/pill tiện ích cho phép khách **Đặt món vãng lai** (`/menu` hoặc quay lại `/checkout`) và **Tra cứu đơn mua** (`/track-order`).

### 1.2. Sự kết hợp hài hòa giữa Mobile và Desktop
- **Trên Mobile (`< 1024px`):** Hiển thị duy nhất **Clean Mobile Native-like Auth Card** toàn màn hình (ẩn thanh `Header` và `BottomNav` khi chưa đăng nhập trên `/account`, giống hệt cơ chế `isMinimalMobile` đang áp dụng cho `/checkout` và `/cart`).
- **Trên Desktop (`>= 1024px`):** Giữ vững thanh Header trên cùng; bên dưới là bố cục 2 cột sang trọng (`max-w-5xl` hoặc `max-w-6xl`):
  - **Cột Trái (`hidden lg:flex lg:col-span-6`):** Không gian nghệ thuật **Japanese Editorial / Magazine Craft** đồng bộ với `BrandStorySection` (Khung ảnh nhiếp ảnh Sushi thật `SafeImage` kèm chú thích `FIG. 01`, thẻ triện Kanji `和` đặt lệch tinh tế, và danh mục 3 đặc quyền thành viên đánh số `01`, `02`, `03` serif nghiêng).
  - **Cột Phải (`lg:col-span-6`):** Chiếc **Clean Japanese Pill Auth Card** theo đúng mẫu Chủ tịch gửi, đặt cân đối, thoáng đãng.

---

## 2. Luồng Thao Tác Người Dùng (UX User Flows)

### 2.1. Sơ đồ luồng tổng thể (End-to-End Navigation & Mode Switching Flow)

```
[Điểm chạm trên Storefront]
  ├── 1. Desktop AccountDropdown -> Bấm "Đăng nhập / Tạo tài khoản" ──► /account?mode=login
  ├── 2. Mobile Header Drawer / BottomNav -> Bấm "Tài khoản"        ──► /account (mode=login)
  └── 3. Trang Thanh Toán (/checkout) -> Bấm nút "Đăng nhập"        ──► /account?mode=login&redirect=/checkout
                                                                               │
                                                                               ▼
                                                     [Trang Riêng Biệt: /account (Chưa đăng nhập)]
                                                                               │
       ┌───────────────────────────────────────────────────────────────────────┼───────────────────────────────────────────────────┐
       ▼                                                                       ▼                                                   ▼
[Màn 1: Đăng nhập (?mode=login)]                                [Màn 2: Tạo tài khoản (?mode=register)]             [Màn 3: Quên mật khẩu (?mode=forgot)]
- Nút Back (<): Về `redirect` hoặc `/`                          - Nút Back (<): Về `mode=login` (hoặc trang trước)  - Nút Back (<): Quay lại `mode=login`
- Nhập Email & Mật khẩu                                         - Nhập Họ tên, SĐT, Email, Mật khẩu,                - Nhập Email đã đăng ký
- Tích "Ghi nhớ đăng nhập"                                        Xác nhận mật khẩu                                 - Bấm "Tiếp tục": Hiển thị thông báo
- Bấm "Quên mật khẩu?" ──► Chuyển sang `?mode=forgot`           - Bấm "Đăng nhập tại đây" ở dưới CTA                  xác nhận & hotline hỗ trợ nhanh
- Bấm "Đăng ký ngay" ở dưới CTA ──► `?mode=register`              ──► Chuyển sang `?mode=login`
       │                                                                       │
       └───────────────────────────────────┬───────────────────────────────────┘
                                           ▼
                        [Submit Thành Công -> Đồng bộ Session]
                                           │
                     ┌─────────────────────┴─────────────────────┐
                     ▼                                           ▼
        Có `?redirect=/checkout` (hợp lệ)               Không có tham số `redirect`
                     │                                           │
                     ▼                                           ▼
          router.push("/checkout")                    Hiển thị ngay `AccountDashboard`
     (Giỏ hàng giữ nguyên 100%, tự điền               tại `/account` (Hồ sơ, Sổ địa chỉ,
      Họ tên, SĐT, Email & Sổ địa chỉ)                Lịch sử đơn hàng; hiện lại Header/BottomNav)
```

### 2.2. Quy tắc hoạt động của Nút Back tròn (`<`) ở góc trên bên trái
1. Nếu người dùng đang ở chế độ **`mode=forgot` (Quên mật khẩu)**: Bấm nút `<` sẽ chuyển ngay về màn hình **`mode=login` (Đăng nhập)** (giữ nguyên tham số `redirect` nếu có).
2. Nếu người dùng đang ở **`mode=login`** hoặc **`mode=register`**:
   - Nếu URL có tham số `?redirect=<path>` hợp lệ (ví dụ `/checkout`): Bấm nút `<` sẽ điều hướng thẳng về `redirect` (`/checkout`).
   - Nếu không có `redirect`: Bấm nút `<` sẽ điều hướng về trang chủ `/` (hoặc `router.back()` nếu có lịch sử nội bộ).

---

## 3. Khung Sườn Wireframe ASCII Chi Tiết (Theo Đúng Mẫu Chủ Tịch Gửi)

### 3.1. Mobile — Màn hình 1: Đăng nhập (`?mode=login`)

```
+---------------------------------------------------+
|                                                   |
|   ( < )                                           |
|   (Nút tròn size-10, bg-card, shadow-xs)          |
|                                                   |
|                       [ 和 ]                      |
|            (Triện đỏ Hanko Nhật Bản nhỏ)          |
|                                                   |
|                     Đăng nhập                     |
|     Nhập email và mật khẩu để truy cập tài khoản  |
|        và quản lý đơn hàng Hanbi Sushi của bạn.   |
|                                                   |
|   ,-------------------------------------------.   |
|  (   [✉]   Địa chỉ Email                       )  |
|   `-------------------------------------------'   |
|   (Pill Input: rounded-full, h-13, bg-card)       |
|                                                   |
|   ,-------------------------------------------.   |
|  (   [🔒]  Mật khẩu                       [👁] )  |
|   `-------------------------------------------'   |
|                                                   |
|   [x] Ghi nhớ đăng nhập          Quên mật khẩu?   |
|                                                   |
|   ,-------------------------------------------.   |
|  (                  Đăng nhập                  )  |
|   `-------------------------------------------'   |
|   (Pill CTA: rounded-full, h-13, Đỏ Cinnabar)     |
|                                                   |
|          Chưa có tài khoản? Đăng ký ngay          |
|                             (Chữ đỏ nổi bật)      |
|                                                   |
|   ---------------------------------------------   |
|                                                   |
|            Hoặc tiếp tục đặt món nhanh            |
|                                                   |
|        ( 🍱 Đặt món )       ( 📦 Tra đơn )        |
|        (Nút pill/tròn nổi nhẹ, shadow-xs)         |
|                                                   |
+---------------------------------------------------+
```

### 3.2. Mobile — Màn hình 2: Tạo tài khoản (`?mode=register`)

```
+---------------------------------------------------+
|                                                   |
|   ( < )                                           |
|                                                   |
|                       [ 和 ]                      |
|                                                   |
|                   Tạo tài khoản                   |
|     Tạo tài khoản thành viên mới để lưu địa chỉ   |
|       giao nhanh và tận hưởng trọn vẹn tiện ích.  |
|                                                   |
|   ,-------------------------------------------.   |
|  (   [👤]  Họ và tên người nhận                )  |
|   `-------------------------------------------'   |
|                                                   |
|   ,-------------------------------------------.   |
|  (   [📞]  Số điện thoại (10 số chuẩn VN)      )  |
|   `-------------------------------------------'   |
|                                                   |
|   ,-------------------------------------------.   |
|  (   [✉]   Địa chỉ Email                       )  |
|   `-------------------------------------------'   |
|                                                   |
|   ,-------------------------------------------.   |
|  (   [🔒]  Mật khẩu (tối thiểu 8 ký tự)   [👁] )  |
|   `-------------------------------------------'   |
|                                                   |
|   ,-------------------------------------------.   |
|  (   [🔒]  Xác nhận mật khẩu              [👁] )  |
|   `-------------------------------------------'   |
|                                                   |
|   ,-------------------------------------------.   |
|  (                Tạo tài khoản                )  |
|   `-------------------------------------------'   |
|                                                   |
|         Đã có tài khoản? Đăng nhập tại đây        |
|                                                   |
|   ---------------------------------------------   |
|                                                   |
|            Hoặc tiếp tục đặt món nhanh            |
|                                                   |
|        ( 🍱 Đặt món )       ( 📦 Tra đơn )        |
|                                                   |
+---------------------------------------------------+
```

### 3.3. Mobile — Màn hình 3: Quên mật khẩu (`?mode=forgot`)

```
+---------------------------------------------------+
|                                                   |
|   ( < )  (Bấm quay lại màn Đăng nhập)             |
|                                                   |
|                       [ 和 ]                      |
|                                                   |
|                   Quên mật khẩu                   |
|     Nhập địa chỉ email đã đăng ký để nhận hướng   |
|        dẫn khôi phục quyền truy cập tài khoản.    |
|                                                   |
|   ,-------------------------------------------.   |
|  (   [✉]   Địa chỉ Email                       )  |
|   `-------------------------------------------'   |
|                                                   |
|   ,-------------------------------------------.   |
|  (                  Tiếp tục                   )  |
|   `-------------------------------------------'   |
|                                                   |
|          Nhớ mật khẩu rồi? Quay lại Đăng nhập     |
|                                                   |
+---------------------------------------------------+
```

### 3.4. Desktop (`>= 1024px`) — Sự kết hợp hài hòa giữa Japanese Editorial (Trái) & Clean Pill Auth Card (Phải)

Trên màn hình lớn Desktop, chiếc Card Mobile-style tuyệt đẹp ở trên được đặt ở **Cột Phải (`lg:col-span-6`)**, sóng đôi cùng **Cột Trái (`lg:col-span-6`, `hidden lg:block`)** mang phong cách tạp chí ẩm thực Nhật Bản (`BrandStorySection`):

```
+--------------------------------------------------------------------------------------------------+
| HEADER: [Logo Hanbi Sushi]         Trang chủ   Thực đơn   Tra cứu đơn   Liên hệ    [🔍] [☼] [🛒] [👤] |
+--------------------------------------------------------------------------------------------------+
|                                                                                                  |
|  CỘT TRÁI (Chỉ hiển thị trên Desktop lg:col-span-6)    CỘT PHẢI (Clean Japanese Pill Auth Card)  |
|  +-----------------------------------------------+    +---------------------------------------+  |
|  | FIG. 01      NGHỆ THUẬT SUSHI & SASHIMI TƯƠI  |    |  ( < )                                |  |
|  | +-------------------------------------------+ |    |                 [ 和 ]                |  |
|  | |                                           | |    |               Đăng nhập               |  |
|  | |       [ ẢNH NHIẾP ẢNH SUSHI THẬT ]        | |    |    Nhập email và mật khẩu để truy cập |  |
|  | |         (SafeImage - aspect 5/4)          | |    |     tài khoản và quản lý đơn hàng.    |  |
|  | |                                           | |    |                                       |  |
|  | +-------------------------------------------+ |    |  ,---------------------------------.  |  |
|  |     +---------------------------------------+ |    | (  [✉]  Địa chỉ Email               ) |  |
|  |     | [和]  ĐẶC QUYỀN THÀNH VIÊN • 会員     | |    |  `---------------------------------'  |  |
|  |     |       Trọn vẹn hương vị chuẩn Nhật    | |    |  ,---------------------------------.  |  |
|  |     | ------------------------------------- | |    | (  [🔒] Mật khẩu               [👁] ) |  |
|  |     | “Chăm chút từ hạt cơm giấm truyền     | |    |  `---------------------------------'  |  |
|  |     |  thống đến dịch vụ giao nhận tận nơi.”| |    |  [x] Ghi nhớ          Quên mật khẩu?  |  |
|  |     +---------------------------------------+ |    |                                       |  |
|  |                                               |    |  ,---------------------------------.  |  |
|  | --------------------------------------------- |    | (             Đăng nhập             ) |  |
|  | 01 | Lưu sổ địa chỉ giao nhanh 1 chạm         |    |  `---------------------------------'  |  |
|  | --------------------------------------------- |    |     Chưa có tài khoản? Đăng ký ngay   |  |
|  | 02 | Lưu trữ & theo dõi toàn bộ lịch sử đơn   |    |  -----------------------------------  |  |
|  | --------------------------------------------- |    |       Hoặc tiếp tục đặt món nhanh     |  |
|  | 03 | Chăm sóc & ưu đãi thành viên Hanbi       |    |     ( 🍱 Đặt món )   ( 📦 Tra đơn )   |  |
|  +-----------------------------------------------+    +---------------------------------------+  |
|                                                                                                  |
+--------------------------------------------------------------------------------------------------+
```

---

## 4. Văn Bản Giao Diện (UI Copywriting — Chuẩn Hóa Theo Mẫu Mới)

### 4.1. Màn hình Đăng nhập (`mode=login`)
- **Tiêu đề chính (`H1`):** `Đăng nhập`
- **Mô tả phụ (2 dòng căn giữa):** `Nhập email và mật khẩu để truy cập sổ địa chỉ và quản lý đơn hàng Hanbi Sushi của bạn.`
- **Placeholder các ô Pill Input:**
  - Ô 1: `Địa chỉ Email`
  - Ô 2: `Mật khẩu`
- **Hàng tùy chọn phụ:**
  - Checkbox trái: `Ghi nhớ đăng nhập`
  - Link phải: `Quên mật khẩu?`
- **Nút Pill CTA:** `Đăng nhập` (Khi đang xử lý: `Đang đăng nhập...`)
- **Dòng chuyển chế độ dưới nút CTA:** `Chưa có tài khoản?` + **`Đăng ký ngay`**

### 4.2. Màn hình Tạo tài khoản (`mode=register`)
- **Tiêu đề chính (`H1`):** `Tạo tài khoản`
- **Mô tả phụ (2 dòng căn giữa):** `Tạo tài khoản mới để bắt đầu đặt món nhanh và tận hưởng trọn vẹn tiện ích thành viên.`
- **Placeholder các ô Pill Input:**
  - Ô 1: `Họ và tên người nhận`
  - Ô 2: `Số điện thoại (ví dụ: 0901234567)`
  - Ô 3: `Địa chỉ Email`
  - Ô 4: `Mật khẩu (tối thiểu 8 ký tự)`
  - Ô 5: `Xác nhận mật khẩu`
- **Nút Pill CTA:** `Tạo tài khoản` (Khi đang xử lý: `Đang tạo tài khoản...`)
- **Dòng chuyển chế độ dưới nút CTA:** `Đã có tài khoản?` + **`Đăng nhập tại đây`**

### 4.3. Màn hình Quên mật khẩu (`mode=forgot`)
- **Tiêu đề chính (`H1`):** `Quên mật khẩu`
- **Mô tả phụ (2 dòng căn giữa):** `Nhập địa chỉ email của bạn để nhận hướng dẫn hỗ trợ khôi phục quyền truy cập tài khoản.`
- **Placeholder ô Pill Input:** `Địa chỉ Email`
- **Nút Pill CTA:** `Tiếp tục`
- **Thông báo sau khi bấm Tiếp tục:** `Yêu cầu hỗ trợ khôi phục mật khẩu cho email <email> đã được ghi nhận. Vui lòng kiểm tra hộp thư hoặc liên hệ Hotline Hanbi Sushi để được cấp lại mật khẩu nhanh nhất.`
- **Dòng chuyển chế độ dưới nút CTA:** `Đã nhớ mật khẩu?` + **`Quay lại Đăng nhập`**

### 4.4. Phần chân thẻ (Bottom Quick Actions — Thay cho cụm Social Icons trong ảnh mẫu)
- **Tiêu đề phân cách nhỏ căn giữa:** `Hoặc tiếp tục đặt món nhanh`
- **Các nút tiện ích tròn/pill căn giữa:**
  - Nếu có `?redirect=/checkout`: Nút 1 là **`Quay lại Thanh toán`** (`/checkout`), Nút 2 là **`Thực đơn`** (`/menu`).
  - Nếu không có `redirect`: Nút 1 là **`Thực đơn`** (`/menu`), Nút 2 là **`Tra cứu đơn`** (`/track-order`), Nút 3 là **`Trang chủ`** (`/`).

---

## 5. Trạng Thái Tương Tác, Ẩn Header/BottomNav Trên Mobile & Khả Năng Tiếp Cận (A11y)

### 5.1. Cơ chế Full-screen Clean Mobile Experience (Ẩn Header & BottomNav khi chưa đăng nhập)
- Để giao diện trên điện thoại giống hệt một màn hình ứng dụng độc lập, sạch sẽ như ảnh mẫu Chủ tịch gửi:
  - Khi người dùng đang ở route `/account` và **chưa đăng nhập (`!isAuthenticated`)**, trên màn hình Mobile (`< 768px` / `sm:hidden` hoặc `md:hidden`), ẩn thanh `Header` và thanh `BottomNav` (hoặc thêm điều kiện `pathname === "/account" && !isAuthenticated` vào `isMinimalMobile` trong `header.tsx` và `isMinimalFlow` trong `bottom-nav.tsx`).
  - Nhờ đó, nút Back tròn `(<)` ở góc trên bên trái của Card Đăng nhập/Đăng ký trở thành điểm điều hướng duy nhất, cực kỳ thoáng đãng và sang trọng.
  - Ngay khi người dùng đăng nhập thành công (chuyển sang `AccountDashboard`), `Header` và `BottomNav` tự động hiển thị trở lại bình thường để khách duyệt web.

### 5.2. Kiểm tra hợp lệ (Validation Rules)
1. **Đăng nhập (`mode=login`):**
   - Kiểm tra định dạng Email hợp lệ.
   - Kiểm tra Mật khẩu không được để trống.
2. **Tạo tài khoản (`mode=register`):**
   - Họ và tên: Tối thiểu 2 ký tự.
   - Số điện thoại: Khớp `VIETNAM_PHONE_REGEX` (10 số chuẩn Việt Nam).
   - Email: Khớp định dạng email chuẩn.
   - Mật khẩu: Tối thiểu 8 ký tự.
   - **Xác nhận mật khẩu:** Phải trùng khớp 100% với ô Mật khẩu (`confirmPassword === regPassword`). Nếu không khớp, báo lỗi rõ ràng: `"Xác nhận mật khẩu chưa trùng khớp. Vui lòng kiểm tra lại."`
3. **Quên mật khẩu (`mode=forgot`):**
   - Kiểm tra định dạng Email hợp lệ trước khi hiển thị hộp xác nhận hỗ trợ khôi phục.

### 5.3. Tiêu chuẩn Khả năng tiếp cận (WCAG 2.1 AA cho Pill Inputs không hiển thị Label rời)
- Vì thiết kế theo mẫu của Chủ tịch sử dụng các ô Pill Input sạch sẽ không có dòng label chữ in hoa nằm rời bên ngoài, **mọi ô `<Input>` bắt buộc phải có thuộc tính `aria-label` tương ứng** (`aria-label="Địa chỉ Email"`, `aria-label="Mật khẩu"`, `aria-label="Họ và tên"`, `aria-label="Số điện thoại"`, `aria-label="Xác nhận mật khẩu"`).
- Nút Back tròn `<` ở góc trên trái có `aria-label="Quay lại"`.
- Nút con mắt `Eye` / `EyeOff` có `aria-label="Hiện mật khẩu"` / `"Ẩn mật khẩu"`.
- Hộp báo lỗi có `role="alert"` và `aria-live="assertive"`.
