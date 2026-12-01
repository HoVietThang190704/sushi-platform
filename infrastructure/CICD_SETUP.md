# Hướng dẫn Cài đặt CI/CD Tự động lên 1 VPS (Phương án B - Docker + GHCR + Caddy)

Mô hình này giúp **VPS nhẹ gánh tối đa**: Toàn bộ việc nặng (`pnpm install`, `prisma generate`, chạy Unit Test, `next build` của 2 web Next.js 16) đều do **máy chủ GitHub Actions làm hộ**, đóng gói thành Docker Image đẩy lên **GitHub Container Registry (`ghcr.io`)**. VPS chỉ việc tải image đã build sẵn về chạy trong vài giây!

---

## 1. Kiến trúc trên VPS khi hoàn tất

```text
Internet (HTTPS 443 - Tự động SSL Let's Encrypt)
   │
   ▼
[Caddy Reverse Proxy]
   ├── sushi.yourdomain.com
   │     ├── /api/*, /socket.io/*  ──► [sushi-api :3000]  (Gateway + 4 Microservices)
   │     └── /*                    ──► [sushi-storefront :3006]
   │
   └── admin.sushi.yourdomain.com
         ├── /api/*, /socket.io/*  ──► [sushi-api :3000]
         └── /*                    ──► [sushi-admin-web :3005]
                                              │
                         ┌────────────────────┼────────────────────┐
                         ▼                    ▼                    ▼
                  [sushi-postgres]      [sushi-redis]      [sushi-rabbitmq]
                  (Chỉ mở nội bộ)      (Chỉ mở nội bộ)     (Chỉ mở nội bộ)
```

---

## 2. Chuẩn bị lần đầu trên VPS (Ubuntu 22.04 / 24.04) — Chỉ làm 1 lần

### Bước 2.1: Cài Docker & Mở tường lửa cổng 80/443
```bash
# Cài Docker chính chủ
curl -fsSL https://get.docker.com | sudo sh
sudo usermod -aG docker $USER

# Chỉ mở cổng SSH (22) và Web HTTP/HTTPS (80, 443)
sudo ufw allow OpenSSH
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow 443/udp
sudo ufw --force enable
```
*(Đăng xuất SSH rồi đăng nhập lại để quyền nhóm `docker` có hiệu lực).*

### Bước 2.2: Trỏ tên miền (DNS A Record) về IP của VPS
Trong trang quản lý tên miền (Cloudflare / Tenten / Matbao...):
- Tạo bản ghi `A`: `@` (hoặc `sushi`) → `IP_CUA_VPS` *(Lưu ý: nếu dùng Cloudflare, nên tắt đám mây cam sang **DNS Only** trong lần đầu để Caddy lấy SSL trực tiếp mượt nhất, hoặc bật chế độ SSL **Full (Strict)**)*.
- Tạo bản ghi `A`: `admin.sushi` → `IP_CUA_VPS`.

### Bước 2.3: Clone repo về `/opt/sushi-platform` và tạo `.env`
```bash
sudo mkdir -p /opt/sushi-platform
sudo chown -R $USER:$USER /opt/sushi-platform

# Nếu repo GitHub của bạn là Private, tạo SSH key cho VPS để pull code:
ssh-keygen -t ed25519 -C "vps-repo-deploy" -f ~/.ssh/id_ed25519 -N ""
cat ~/.ssh/id_ed25519.pub
# -> Copy dòng kết quả dán vào GitHub Repo -> Settings -> Deploy keys -> Add deploy key

git clone git@github.com:<ten-tai-khoan>/<ten-repo>.git /opt/sushi-platform
cd /opt/sushi-platform

# Tạo file .env Production từ file mẫu
cp .env.prod.example .env
chmod 600 .env
nano .env
```
Trong `.env`, nhớ điền:
- `GHCR_IMAGE_PREFIX=ghcr.io/<ten-tai-khoan-viet-thuong>/<ten-repo-viet-thuong>`
- `STOREFRONT_DOMAIN` và `ADMIN_DOMAIN`
- Sinh mật khẩu ngẫu nhiên an toàn bằng lệnh `openssl rand -hex 24` cho `POSTGRES_PASSWORD`, `REDIS_PASSWORD`, `RABBITMQ_DEFAULT_PASS`, và `openssl rand -hex 32` cho `JWT_SECRET`, `JWT_REFRESH_SECRET`.
- Thông tin `CLOUDINARY_*`.

---

## 3. Cài đặt GitHub Secrets để bật Tự động Deploy

1. **Tạo cặp khoá SSH dành riêng cho GitHub Actions đăng nhập vào VPS** (chạy trên VPS):
   ```bash
   ssh-keygen -t ed25519 -C "github-actions-cd" -f ~/.ssh/github_actions_key -N ""
   cat ~/.ssh/github_actions_key.pub >> ~/.ssh/authorized_keys
   chmod 600 ~/.ssh/authorized_keys

   # Hiển thị Private Key để copy sang GitHub Secrets:
   cat ~/.ssh/github_actions_key
   ```
2. Vào repo trên GitHub → **Settings** → **Secrets and variables** → **Actions** → **New repository secret**, thêm các biến sau:

| Tên Secret | Giá trị | Bắt buộc? |
| :--- | :--- | :---: |
| `VPS_HOST` | Địa chỉ IP của VPS (ví dụ `103.xxx.xxx.xxx`) | Có |
| `VPS_USER` | Tài khoản SSH trên VPS (ví dụ `ubuntu` hoặc `root`) | Có |
| `VPS_SSH_KEY` | Toàn bộ nội dung `cat ~/.ssh/github_actions_key` (gồm cả dòng `BEGIN` và `END`) | Có |
| `VPS_PORT` | Cổng SSH (mặc định `22`, có thể bỏ trống nếu dùng 22) | Tuỳ chọn |
| `VPS_APP_DIR` | `/opt/sushi-platform` (mặc định đã là `/opt/sushi-platform`) | Tuỳ chọn |
| `TELEGRAM_BOT_TOKEN` | Token bot Telegram để nhận tin nhắn báo deploy thành công/lỗi | Tuỳ chọn |
| `TELEGRAM_CHAT_ID` | Chat ID nhận thông báo Telegram | Tuỳ chọn |

---

## 4. Chạy Deploy lần đầu tiên (1 Click!)

Vì lần đầu tiên đẩy lên chưa có thay đổi đủ ở cả 3 thư mục cùng lúc:
1. Push toàn bộ code này lên nhánh `main` của GitHub.
2. Vào tab **Actions** trên GitHub → Chọn workflow **CI/CD - Sushi Platform (VPS + GHCR)** → Bấm nút **Run workflow** (giữ nguyên tick chọn *Build và Deploy lại toàn bộ cả 3 app*) → **Run workflow**.

**Từ các lần sau trở đi**, mỗi khi bạn code xong và `git push origin main`:
- Sửa riêng giao diện `storefront` → GitHub Actions **chỉ build lại đúng `storefront`** và cập nhật container `sushi-storefront` trên VPS (mất ~1–2 phút, API không hề bị khởi động lại!).
- Sửa `apps/api` hoặc thêm migration Prisma → GitHub Actions chạy Unit Test → Build `api` → SSH vào VPS **tự động chụp Backup lên Google Drive** → chạy `prisma migrate deploy` + đảm bảo tài khoản `admin@gmail.com` (`Admin@123.`) → cập nhật `sushi-api` → kiểm tra `/health/redis` xanh mượt rồi báo về Telegram!
