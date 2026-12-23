# Hướng dẫn dùng thử Nginx + Certbot trên VPS (thay Caddy tạm thời)

Cấu hình này dùng `infrastructure/docker/docker-compose.nginx.yml` và `infrastructure/docker/nginx/entrypoint.sh` để chạy **Nginx + Certbot** trên cùng mạng `sushi_network`, tách biệt hoàn toàn với `Caddy` để bạn có thể **chuyển qua lại an toàn trong vài giây**.

---

## 1. Kiến trúc hoạt động

- **Lần đầu khởi động (chưa có SSL cert):** `sushi-nginx` tự chạy ở chế độ HTTP để mở đường dẫn `/.well-known/acme-challenge/` cho Certbot xác thực tên miền (không bị crash-loop).
- **Sau khi xin xong cert:** `sushi-nginx` chuyển sang HTTPS (`HTTP/2`, redirect `80 -> 443`), bật Security Headers, WebSocket (`/socket.io/`), upload tối đa `20MB` và tự reload mỗi 6 giờ.
- **Gia hạn tự động:** `sushi-certbot` chạy ngầm kiểm tra gia hạn mỗi 12 giờ.

---

## 2. Các bước chạy thử trên VPS

SSH vào VPS và chạy lần lượt tại `/opt/sushi-platform`:

### Bước 1: Kéo code mới nhất
```bash
cd /opt/sushi-platform
git pull
```

### Bước 2: Tắt tạm `sushi-caddy` để nhường cổng 80 / 443
```bash
docker compose --env-file .env -f infrastructure/docker/docker-compose.prod.yml stop caddy
```

### Bước 3: Bật `sushi-nginx` và `sushi-certbot`
```bash
docker compose --env-file .env -f infrastructure/docker/docker-compose.nginx.yml up -d
```

### Bước 4: Xin chứng chỉ SSL lần đầu từ Let's Encrypt
*(Thay `your-email@example.com` bằng email của bạn để nhận thông báo từ Let's Encrypt)*:
```bash
docker compose --env-file .env -f infrastructure/docker/docker-compose.nginx.yml run --rm --entrypoint certbot certbot certonly \
  --webroot -w /var/www/certbot \
  --email your-email@example.com --agree-tos --no-eff-email \
  -d hanbi.vn -d admin.hanbi.vn
```

### Bước 5: Restart `sushi-nginx` để nạp chứng chỉ HTTPS vừa xin
```bash
docker compose --env-file .env -f infrastructure/docker/docker-compose.nginx.yml restart nginx
```

---

## 3. Kiểm tra hoạt động

```bash
docker logs --tail 30 sushi-nginx
curl -I https://hanbi.vn
curl -I https://admin.hanbi.vn
```

---

## 4. Cách quay lại Caddy (nếu muốn)

Chỉ cần tắt stack Nginx và bật lại `caddy`:
```bash
docker compose --env-file .env -f infrastructure/docker/docker-compose.nginx.yml down
docker compose --env-file .env -f infrastructure/docker/docker-compose.prod.yml up -d caddy
```
