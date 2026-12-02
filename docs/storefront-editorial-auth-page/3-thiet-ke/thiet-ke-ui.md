# Đặc Tả Thiết Kế Trực Quan (UI Design Specification)
**Mã yêu cầu:** `storefront-editorial-auth-page`  
**Hạng mục:** Thiết kế lại Trang Đăng Nhập, Tạo Tài Khoản & Khôi Phục Mật Khẩu Riêng Biệt `/account` theo Mẫu Mobile Native Pill UI của Chủ tịch — Custom theo bản sắc **Japanese Sushi Craft (Hanbi Sushi)** & Loại bỏ hoàn toàn `AuthModal`  
**Vai trò thực hiện:** Chuyên viên Thiết kế UI (Nhóm Thiết kế)  
**Tài liệu & Hình ảnh tham chiếu chuẩn:**
- Mẫu Visual Mobile 3 màn hình (`Log in`, `Create Account`, `Forgot Password`) từ Chủ tịch: `.agent-media/1795922989749-yad1e-image.png`
- Hệ thống biến màu & font chữ Storefront: `apps/storefront/src/app/globals.css`, `apps/storefront/src/app/layout.tsx`
- Ngôn ngữ nghệ thuật Nhật Bản của Storefront: `apps/storefront/src/components/home/brand-story-section.tsx`

---

## 1. Triết Lý Thiết Kế: "Japanese Washi & Cinnabar Pill Craft"

Từ hình ảnh mẫu 3 màn hình Mobile (`Log in`, `Create Account`, `Forgot Password`) mà Chủ tịch trực tiếp chỉ đạo (*"Phía mobile nên thiết kế kiểu này chẳng hạn nhưng custom lại theo phong cách sushi Nhật Bản"*), ngôn ngữ trực quan của trang `/account` được định hình như sau:

1. **Bề mặt Giấy Washi Ấm & Thẻ Trắng Nổi Tinh Tế (Soft Washi Surface & Floating Pill Inputs):**
   - Trong ảnh mẫu, nền màn hình là một lớp xám kem cực nhẹ (`bg-muted/35` ở Light Mode, `bg-background` ở Dark Mode) làm nổi bật các ô nhập liệu hình viên thuốc (`rounded-full h-13`) màu trắng tinh khiết (`bg-card`) có bóng đổ mềm (`shadow-xs`) và nút Back tròn (`size-10 rounded-full`) ở góc trên bên trái.
2. **Sắc Đỏ Sơn Mài / Đỏ Cinnabar (Sushi Vermilion `--primary`) Thay Thế Màu Xanh Lá Mẫu:**
   - Toàn bộ điểm nhấn màu xanh lá trong ảnh mẫu (Nút CTA chính `Login` / `Create Account` / `Continue`, link chuyển đổi `Sign Up here` / `Sign In here`, trạng thái focus của ô input) được chuyển sang **Đỏ Son Cinnabar (`--primary`: `oklch(0.55 0.22 27)`)** đặc trưng của cổng Torii và nghệ thuật sơn mài Nhật Bản (Urushi).
3. **Bản Sắc Hanbi Sushi Tinh Tế (Không Lòe Loẹt, Không AI Slop):**
   - Loại bỏ hoàn toàn mảng màu đen `#0b0e14`, màu vàng kim giả tạo `#d4a853`, các đốm sáng `blur-3xl` và thanh Segmented Tab cục mịch ở đầu form.
   - Điểm xuyết bản sắc Nhật Bản bằng **Con dấu Triện đỏ Hanko `和` (Wa - Hòa)** nhỏ gọn đặt trang trọng ngay phía trên tiêu đề căn giữa, kết hợp phông chữ **Playfair Display (`font-serif`)** cho tiêu đề lớn (`Đăng nhập`, `Tạo tài khoản`, `Khôi phục mật khẩu`).
4. **Trải Nghiệm 3 Chế Độ Xuyên Suốt (`login` | `register` | `forgot`):**
   - Hỗ trợ đầy đủ cả 3 màn hình đúng như bức ảnh mẫu của Chủ tịch:
     - **Màn hình 1 — Đăng nhập (`?mode=login`)**
     - **Màn hình 2 — Tạo tài khoản (`?mode=register`)** (Bao gồm cả ô *Xác nhận mật khẩu* đồng bộ với ảnh mẫu)
     - **Màn hình 3 — Khôi phục mật khẩu (`?mode=forgot`)**

---

## 2. Bảng màu & Biến CSS (Color Palette & Tokens — OKLCH)

Toàn bộ giao diện sử dụng hệ biến màu **OKLCH** trong `apps/storefront/src/app/globals.css`, đảm bảo tương phản chuẩn WCAG AA trên cả Light Mode và Dark Mode.

### 2.1. Bảng Token Màu Áp Dụng

| Thành phần UI | Token / Class Tailwind (Light Mode) | Token / Class Tailwind (Dark Mode) | Giá trị OKLCH & Mô tả thẩm mỹ |
| :--- | :--- | :--- | :--- |
| **Nền màn hình / Nền Card Auth** | `bg-muted/35` (Nền giấy Washi xám kem dịu nhẹ như ảnh mẫu) | `dark:bg-background` (`oklch(0.14 0.01 260)` — Than chì ấm) | Tạo độ tương phản êm mắt để các ô Pill Input màu trắng nổi lên tự nhiên mà không cần viền đậm. |
| **Bề mặt Ô Input Pill & Nút Back Tròn** | `bg-card` (`oklch(1 0 0)` — Trắng tinh khiết) | `dark:bg-card` (`oklch(0.19 0.015 260)`) | Bề mặt nổi nhẹ với `border border-border/70 shadow-xs`. |
| **Màu Nhấn Chủ Đạo (Cinnabar Red)** | `bg-primary`, `text-primary` (`oklch(0.55 0.22 27)`) | `dark:bg-primary`, `dark:text-primary` (`oklch(0.62 0.22 28)`) | Thay thế màu xanh lá của ảnh mẫu: dùng cho Nút Pill CTA chính, Con dấu Hanko `和`, link `Đăng ký ngay` / `Đăng nhập tại đây`, và viền focus. |
| **Chữ trên Nút CTA Chính** | `text-primary-foreground` (`oklch(0.99 0 0)`) | `text-primary-foreground` (`oklch(0.99 0 0)`) | Chữ trắng sắc nét trên nền đỏ son Cinnabar. |
| **Chữ Tiêu đề & Nội dung Input** | `text-foreground` (`oklch(0.18 0.015 50)`) | `dark:text-foreground` (`oklch(0.96 0.005 80)`) | Đen mực Sumi (Light) / Trắng ngà (Dark). |
| **Mô tả phụ, Icon trái & Placeholder** | `text-muted-foreground` (`oklch(0.50 0.015 50)`) | `dark:text-muted-foreground` (`oklch(0.68 0.01 80)`) | Dùng cho subtitle 2 dòng dưới tiêu đề, icon `Mail`/`Lock`/`User`/`Phone` bên trái input, và chữ `Hoặc tiếp tục với`. |
| **Đường kẻ phân cách & Viền nhẹ** | `border-border/70` (`oklch(0.92 0.004 75)`) | `dark:border-border/80` (`oklch(0.26 0.015 260)`) | Viền mảnh cho các ô Pill Input, nút Back tròn và đường kẻ ngang dưới form. |
| **Trạng thái Lỗi (Validation Error)** | `text-destructive`, `border-destructive/40`, `bg-destructive/8` | `dark:text-destructive`, `dark:border-destructive/50` | Thông báo lỗi inline nhẹ nhàng, không phá vỡ bố cục Pill. |

### 2.2. Quy Tắc Loại Bỏ Chi Tiết Cũ (Anti-Clutter & Anti-AI-Slop)
1. **Xóa hoàn toàn mã màu vàng `#d4a853` và nền đen `#0b0e14`** trong `AccountAuthSplitView`.
2. **Xóa hoàn toàn các đốm sáng `blur-3xl`** và `getJapanesePatternDataUri("seigaiha", 0.18, "#d4a853")`.
3. **Xóa hoàn toàn thanh Segmented Tab (`bg-muted/50 p-1 rounded-xl`)** ở đầu `AuthFormPanel`. Việc chuyển đổi giữa Đăng nhập / Tạo tài khoản / Quên mật khẩu được thực hiện bằng **dòng link inline ngay dưới nút CTA chính** và **nút Back tròn `<` ở góc trên bên trái** (giống hệt ảnh mẫu của Chủ tịch).
4. **Không đặt các dòng `<label>` rời rạc phía trên từng ô input**: Trong thiết kế Pill Input của Chủ tịch, không gian giữa các ô input hoàn toàn sạch sẽ (`space-y-3.5`); mỗi ô dùng icon trực quan bên trái + `placeholder` rõ nghĩa + thuộc tính `aria-label` đầy đủ cho trình đọc màn hình.

---

## 3. Hệ thống Kiểu chữ (Typography Scale)

Kết hợp sự sang trọng của **Playfair Display (`--font-serif`)** ở tiêu đề/con dấu Nhật Bản với sự hiện đại, gọn gàng của **Be Vietnam Pro (`--font-sans`)** trong các ô Pill Input và nút bấm:

| Thành phần | Họ Font | Class Tailwind Quy Chuẩn | Nội dung hiển thị theo từng chế độ |
| :--- | :--- | :--- | :--- |
| **Con dấu Triện Đỏ (Hanko Stamp)** | Serif (`--font-serif`) | `font-serif text-lg font-bold text-primary select-none` | `和` (Wa — Tinh thần Hòa hợp của Hanbi Sushi) |
| **Tiêu đề chính màn hình (H1 căn giữa)** | Serif (`--font-serif`) | `font-serif text-2xl sm:text-[28px] font-bold tracking-tight text-foreground text-center leading-tight` | • Login: `Đăng nhập`<br>• Register: `Tạo tài khoản`<br>• Forgot: `Khôi phục mật khẩu` |
| **Mô tả phụ 2 dòng dưới H1 (Subtitle)** | Sans (`--font-sans`) | `mt-2 text-center text-xs sm:text-[13px] leading-relaxed text-muted-foreground max-w-[300px] mx-auto` | • Login: `Nhập email và mật khẩu để truy cập sổ địa chỉ cùng lịch sử đặt món của bạn.`<br>• Register: `Đăng ký thành viên Hanbi Sushi để lưu địa chỉ giao nhanh và theo dõi đơn hàng.`<br>• Forgot: `Nhập địa chỉ email đã đăng ký để nhận hướng dẫn đặt lại mật khẩu tài khoản.` |
| **Chữ nhập & Placeholder trong Pill Input** | Sans (`--font-sans`) | `text-sm text-foreground placeholder:text-muted-foreground/75 font-normal` | `Địa chỉ email`, `Mật khẩu`, `Họ và tên`, `Số điện thoại (10 số)`, `Xác nhận mật khẩu` |
| **Hàng Tiện ích phụ (`Ghi nhớ` & `Quên mật khẩu`)** | Sans (`--font-sans`) | `text-xs font-medium text-muted-foreground` (Link phải: `text-foreground/85 hover:text-primary font-medium`) | Trái: `Ghi nhớ đăng nhập`<br>Phải: `Quên mật khẩu?` |
| **Chữ trên Nút Pill CTA Chính** | Sans (`--font-sans`) | `text-sm sm:text-[15px] font-semibold tracking-tight text-primary-foreground` | • Login: `Đăng nhập`<br>• Register: `Tạo tài khoản`<br>• Forgot: `Tiếp tục` |
| **Dòng chuyển đổi chế độ dưới CTA** | Sans (`--font-sans`) | Text: `text-xs sm:text-[13px] text-muted-foreground`<br>Link: `font-semibold text-primary hover:underline underline-offset-4 ml-1 cursor-pointer` | • Login: `Chưa có tài khoản?` **`Đăng ký ngay`**<br>• Register: `Đã có tài khoản?` **`Đăng nhập tại đây`**<br>• Forgot: `Đã nhớ mật khẩu?` **`Quay lại đăng nhập`** |
| **Tiêu đề phân cách chân trang** | Sans (`--font-sans`) | `text-center text-xs text-muted-foreground` | `Hoặc tiếp tục với tiện ích nhanh` |

---

## 4. Kiến Trúc Bố Cục Đáp Ứng: Mobile Native Screen vs. Desktop Split Showcase

Để vừa tái hiện **chuẩn xác 100% mẫu Mobile** của Chủ tịch trên điện thoại, vừa đảm bảo trên màn hình **Desktop rộng (`>= 1024px`)** trang `/account` vẫn cân đối, sang trọng và mang đậm hơi thở ẩm thực Nhật Bản:

```
+-----------------------------------------------------------------------------------+
| DESKTOP (>= 1024px): max-w-5xl mx-auto py-10 px-6 grid lg:grid-cols-12 gap-10     |
|                                                                                   |
|  +-----------------------------------+   +-------------------------------------+  |
|  | CỘT TRÁI (lg:col-span-6)          |   | CỘT PHẢI (lg:col-span-6)            |  |
|  | JAPANESE EDITORIAL SHOWCASE       |   | MOBILE-STYLE PILL AUTH CARD         |  |
|  | (Chỉ hiển thị trên Desktop `lg:`) |   | (Hiển thị 100% trên cả Mobile & PC) |  |
|  |                                   |   |                                     |  |
|  |  FIG. 01             Hanbi Sushi  |   |  ( < )                              |  |
|  |  +-----------------------------+  |   |                 [和]                |  |
|  |  |                             |  |   |              Đăng nhập              |  |
|  |  |   Ảnh Nhiếp Ảnh Sushi Thật  |  |   |     Nhập email và mật khẩu để...    |  |
|  |  |       (SafeImage 5:4)       |  |   |                                     |  |
|  |  +-----------------------------+  |   |   ( [✉]  Địa chỉ email          )   |  |
|  |      +-------------------------+  |   |   ( [🔒] Mật khẩu            👁 )   |  |
|  |      | [和] TRIẾT LÝ ẨM THỰC   |  |   |                                     |  |
|  |      +-------------------------+  |   |   [x] Ghi nhớ        Quên mật khẩu? |  |
|  |  -------------------------------  |   |                                     |  |
|  |  01 | Lưu sổ địa chỉ giao nhanh   |   |   (          Đăng nhập          )   |  |
|  |  02 | Theo dõi lịch sử đơn mua    |   |                                     |  |
|  |  03 | Đặc quyền thành viên Hanbi  |   |    Chưa có tài khoản? Đăng ký ngay  |  |
|  |                                   |   |   -------------------------------   |  |
|  |                                   |   |        Hoặc tiếp tục đặt món        |  |
|  |                                   |   |      ( 🛍 Đặt món ) ( 📦 Tra đơn )  |  |
|  +-----------------------------------+   +-------------------------------------+  |
+-----------------------------------------------------------------------------------+
```

### 4.1. Trên Thiết Bị Di Động & Tablet Nhỏ (`< 1024px` — Mobile-First Native Feel)
- **Tập trung 100% vào Khung Pill Auth Card** (ẩn cột ảnh Editorial bên trái bằng `hidden lg:flex lg:col-span-6` để người dùng không bị phân tâm hay phải cuộn trang dài).
- **Khung bao Mobile (`<div className="mx-auto w-full max-w-[420px]">`):**
  - Nền thẻ bo góc lớn mềm mại như khung màn hình trong ảnh mẫu:
    `rounded-[28px] sm:rounded-[32px] border border-border/70 bg-muted/35 dark:bg-card/90 p-6 sm:p-8 shadow-sm`
  - Khoảng cách đệm trên/dưới thoáng đãng (`py-4 pb-24 sm:py-10`), vừa vặn trong một tầm nhìn màn hình điện thoại (viewport) mà không cần cuộn phức tạp.

### 4.2. Trên Màn Hình Desktop (`>= 1024px` — Harmonized Split Layout)
- **Container tổng:** `mx-auto max-w-5xl px-4 py-6 pb-24 sm:px-6 sm:py-10 md:pb-14 lg:py-14`
- **Grid 12 cột:** `grid grid-cols-1 lg:grid-cols-12 gap-10 lg:gap-12 items-center`
  - **Cột Trái (`hidden lg:flex lg:col-span-6 flex-col justify-center`):** Giữ bố cục nghệ thuật nhiếp ảnh Sushi (`SafeImage` tỉ lệ `aspect-[5/4]` bo góc `rounded-2xl`, chú thích `FIG. 01`, thẻ triện Kanji `和` và danh sách 3 đặc quyền `01`–`03` kẻ vạch đỏ `border-l-2 border-primary/70`) đặt trực tiếp trên nền trang sáng thoáng.
  - **Cột Phải (`lg:col-span-6 flex justify-center`):** Đặt chiếc **Clean Pill Auth Card** (`w-full max-w-[420px] rounded-[32px] border border-border/80 bg-muted/35 dark:bg-card/90 p-8 shadow-sm`) làm tâm điểm tương tác.

---

## 5. Đặc Tả Chi Tiết Từng Component & Class Tailwind (Theo Ảnh Mẫu Chủ Tịch)

### 5.1. Thanh Điều Hướng Đỉnh Card & Nút Back Tròn (`<`)
Ở góc trên cùng bên trái của Auth Card luôn có nút Back tròn màu trắng nổi nhẹ giống hệt cả 3 màn hình trong ảnh mẫu:
- **Hành vi thông minh của nút Back `<`:**
  - Nếu đang ở màn hình `forgot` (`Khôi phục mật khẩu`): Bấm `<` sẽ quay về màn hình `login` (`Đăng nhập`).
  - Nếu đang ở màn hình `register` (`Tạo tài khoản`): Bấm `<` sẽ quay về màn hình `login` (hoặc quay lại trang trước nếu vào trực tiếp).
  - Nếu đang ở màn hình `login` (`Đăng nhập`): Bấm `<` sẽ điều hướng về `redirectTarget` (ví dụ `/checkout` nếu khách đến từ trang thanh toán) hoặc về `/menu` / trang chủ.
- **Cấu trúc HTML & Class Tailwind:**
  ```tsx
  <div className="flex items-center justify-between">
    <button
      type="button"
      onClick={handleBackClick}
      aria-label="Quay lại"
      className="flex size-10 items-center justify-center rounded-full border border-border/70 bg-card text-foreground shadow-xs transition-all hover:border-primary/40 hover:text-primary active:scale-95 cursor-pointer"
    >
      <ChevronLeft className="size-5 stroke-[2]" />
    </button>

    {/* Nhãn thương hiệu nhỏ gọn tinh tế góc phải (tùy chọn) */}
    <span className="font-mono text-[10px] uppercase tracking-[0.2em] text-muted-foreground/80">
      HANBI SUSHI • 和
    </span>
  </div>
  ```

### 5.2. Khu Vực Header Căn Giữa (Hanko Stamp `和` + Title + 2-Line Subtitle)
Ngay dưới hàng nút Back là khối tiêu đề căn giữa giống bố cục `Log in` / `Create Account` / `Forgot Password` trong ảnh mẫu, điểm thêm dấu triện đỏ Nhật Bản:
- **Container:** `mt-4 mb-6 text-center`
- **Con dấu Triện Đỏ Nhật Bản (`和`):**
  ```tsx
  <div
    aria-hidden="true"
    className="mx-auto mb-3 flex size-10 items-center justify-center rounded-xl border border-primary/30 bg-primary/8 font-serif text-lg font-bold text-primary shadow-2xs select-none"
  >
    和
  </div>
  ```
- **Tiêu đề chính (`<h1>`):**
  `font-serif text-2xl sm:text-[28px] font-bold tracking-tight text-foreground`
- **Mô tả phụ 2 dòng (`<p>`):**
  `mt-2 mx-auto max-w-[300px] text-xs sm:text-[13px] leading-relaxed text-muted-foreground`

### 5.3. Ô Nhập Liệu Dạng Viên Thuốc (Pill Input Fields `h-13 rounded-full`)
Đây là chi tiết đặc trưng nhất trong mẫu của Chủ tịch: mỗi ô input là một thẻ hình viên thuốc (`rounded-full`) cao `52px` (`h-13`), nền trắng sạch sẽ (`bg-card`), có icon nhỏ gọn bên trái và không có label chữ in hoa đè phía trên.

- **Wrapper mỗi trường input:** `relative flex items-center`
- **Bọc Icon Bên Trái (Filled-style Soft Badge):**
  Trong ảnh mẫu, icon `Mail`, `Lock`, `User` bên trái có độ đậm vừa phải, rõ nét. Ta đặt icon trong một vòng tròn nền nhẹ hoặc icon `size-4.5` đặt tại `left-4`:
  ```tsx
  <span
    aria-hidden="true"
    className="pointer-events-none absolute left-4 flex size-7 items-center justify-center rounded-full bg-muted/70 text-muted-foreground transition-colors group-focus-within:bg-primary/10 group-focus-within:text-primary"
  >
    <Mail className="size-3.5 stroke-[2.2]" />
  </span>
  ```
- **Class Chuẩn Cho `<Input />` (hoặc `<input>`):**
  - **Default:**
    `h-13 w-full rounded-full border border-border/70 bg-card pl-13 pr-5 text-sm text-foreground placeholder:text-muted-foreground/75 shadow-xs transition-all`
  - **Hover:**
    `hover:border-border`
  - **Focus (`focus-visible`):**
    `focus-visible:border-primary/70 focus-visible:ring-3 focus-visible:ring-primary/12 focus-visible:outline-none`
  - **Disabled / Submitting:**
    `disabled:cursor-not-allowed disabled:opacity-60`
- **Nút Con Mắt Ẩn/Hiện Mật Khẩu (`Eye` / `EyeOff` bên phải ô Mật khẩu & Xác nhận mật khẩu):**
  - Khi ô input là mật khẩu, thêm `pr-12` vào input và đặt nút bấm ở `right-3.5`:
  ```tsx
  <button
    type="button"
    onClick={() => setShowPassword((prev) => !prev)}
    tabIndex={-1}
    aria-label={showPassword ? "Ẩn mật khẩu" : "Hiện mật khẩu"}
    className="absolute right-3.5 flex size-8 items-center justify-center rounded-full text-muted-foreground transition-colors hover:bg-muted/60 hover:text-foreground cursor-pointer"
  >
    {showPassword ? (
      <EyeOff className="size-4" />
    ) : (
      <Eye className="size-4" />
    )}
  </button>
  ```

### 5.4. Chi Tiết Các Trường Theo Từng Màn Hình (3 Modes)

#### Màn hình 1: Đăng nhập (`activeTab === "login"`)
1. **Ô Email (`type="email"`):**
   - Icon trái: `Mail`
   - Placeholder: `"Địa chỉ email của bạn"`
   - `aria-label="Địa chỉ email"`
2. **Ô Mật khẩu (`type="password"` / `"text"`):**
   - Icon trái: `Lock`
   - Placeholder: `"Mật khẩu"`
   - Icon phải: `Eye` / `EyeOff`
   - `aria-label="Mật khẩu"`
3. **Hàng Tiện ích dưới ô Mật khẩu (`Remember me` & `Forgot Password` — Giống hệt ảnh mẫu 1):**
   ```tsx
   <div className="flex items-center justify-between px-2 pt-0.5 text-xs">
     <label className="inline-flex cursor-pointer items-center gap-2 text-muted-foreground select-none hover:text-foreground">
       <input
         type="checkbox"
         checked={rememberMe}
         onChange={(e) => setRememberMe(e.target.checked)}
         className="size-3.5 rounded border-border accent-primary cursor-pointer"
       />
       <span>Ghi nhớ đăng nhập</span>
     </label>

     <button
       type="button"
       onClick={() => handleSwitchTab("forgot")}
       className="font-medium text-foreground/80 transition-colors hover:text-primary cursor-pointer"
     >
       Quên mật khẩu?
     </button>
   </div>
   ```

#### Màn hình 2: Tạo tài khoản (`activeTab === "register"`)
Bao gồm các ô Pill xếp dọc (`space-y-3`) giống hệt ảnh mẫu 2 (`Create Account`), bổ sung trường Số điện thoại chuẩn nghiệp vụ giao đồ ăn TP.HCM của Hanbi Sushi:
1. **Ô Họ và tên (`type="text"`):**
   - Icon trái: `User`
   - Placeholder: `"Họ và tên (VD: Nguyễn Văn An)"`
2. **Ô Số điện thoại (`type="tel"`):**
   - Icon trái: `Phone`
   - Placeholder: `"Số điện thoại nhận hàng (10 số)"`
3. **Ô Địa chỉ Email (`type="email"`):**
   - Icon trái: `Mail`
   - Placeholder: `"Địa chỉ email"`
4. **Ô Mật khẩu (`type="password"`):**
   - Icon trái: `Lock` + Nút phải `Eye`/`EyeOff`
   - Placeholder: `"Mật khẩu (tối thiểu 8 ký tự)"`
5. **Ô Xác nhận mật khẩu (`type="password"` — Bổ sung theo đúng ảnh mẫu `Create Account`):**
   - Icon trái: `Lock` + Nút phải `Eye`/`EyeOff`
   - Placeholder: `"Xác nhận lại mật khẩu"`
   - *Rule kiểm tra:* Nếu `regConfirmPassword !== regPassword`, báo lỗi inline: `"Mật khẩu xác nhận chưa trùng khớp."`

#### Màn hình 3: Khôi phục mật khẩu (`activeTab === "forgot"`)
Tái hiện đúng màn hình thứ 3 (`Forgot Password`) trong ảnh mẫu của Chủ tịch:
1. **Ô Địa chỉ Email (`type="email"`):**
   - Icon trái: `Mail`
   - Placeholder: `"Nhập địa chỉ email đã đăng ký"`
2. **Nút Pill CTA:** `"Tiếp tục"` (`h-13 w-full rounded-full bg-primary...`)
3. **Trạng thái sau khi bấm "Tiếp tục" (Feedback thân thiện, trung thực với hệ thống hiện tại):**
   - Hiển thị hộp thông báo xác nhận nhẹ nhàng dạng Soft Card (`rounded-2xl border border-primary/25 bg-card p-4 text-xs leading-relaxed text-foreground space-y-2`):
     - Thông báo đã ghi nhận yêu cầu cho email vừa nhập và hướng dẫn khách hàng liên hệ nhanh Tổng đài / Hotline Hanbi Sushi (`contactPhone`) nếu cần cấp lại mật khẩu khẩn cấp để đặt món ngay, kèm nút **"Quay lại Đăng nhập"**.

### 5.5. Banner Báo Lỗi Inline (`role="alert"`)
Khi người dùng nhập sai định dạng hoặc sai mật khẩu, hiển thị banner bo tròn mềm mại đồng bộ với các ô Pill:
```tsx
{formError && (
  <div
    role="alert"
    className="flex items-center gap-2.5 rounded-2xl border border-destructive/30 bg-destructive/10 px-4 py-3 text-xs sm:text-sm text-destructive animate-in fade-in duration-150"
  >
    <AlertCircle className="size-4 shrink-0" />
    <span className="leading-snug">{formError}</span>
  </div>
)}
```

### 5.6. Nút Hành Động Chính Dạng Pill Đỏ Sơn Mài (Primary Pill CTA)
Thay thế nút màu xanh lá trong ảnh mẫu bằng nút Pill đỏ Cinnabar (`bg-primary`) có độ nổi tinh tế:
```tsx
<Button
  type="submit"
  disabled={isSubmitting}
  className="mt-2 h-13 w-full rounded-full bg-primary px-6 text-sm sm:text-[15px] font-semibold text-primary-foreground shadow-md shadow-primary/20 transition-all hover:bg-primary/90 hover:shadow-lg hover:shadow-primary/25 active:scale-[0.99] cursor-pointer"
>
  {isSubmitting ? (
    <>
      <Loader2 className="mr-2 size-4 animate-spin" />
      <span>
        {activeTab === "login"
          ? "Đang đăng nhập..."
          : activeTab === "register"
            ? "Đang tạo tài khoản..."
            : "Đang xử lý..."}
      </span>
    </>
  ) : (
    <span>
      {activeTab === "login"
        ? "Đăng nhập"
        : activeTab === "register"
          ? "Tạo tài khoản"
          : "Tiếp tục"}
    </span>
  )}
</Button>
```

### 5.7. Dòng Chuyển Đổi Chế Độ Inline Dưới Nút CTA (`Don't have an account? Sign Up here`)
Giống hệt vị trí trong ảnh mẫu của Chủ tịch (nằm ngay dưới nút Pill CTA chính và phía trên đường kẻ ngang):
```tsx
<p className="pt-1 text-center text-xs sm:text-[13px] text-muted-foreground">
  {activeTab === "login" ? (
    <>
      Chưa có tài khoản?{" "}
      <button
        type="button"
        onClick={() => handleSwitchTab("register")}
        disabled={isSubmitting}
        className="font-semibold text-primary hover:underline underline-offset-4 cursor-pointer"
      >
        Đăng ký ngay
      </button>
    </>
  ) : activeTab === "register" ? (
    <>
      Đã có tài khoản?{" "}
      <button
        type="button"
        onClick={() => handleSwitchTab("login")}
        disabled={isSubmitting}
        className="font-semibold text-primary hover:underline underline-offset-4 cursor-pointer"
      >
        Đăng nhập tại đây
      </button>
    </>
  ) : (
    <>
      Đã nhớ mật khẩu?{" "}
      <button
        type="button"
        onClick={() => handleSwitchTab("login")}
        disabled={isSubmitting}
        className="font-semibold text-primary hover:underline underline-offset-4 cursor-pointer"
      >
        Quay lại đăng nhập
      </button>
    </>
  )}
</p>
```

### 5.8. Khu Vực Chân Card: Đường Kẻ Ngang & Hàng Nút Tròn/Pill Tiện Ích Nhanh
Trong ảnh mẫu của Chủ tịch, phía dưới dòng `Don't have an account? Sign Up here` là:
1. Một đường kẻ ngang mảnh (`border-t border-border/70`).
2. Dòng chữ nhỏ căn giữa (`Or Continue With Account`).
3. Hàng nút tròn màu trắng nổi (`bg-card shadow-xs rounded-full`) ở dưới cùng.

Vì hệ thống Hanbi Sushi sử dụng xác thực Email/Mật khẩu kết hợp **Đặt món Khách vãng lai (Guest Checkout)** và **Tra cứu đơn hàng**, khu vực chân card này được custom theo đúng bố cục thị giác của ảnh mẫu nhưng phục vụ 100% tính năng thật của nhà hàng (không để nút Facebook/Apple giả không hoạt động):
```tsx
<div className="mt-6 border-t border-border/70 pt-5 space-y-3.5">
  <p className="text-center text-xs text-muted-foreground">
    Hoặc tiếp tục không cần tài khoản
  </p>

  <div className="flex items-center justify-center gap-3">
    <Link
      href={redirectTarget || "/menu"}
      className="group inline-flex h-11 items-center gap-2 rounded-full border border-border/70 bg-card px-4 text-xs font-semibold text-foreground shadow-xs transition-all hover:border-primary/40 hover:text-primary active:scale-95"
    >
      <ShoppingBag className="size-3.5 text-primary" />
      <span>
        {redirectTarget === "/checkout" ? "Thanh toán Khách" : "Đặt món ngay"}
      </span>
    </Link>

    <Link
      href="/track-order"
      className="group inline-flex h-11 items-center gap-2 rounded-full border border-border/70 bg-card px-4 text-xs font-semibold text-foreground shadow-xs transition-all hover:border-primary/40 hover:text-primary active:scale-95"
    >
      <Package className="size-3.5 text-primary" />
      <span>Tra cứu đơn</span>
    </Link>
  </div>
</div>
```

---

## 6. Bảng Đối Chiếu Thay Đổi: Giao Diện Cũ vs. Thiết Kế Mới Theo Mẫu Chủ Tịch

| Thành phần | Giao diện cũ (Bị phê bình) | Thiết kế mới theo mẫu Mobile Chủ tịch + Hanbi Sushi |
| :--- | :--- | :--- |
| **Định hướng bố cục Mobile** | Cột banner đen `#0b0e14` dài dòng đẩy form xuống sâu bên dưới | **Full-focus Soft Card** (`rounded-[28px] bg-muted/35 p-6`): Form xuất hiện ngay lập tức với nút Back tròn `<`, giống hệt app di động cao cấp. |
| **Điều hướng Chuyển chế độ** | Thanh Segmented Tab 2 nút cục mịch ở đầu form | **Bỏ thanh Tab ở đầu**; dùng dòng link inline dưới nút CTA (`Chưa có tài khoản? Đăng ký ngay`) + nút Back tròn `<` góc trái trên. |
| **Số màn hình chế độ** | Chỉ có 2 tab (`login`, `register`) | Hỗ trợ trọn vẹn **3 màn hình** như ảnh mẫu: `Đăng nhập` (`login`), `Tạo tài khoản` (`register` có thêm ô *Xác nhận mật khẩu*), và `Khôi phục mật khẩu` (`forgot`). |
| **Kiểu dáng Ô Input** | `rounded-xl h-11` kèm dòng `<label>` phía trên gây dài dòng | **Pill Input `rounded-full h-13` (`52px`)** nền `bg-card` trắng nổi nhẹ, icon tròn bên trái (`Mail`, `Lock`, `User`, `Phone`), không dùng label chữ đè phía trên. |
| **Hàng tiện ích dưới Password** | Không có | Có hàng **`[x] Ghi nhớ đăng nhập`** bên trái và **`Quên mật khẩu?`** bên phải ngay dưới ô mật khẩu ở màn Đăng nhập. |
| **Nút CTA Chính** | `rounded-xl h-11.5` kèm icon `UserCheck` | **Pill Button `rounded-full h-13`** màu đỏ son Cinnabar (`bg-primary shadow-md shadow-primary/20`), chữ căn giữa thanh lịch. |
| **Khu vực chân Card** | Hộp chữ nhật `rounded-xl` | Đường kẻ mảnh ngang + dòng chữ căn giữa *"Hoặc tiếp tục không cần tài khoản"* + cặp nút Pill nổi `bg-card rounded-full shadow-xs` (**Đặt món ngay** / **Tra cứu đơn**). |
| **Điểm nhấn Nhật Bản** | Chấm `blur-3xl` màu vàng `#d4a853` lòe loẹt | **Con dấu Triện đỏ Hanko `和`** đặt căn giữa phía trên tiêu đề Serif `Playfair Display`; trên Desktop kết hợp cột trái nhiếp ảnh Sushi `FIG. 01` chuẩn `BrandStorySection`. |

---

## 7. Đồng Bộ Các Điểm Chạm Điều Hướng Sang `/account` (Khi Loại Bỏ `AuthModal`)

1. **`AccountDropdown` (`apps/storefront/src/components/layout/account-dropdown.tsx`):**
   - Nút `"Đăng nhập / Tạo tài khoản"` chuyển thành `<Link href="/account?mode=login">` (bo tròn `rounded-full h-9` để đồng bộ với ngôn ngữ Pill của trang Auth).
2. **`CheckoutView` (`apps/storefront/src/components/checkout/checkout-view.tsx`):**
   - Nút `"Đăng nhập"` trong banner gợi ý ở Bước 1 chuyển thành `<Link href="/account?mode=login&redirect=/checkout">` (bo tròn `rounded-full h-8 px-3.5`).
   - Khi người dùng đăng nhập/đăng ký thành công trên `/account?mode=login&redirect=/checkout`, hệ thống tự động điều hướng trả về `/checkout` (hoặc bấm nút Back `<` trên đầu card để quay lại `/checkout` ngay lập tức).
