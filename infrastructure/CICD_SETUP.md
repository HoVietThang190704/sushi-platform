# Hướng Dẫn Toàn Tập Deploy Sushi Platform Lên VPS (`160.250.181.54`)

Tài liệu chuẩn hoá duy nhất từ A → Z cho hệ thống **Sushi Platform** chạy trên **1 VPS (`160.250.181.54`)** theo kiến trúc **Docker + GitHub Actions CI/CD (`ghcr.io`) + Caddy Auto-HTTPS + Tự động Backup lên Google Drive 5TB**.

---

## Tổng quan kiến trúc triển khai

Toàn bộ công việc nặng (`pnpm install`, `prisma generate`, chạy Unit Test, `next build` của 2 web Next.js 16) đều do **máy chủ GitHub Actions làm hộ** và đóng gói sẵn thành Docker Image trên `ghcr.io`. VPS `160.250.181.54` chỉ việc tải image nhẹ về chạy trong vài giây, không bao giờ lo treo CPU hay tràn RAM lúc cập nhật phiên bản mới!

```mermaid
flowchart TD
    GH["GitHub Actions CI/CD (Build trên Cloud)"] -->|"Push Docker Images"| GHCR["GitHub Container Registry (ghcr.io)"]
    GH -->|"SSH kích hoạt deploy-vps.sh"| Caddy

    User["Khách hàng / Quản trị viên"] --> Caddy["sushi-caddy (Cổng 80 / 443 / 8080)"]
    Caddy -->|"tenmien.com (hoặc IP :80)"| Storefront["sushi-storefront (:3006)"]
    Caddy -->|"admin.tenmien.com (hoặc IP :8080)"| Admin["sushi-admin-web (:3005)"]
    Caddy -->|"/api/* & /socket.io/*"| API["sushi-api (:3000..3004)"]

    API --> PG["sushi-postgres (127.0.0.1:5432)"]
    API --> Redis["sushi-redis (127.0.0.1:6379)"]
    API --> MQ["sushi-rabbitmq (127.0.0.1:5672)"]

    PG -->|"Cron mỗi 2h (pg_dump + AES-256 + rclone)"| GDrive["Google Drive 5TB (Giữ 60 ngày + 2 năm)"]
```

---

## Bước 1: Gộp code từ nhánh `dev` sang `main` ở máy cá nhân

Vì các thư mục `apps/api`, `apps/storefront`, `apps/admin-web` là **Git Submodules**, mỗi khi muốn phát hành lên VPS (workflow CI/CD lắng nghe nhánh `main`), bạn gộp `dev` → `main` cho các submodule trước rồi tới repo gốc:

```powershell
# 1. Gộp dev -> main cho từng submodule (chạy trên PowerShell máy Windows)
foreach ($app in @("apps/api", "apps/storefront", "apps/admin-web")) {
  git -C "e:\Workspace\DuAnCaNhan\sushi-platform\$app" checkout main
  git -C "e:\Workspace\DuAnCaNhan\sushi-platform\$app" merge dev
  git -C "e:\Workspace\DuAnCaNhan\sushi-platform\$app" push origin main
  git -C "e:\Workspace\DuAnCaNhan\sushi-platform\$app" checkout dev
}

# 2. Gộp dev -> main cho repo gốc sushi-platform và cập nhật con trỏ submodule lên main
cd e:\Workspace\DuAnCaNhan\sushi-platform
git checkout main
git merge dev
git submodule foreach 'git checkout main && git pull origin main'
git add apps/api apps/storefront apps/admin-web
git commit -m "chore(release): sync submodules to main" ; git push origin main
git checkout dev
```

---

## Bước 2: Kết nối SSH vào VPS `160.250.181.54`, Tạo 4GB Swap & Cài Docker

Mở **PowerShell** trên máy cá nhân và đăng nhập vào VPS:

```powershell
ssh root@160.250.181.54
```
*(Nếu VPS đang cài hệ điều hành cũ, khuyên bạn chọn **Ubuntu 24.04 LTS** trong trang quản lý VPS trước khi bắt đầu).*

Chạy cụm lệnh sau trên VPS để cập nhật hệ thống, **tạo 4GB Swap RAM** (chống tràn bộ nhớ cho gói VPS cơ bản), cài Docker chính chủ và bật tường lửa `ufw`:

```bash
# 1. Cập nhật hệ điều hành và cài công cụ thiết yếu (KHÔNG cài nginx ngoài để nhường cổng 80/443 cho Caddy)
apt update && apt upgrade -y
apt install -y curl git ufw gnupg ca-certificates postgresql-client

# 2. Tạo 4GB Swap RAM (nếu chưa có)
if [ ! -f /swapfile ]; then
  fallocate -l 4G /swapfile
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
  echo '/swapfile none swap sw 0 0' | tee -a /etc/fstab
fi
free -h

# 3. Cài đặt Docker Engine & Docker Compose v2
curl -fsSL https://get.docker.com | sh
systemctl enable --now docker
docker --version && docker compose version

# 4. Bật tường lửa: chỉ mở SSH (22), HTTP/HTTPS (80, 443) và cổng 8080 (nếu chạy tạm bằng IP)
ufw allow OpenSSH
ufw allow 80/tcp
ufw allow 443/tcp
ufw allow 443/udp
ufw allow 8080/tcp
ufw --force enable
ufw status
```

---

## Bước 3: Clone Mã Nguồn về `/opt/sushi-platform` & Tạo File `.env`

### 3.1. Tạo SSH Key để VPS kéo code từ GitHub (nếu Repo là Private)
```bash
ssh-keygen -t ed25519 -C "vps-160.250.181.54" -N "" -f ~/.ssh/id_ed25519
cat ~/.ssh/id_ed25519.pub
```
👉 Copy dòng `ssh-ed25519 ...` dán vào **GitHub (tài khoản `HoVietThang190704`) → Settings → SSH and GPG keys → New SSH key** (như vậy VPS kéo được cả repo gốc lẫn cả 3 repo submodule!).

### 3.2. Clone dự án kèm Submodules về đúng `/opt/sushi-platform`
```bash
mkdir -p /opt
git clone --recurse-submodules -b main git@github.com:HoVietThang190704/sushi-platform.git /opt/sushi-platform
cd /opt/sushi-platform
chmod +x infrastructure/docker/init-db-prod/*.sh infrastructure/scripts/*.sh apps/api/docker-entrypoint.sh
```
*(Nếu repo của bạn để Public và không cần SSH key, có thể thay URL trên bằng `https://github.com/HoVietThang190704/sushi-platform.git`).*

### 3.3. Khởi tạo file `.env` tự động sinh mật khẩu mạnh

Chọn **1 trong 2 chế độ** dưới đây tuỳ theo bạn đã trỏ tên miền về `160.250.181.54` hay chưa:

#### Phương án 3A: Chạy ngay bằng địa chỉ IP (`http://160.250.181.54` & `:8080`) — Chưa cần tên miền
- **Storefront (Khách đặt món):** `http://160.250.181.54`
- **Admin Web (Quản trị):** `http://160.250.181.54:8080`

```bash
cat << EOF > /opt/sushi-platform/.env
NODE_ENV=production
GHCR_IMAGE_PREFIX=ghcr.io/hovietthang190704/sushi-platform
IMAGE_TAG=latest

STOREFRONT_DOMAIN=:80
ADMIN_DOMAIN=:8080
CORS_ALLOWED_ORIGINS=http://160.250.181.54,http://160.250.181.54:8080
COOKIE_SECURE=false

POSTGRES_DB=sushi_platform
POSTGRES_USER=sushi_app
POSTGRES_PASSWORD=$(openssl rand -hex 24)

REDIS_PASSWORD=$(openssl rand -hex 24)

RABBITMQ_DEFAULT_USER=sushi_app
RABBITMQ_DEFAULT_PASS=$(openssl rand -hex 24)

JWT_SECRET=$(openssl rand -hex 32)
JWT_REFRESH_SECRET=$(openssl rand -hex 32)
JWT_EXPIRES_IN=15m
JWT_REFRESH_EXPIRES_IN=7d

CLOUDINARY_CLOUD_NAME=your_cloud_name
CLOUDINARY_API_KEY=your_api_key
CLOUDINARY_API_SECRET=your_api_secret

SEED_ADMIN_EMAIL=admin@gmail.com
SEED_ADMIN_PASSWORD=Admin@123.
EOF
chmod 600 /opt/sushi-platform/.env
nano /opt/sushi-platform/.env   # Điền 3 dòng CLOUDINARY_* thật của bạn rồi Ctrl+O, Enter, Ctrl+X
```

#### Phương án 3B: Đã có Tên Miền chính thức (Caddy tự cấp HTTPS Let's Encrypt miễn phí)
1. Vào trang quản lý DNS của tên miền, trỏ 2 bản ghi **A Record** về `160.250.181.54`:
   - `@` (ví dụ `sushi.vn`) → `160.250.181.54`
   - `admin` (ví dụ `admin.sushi.vn`) → `160.250.181.54`
   *(Nếu dùng Cloudflare DNS, để chế độ **DNS Only - đám mây xám** hoặc bật SSL/TLS **Full (Strict)**).*
2. Mở `/opt/sushi-platform/.env` sửa 4 dòng tên miền & bật cookie bảo mật HTTPS:
   ```ini
   STOREFRONT_DOMAIN=sushi.vn
   ADMIN_DOMAIN=admin.sushi.vn
   CORS_ALLOWED_ORIGINS=https://sushi.vn,https://admin.sushi.vn
   COOKIE_SECURE=true
   ```
   Và đóng cổng `8080` không cần thiết nữa: `ufw delete allow 8080/tcp`.

---

## Bước 4: Thiết lập GitHub Secrets & Bấm Deploy 1-Click

### 4.1. Tạo khoá SSH cho GitHub Actions điều khiển VPS
Chạy trên VPS `160.250.181.54`:
```bash
ssh-keygen -t ed25519 -C "github-actions-deploy" -N "" -f ~/.ssh/github_actions_key
cat ~/.ssh/github_actions_key.pub >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys

# Copy toàn bộ nội dung hiển thị dưới đây (từ -----BEGIN đến -----END):
cat ~/.ssh/github_actions_key
```

> **Lưu ý nếu Submodules (`sushi-api`, `sushi-storefront`, `sushi-admin-web`) là Repo Private:**
> Trong `.github/workflows/ci-cd.yml`, để GitHub Actions kéo được các repo con Private của bạn, hãy vào **GitHub → Settings → Developer settings → Personal access tokens (Classic)** tạo 1 token có quyền `repo` (hoặc Fine-grained token có quyền Read `Contents` cho 4 repo), hoặc nếu 4 repo đang để Public thì không cần thêm gì.

### 4.2. Khai báo Secrets trên GitHub
Vào `https://github.com/HoVietThang190704/sushi-platform/settings/secrets/actions` → **New repository secret**:

| Tên Secret | Giá trị cần điền | Bắt buộc? |
| :--- | :--- | :---: |
| `VPS_HOST` | `160.250.181.54` | **Có** |
| `VPS_USER` | `root` | **Có** |
| `VPS_SSH_KEY` | Toàn bộ nội dung lệnh `cat ~/.ssh/github_actions_key` ở trên | **Có** |
| `TELEGRAM_BOT_TOKEN` | Token lấy từ `@BotFather` (nhận tin báo mỗi lần deploy xong/lỗi) | Tuỳ chọn |
| `TELEGRAM_CHAT_ID` | Chat ID Telegram của bạn | Tuỳ chọn |

### 4.3. Kích hoạt Deploy lần đầu tiên
1. Mở tab **Actions** trên repo `sushi-platform` → Chọn **CI/CD - Sushi Platform (VPS + GHCR)**.
2. Bấm **Run workflow** → giữ chọn *Build và Deploy lại toàn bộ cả 3 app* → bấm **Run workflow**.
3. Sau khoảng 3–5 phút, hệ thống trên VPS sẽ tự động:
   - Bật `sushi-postgres`, `sushi-redis`, `sushi-rabbitmq` (khoá kín nội bộ `127.0.0.1`).
   - Chạy toàn bộ Prisma Migrations và khởi tạo tài khoản Super Admin: **`admin@gmail.com`** / **`Admin@123.`**!
   - Kéo và chạy `sushi-api`, `sushi-storefront`, `sushi-admin-web`, `sushi-caddy`.

---

## Bước 5: (Tuỳ chọn) Chuyển dữ liệu hiện có từ Neon về VPS

Nếu trên **Neon** bạn đã có sẵn thực đơn, chi nhánh, đơn hàng và muốn bê nguyên về VPS `160.250.181.54` (dùng **Direct Connection String** của Neon — bỏ chữ `-pooler` trong hostname):

```bash
cd /opt/sushi-platform

# 1. Kéo bản dump từ Neon về VPS
pg_dump "postgresql://<user>:<pass>@ep-xxx.ap-southeast-1.aws.neon.tech/<dbname>?sslmode=require" \
  -Fc --no-owner --no-acl -f /tmp/neon_migration.dump

# 2. Khôi phục vào container sushi-postgres và tự động cấp quyền cho toàn bộ schema
./infrastructure/scripts/restore-db.sh /tmp/neon_migration.dump --force-disconnect

# 3. Đảm bảo tài khoản admin@gmail.com vẫn sẵn sàng sau khi đổ dữ liệu Neon
docker compose --env-file .env -f infrastructure/docker/docker-compose.prod.yml run --rm --no-deps api migrate

rm -f /tmp/neon_migration.dump
```

---

## Bước 6: Nối Google Drive 5TB & Đặt lịch Tự động Backup mỗi 2 tiếng

Chi tiết từng thao tác cấu hình `rclone` với quyền cô lập an toàn `drive.file` đã có sẵn tại [BACKUP_SETUP.md](file:///e:/Workspace/DuAnCaNhan/sushi-platform/infrastructure/scripts/BACKUP_SETUP.md#L48-L115). Tóm tắt nhanh các lệnh trên VPS:

```bash
# 1. Cài rclone và kết nối Google Drive (chọn scope số 3 = drive.file, auto browser = n)
curl https://rclone.org/install.sh | bash
rclone config
rclone mkdir gdrive:SushiPlatform-Backups

# 2. Tạo file cấu hình mã hoá backup & Telegram Alert
cd /opt/sushi-platform/infrastructure/scripts
cp .backup.env.example .backup.env
chmod 600 .backup.env
nano .backup.env   # Điền BACKUP_ENCRYPTION_PASSPHRASE (lưu mật khẩu này vào nơi an toàn!)

# 3. Chạy thử 1 bản backup lên Google Drive ngay lập tức
/opt/sushi-platform/infrastructure/scripts/backup-gdrive.sh
/opt/sushi-platform/infrastructure/scripts/restore-db.sh --list-gdrive

# 4. Cài lịch tự động backup mỗi 2 tiếng vào crontab
(crontab -l 2>/dev/null | grep -v 'backup-gdrive.sh'; echo "5 */2 * * * /opt/sushi-platform/infrastructure/scripts/backup-gdrive.sh >> /var/log/sushi-backup.log 2>&1") | crontab -
crontab -l
```

---

## Bước 7: Sổ tay các lệnh vận hành thường dùng trên VPS

```bash
cd /opt/sushi-platform

# Xem trạng thái sức khoẻ của toàn bộ 7 containers
docker ps

# Xem log trực tiếp của API / Storefront / Admin Web / Caddy
docker logs -f --tail 100 sushi-api
docker logs -f --tail 100 sushi-storefront
docker logs -f --tail 100 sushi-admin-web
docker logs -f --tail 100 sushi-caddy

# Đặt lại mật khẩu của admin@gmail.com về Admin@123. nếu lỡ quên
docker exec sushi-api node prisma/seed-admin.js --reset-password

# Khôi phục nhanh bản backup mới nhất (trên VPS hoặc tự tải từ Google Drive)
./infrastructure/scripts/restore-db.sh --latest --force-disconnect
```
