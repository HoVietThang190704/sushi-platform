# Hướng dẫn Chạy PostgreSQL trên VPS & Tự động Backup lên Google Drive (5TB)

Tài liệu này hướng dẫn từng bước triển khai PostgreSQL cho **Sushi Platform** trên Ubuntu/Debian VPS, chuyển dữ liệu hiện có từ **Neon** về VPS, và thiết lập sao lưu tự động mỗi 2 tiếng lên **Google Drive**.

---

## 1. Khởi chạy Hạ tầng Production trên VPS

Trên VPS, vào thư mục dự án (ví dụ `/opt/sushi-platform`):

```bash
# 1. Tạo file .env ở thư mục gốc với mật khẩu mạnh (KHÔNG dùng mật khẩu mặc định)
cp .env.example .env
nano .env
# Cần đặt tối thiểu:
# POSTGRES_PASSWORD=<mat_khau_manh_32_ky_tu>
# RABBITMQ_DEFAULT_PASS=<mat_khau_manh_32_ky_tu>
# REDIS_PASSWORD=<mat_khau_manh_32_ky_tu>

chmod 600 .env
chmod +x infrastructure/docker/init-db-prod/*.sh infrastructure/scripts/*.sh

# 2. Khởi chạy bằng docker-compose.prod.yml (đã khoá cổng 5432, 6379, 5672 vào 127.0.0.1)
docker compose --env-file .env -f infrastructure/docker/docker-compose.prod.yml up -d

# 3. (Nếu dựng DB trắng mới tinh, không kéo từ Neon) Chạy migrate + tạo tài khoản admin@gmail.com
cd apps/api
pnpm db:deploy
cd ../..
```

> **Lưu ý khi dùng Redis có mật khẩu:** Trong `.env` của `apps/api`, cập nhật `REDIS_URL=redis://:<REDIS_PASSWORD>@127.0.0.1:6379`.

---

## 2. Chuyển dữ liệu hiện tại từ Neon về VPS (Làm 1 lần khi chuyển đổi)

Trên VPS, cài `postgresql-client` để kéo dữ liệu từ Neon (nhớ dùng **Direct URL** của Neon, bỏ chữ `-pooler` trong hostname):

```bash
sudo apt update && sudo apt install -y postgresql-client gnupg curl

# 1. Kéo bản dump từ Neon về VPS
pg_dump "postgresql://<user>:<pass>@ep-xxx.ap-southeast-1.aws.neon.tech/<dbname>?sslmode=require" \
  -Fc --no-owner --no-acl -f /tmp/neon_migration.dump

# 2. Dùng luôn script restore-db.sh để đổ vào container sushi-postgres và tự cấp quyền các role
chmod +x infrastructure/scripts/*.sh
./infrastructure/scripts/restore-db.sh /tmp/neon_migration.dump --force-disconnect

# 3. Xoá file tạm sau khi kiểm tra xong
rm -f /tmp/neon_migration.dump
```

---

## 3. Cài đặt `rclone` nối VPS với Google Drive 5TB (An toàn & Không hết hạn 7 ngày)

### Bước 3.1: Cài `rclone` trên VPS **và** trên máy Windows cá nhân
- **Trên VPS (Ubuntu/Debian):**
  ```bash
  sudo -v ; curl https://rclone.org/install.sh | sudo bash
  ```
- **Trên máy Windows cá nhân** (để mở trình duyệt uỷ quyền Google 1 lần duy nhất):
  ```powershell
  winget install Rclone.Rclone
  ```

### Bước 3.2: Cấu hình `rclone config` trên VPS
Chạy lệnh sau trên VPS:
```bash
rclone config
```
Trả lời lần lượt các câu hỏi như sau:
1. `n` (New remote)
2. `name>` nhập **`gdrive`** (khớp với `RCLONE_REMOTE="gdrive:SushiPlatform-Backups"`)
3. `Storage>` gõ **`drive`** (Google Drive)
4. `client_id>` bấm **Enter** bỏ trống (dùng app đã xác minh của rclone để **không bị hết hạn token sau 7 ngày**; hoặc nhập Client ID riêng nếu bạn đã bấm *Publish App* trên Google Cloud)
5. `client_secret>` bấm **Enter** bỏ trống
6. `scope>` nhập **`3`** (**`drive.file`** — CỰC QUAN TRỌNG: VPS chỉ nhìn thấy đúng thư mục backup do chính nó tạo ra, không thể đụng tới 5TB dữ liệu cá nhân khác của bạn!)
7. `service_account_file>` bấm **Enter** bỏ trống
8. `Edit advanced config?` nhập **`n`**
9. `Use web browser to automatically authenticate rclone with remote?` nhập **`n`** (vì VPS không có trình duyệt)
10. Màn hình VPS sẽ hiện 1 câu lệnh dạng `rclone authorize "drive" "eyJ..."`. **Copy câu lệnh đó dán vào PowerShell trên máy Windows của bạn** -> Trình duyệt bật lên đăng nhập tài khoản Google 5TB -> Copy đoạn mã kết quả từ PowerShell dán ngược lại vào VPS.
11. `Configure this as a Shared Drive (Team Drive)?` nhập **`n`** (hoặc `y` nếu bạn muốn lưu vào bộ nhớ dùng chung Workspace)
12. `y` (Yes this is OK) -> `q` (Quit).

Kiểm tra thử kết nối ngay trên VPS:
```bash
rclone mkdir gdrive:SushiPlatform-Backups
rclone lsd gdrive:
```
Nếu thấy thư mục `SushiPlatform-Backups` xuất hiện trên Google Drive của bạn là thành công!

---

## 4. Cấu hình biến môi trường Backup & Chạy thử

```bash
cd /opt/sushi-platform/infrastructure/scripts
cp .backup.env.example .backup.env
chmod 600 .backup.env
nano .backup.env
```

Các thông số nên điền trong `.backup.env`:
- `BACKUP_ENCRYPTION_PASSPHRASE="mot-mat-khau-giai-ma-dai-va-an-toan"` *(Hãy lưu mật khẩu này vào Bitwarden/1Password! Nếu quên sẽ không giải mã được file `.dump.gpg` trên Drive).*
- *(Tuỳ chọn)* Tạo bot qua `@BotFather` trên Telegram, điền `TELEGRAM_BOT_TOKEN` và `TELEGRAM_CHAT_ID` để nhận báo động tức thì nếu backup lỗi.

**Chạy thử bằng tay lần đầu:**
```bash
/opt/sushi-platform/infrastructure/scripts/backup-gdrive.sh
```
Kiểm tra danh sách file đã lên Google Drive:
```bash
/opt/sushi-platform/infrastructure/scripts/restore-db.sh --list-gdrive
```

---

## 5. Đặt lịch chạy tự động mỗi 2 tiếng bằng `crontab`

Mở trình lập lịch trên VPS:
```bash
crontab -e
```
Thêm dòng sau vào cuối file (chạy vào phút thứ 5 của mỗi 2 giờ: 00:05, 02:05, 04:05...):
```cron
5 */2 * * * /opt/sushi-platform/infrastructure/scripts/backup-gdrive.sh >> /var/log/sushi-backup.log 2>&1
```

Vậy là hệ thống sẽ tự động:
- Giữ **5 ngày** gần nhất trên ổ cứng VPS (`/opt/sushi-platform/backups/rolling`) để khôi phục siêu tốc.
- Giữ **60 ngày** lịch sử chi tiết (12 bản/ngày) trong `SushiPlatform-Backups/rolling/` trên Google Drive.
- Giữ **2 năm (730 ngày)** các bản chụp đầu tháng trong `SushiPlatform-Backups/monthly/` trên Google Drive.

---

## 6. Cách khôi phục dữ liệu (Restore) khi có sự cố

```bash
# Cách 1: Khôi phục ngay bản mới nhất (tự tìm trên VPS, nếu không có sẽ tự tải từ Google Drive)
./infrastructure/scripts/restore-db.sh --latest --force-disconnect

# Cách 2: Xem danh sách trên Google Drive rồi chọn 1 thời điểm cụ thể trong quá khứ
./infrastructure/scripts/restore-db.sh --list-gdrive
./infrastructure/scripts/restore-db.sh --from-gdrive sushi_platform_20261201_140500.dump.gpg --force-disconnect

# Cách 3: Chỉ khôi phục riêng 1 schema (ví dụ lỡ xoá nhầm bảng trong catalog, giữ nguyên đơn hàng ordering)
./infrastructure/scripts/restore-db.sh --latest --schema catalog
```
