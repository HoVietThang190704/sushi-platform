# Hướng dẫn vận hành Reverse Proxy (Caddy) trên VPS

Hệ thống **Sushi Platform** sử dụng **Caddy 2 (`sushi-caddy`)** làm reverse proxy và tự động cấp/gia hạn chứng chỉ HTTPS (Let's Encrypt) cho cả 2 tên miền:
- Storefront: `https://hanbi.vn` (`STOREFRONT_DOMAIN` -> `storefront:3006`)
- Admin & Shipper: `https://admin.hanbi.vn` (`ADMIN_DOMAIN` -> `admin-web:3005`)
- API & WebSocket realtime (`/api/*`, `/socket.io/*`): chuyển tiếp tới `api:3000` (API Gateway đã tích hợp sẵn Rate Limiting bằng Redis).

> **Lưu ý:** Không cần cài thêm **Nginx** trên VPS vì Caddy đã đảm nhiệm toàn bộ chức năng reverse proxy, HTTPS tự động và WebSocket. Cài thêm Nginx sẽ gây xung đột cổng `80`/`443`.

---

## 1. Các file cấu hình liên quan

- `infrastructure/docker/Caddyfile`: Định tuyến domain, nén `zstd`/`gzip` và các **Security Headers** (`Strict-Transport-Security`, `X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`, `Permissions-Policy`, ẩn header `Server`).
- `infrastructure/docker/docker-compose.prod.yml`: Khai báo service `caddy` (`caddy:2-alpine`), mở cổng `80`, `443`, `443/udp` và mount `./Caddyfile:/etc/caddy/Caddyfile:ro`.

---

## 2. Áp dụng thay đổi `Caddyfile` lên VPS (Zero-downtime)

Sau khi commit & push thay đổi từ máy local lên GitHub, SSH vào VPS tại `/opt/sushi-platform` và thực hiện theo thứ tự:

### Bước 1: Kéo code mới nhất
```bash
cd /opt/sushi-platform
git pull
```

### Bước 2: Kiểm tra cú pháp `Caddyfile` trước khi reload
```bash
docker exec sushi-caddy caddy validate --config /etc/caddy/Caddyfile
```
Nếu hợp lệ, kết quả sẽ báo `Valid configuration`.

### Bước 3: Reload Caddy (không làm gián đoạn HTTPS hiện tại)
```bash
docker exec sushi-caddy caddy reload --config /etc/caddy/Caddyfile
```
*(Nếu bạn vừa sửa biến môi trường trong `.env` như `STOREFRONT_DOMAIN` / `ADMIN_DOMAIN`, hãy recreate container thay vì chỉ reload):*
```bash
docker compose --env-file .env -f infrastructure/docker/docker-compose.prod.yml up -d --force-recreate caddy
```

---

## 3. Kiểm tra sau khi cập nhật

### Kiểm tra Security Headers và HTTPS
```bash
curl -I https://hanbi.vn
curl -I https://admin.hanbi.vn
```
Trong kết quả trả về cần thấy các header bảo mật như:
- `strict-transport-security: max-age=31536000`
- `x-content-type-options: nosniff`
- `x-frame-options: SAMEORIGIN`
- `referrer-policy: strict-origin-when-cross-origin`

### Xem log Caddy khi cần debug SSL hoặc routing
```bash
docker logs -f --tail 50 sushi-caddy
```

---

## 4. Lưu ý khi dùng thêm Cloudflare

- Nếu bật proxy (mây cam) của **Cloudflare** trước `hanbi.vn` / `admin.hanbi.vn` để chống DDoS và cache ảnh tĩnh:
  - Chế độ SSL/TLS trên Cloudflare phải đặt là **Full (strict)** để tương thích với chứng chỉ Let's Encrypt của Caddy.
  - Không cần tắt security headers trong `Caddyfile`.
