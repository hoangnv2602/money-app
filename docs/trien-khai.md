# Đưa server lên mạng

Mọi thứ nằm trong `deploy/`: database, API, web, trang quản trị, và Caddy tự lo HTTPS.

## Cần có

- Một máy chủ Linux có Docker, RAM 4 GB trở lên (build web tốn bộ nhớ), chỉ mở cổng 22, 80 và 443.
- Ba tên miền cùng trỏ về máy đó, ví dụ `example.com`, `api.example.com`, `admin.example.com`.
- Tài khoản gửi email (SMTP) đã xác thực tên miền. Thiếu thì không ai đăng ký được, vì mã xác minh gửi qua email.

## Chạy lần đầu

```bash
git clone <repo> chigon && cd chigon/deploy
cp .env.example .env && chmod 600 .env     # rồi điền, chỗ nào tự sinh thì file ghi sẵn lệnh
docker compose up -d --build
docker compose run --rm migrate admin ban@congty.com   # tạo quản trị viên, mật khẩu nhập từ bàn phím
curl https://api.example.com/health
```

API không lên thì xem `docker compose logs api`: thiếu cấu hình nào nó ghi rõ tên biến.

## Cập nhật bản mới

```bash
./backup.sh ~/backup && git pull && docker compose up -d --build
```

Database được cập nhật trước, hỏng thì API mới không chạy. Đổi biến của web trong `.env` (tên miền, tên công ty, Firebase) cũng phải chạy lại
với `--build`, vì chúng được ghi cứng lúc build.

## Sao lưu và khôi phục

Đặt lịch mỗi đêm bằng `crontab -e`, rồi chép thư mục đó sang **máy khác**: máy chủ hỏng thì bản sao lưu nằm cùng máy cũng mất.

```
0 3 * * * /đường/dẫn/chigon/deploy/backup.sh /đường/dẫn/backup
```

Khôi phục, lệnh này **ghi đè dữ liệu đang có**:

```bash
docker compose stop api
docker compose exec -T db pg_restore -U supperapp --clean --if-exists --no-owner -d supperapp < db-....dump
docker compose start api
docker compose exec -T api tar -C /photos -xf - < photos-....tar
```

## Cần nhớ

- Chỉ chạy một bản API. Chạy nhiều bản thì cần Redis cho thông báo, chung ổ ảnh, và bộ đếm chặn dò mật khẩu (`FailedLoginLimiter`) đếm riêng từng bản.
- Đặt thêm một lớp như Cloudflare phía trước thì phải cấu hình `trusted_proxies` trong Caddyfile, không thì mọi khách trông như một địa chỉ và
  bị chặn đăng nhập chung.
- Đổi `JWT_SECRET` là mọi người bị đăng xuất.
