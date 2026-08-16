---
name: verify-api
description: Chạy một instance API riêng rồi gọi thử endpoint bằng tài khoản demo, để kiểm chứng thay đổi backend mà không đụng vào instance người dùng đang chạy. Dùng khi cần xác nhận một endpoint trả đúng số liệu, đúng mã lỗi, hoặc khi cần tái hiện lỗi client báo.
---

# Kiểm chứng API bằng dữ liệu thật

Đừng báo "đã xong" dựa trên việc build thành công. Backend của app này hầu như lần nào cũng lộ ra một
lỗi khác khi gọi thật với dữ liệu demo.

## 1. Dựng instance riêng ở cổng 5399

Người dùng thường đã chiếm `:5177`. Chạy đè lên là hỏng phiên làm việc của họ.

```bash
cd api
dotnet build src/DDD.HttpApi.Host          # build trước để lỗi biên dịch hiện ngay
ASPNETCORE_ENVIRONMENT=Development nohup dotnet run --project src/DDD.HttpApi.Host \
  --no-build --no-launch-profile --urls http://localhost:5399 > /tmp/api5399.log 2>&1 &
```

Hai tham số bắt buộc, thiếu là hỏng:

- `--no-launch-profile` — không có thì `launchSettings.json` ép về `:5177` → "address already in use".
- `ASPNETCORE_ENVIRONMENT=Development` — không có thì chết ngay lúc khởi động vì thiếu connection string.

Chờ tới khi log có `Now listening`, hoặc `curl` trả về `401` thay vì lỗi kết nối.

## 2. Lấy token

```bash
curl -s -X POST http://localhost:5399/api/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"email":"demo@supperapp.com","password":"Demo@12345"}'
```

Token nằm ở **`data.accessToken`**, không phải `data.token`.

## 3. Gọi thử — viết script Python, đừng viết vòng lặp shell

zsh vấp phải `[:8]`, `$(...)` lồng nhau và dấu ngoặc trong JSON. Một file `.py` dùng `urllib` chạy êm và
in ra bảng dễ đọc hơn nhiều:

```python
import json, urllib.request
API, TOK = 'http://localhost:5399/api', open('tok').read().strip()

def call(method, path, body=None):
    req = urllib.request.Request(API + path, method=method,
        data=json.dumps(body).encode() if body else None,
        headers={'Authorization': 'Bearer ' + TOK, 'Content-Type': 'application/json'})
    try:
        with urllib.request.urlopen(req) as r:
            raw = r.read()
            return json.loads(raw)['data'] if raw else None
    except urllib.error.HTTPError as e:
        return {'_http': e.code}
```

Luôn thử cả ba nhóm, không chỉ nhóm thuận lợi:

1. **Đúng luồng** — số liệu trả ra có khớp với dữ liệu demo không (tự tính tay để đối chiếu).
2. **Biên** — số 0, giá trị rỗng, ngày quá hạn, bản ghi liên quan đã bị xoá.
3. **Sai luồng** — id không tồn tại (mong đợi 404), dữ liệu thiếu (400 kèm thông điệp tiếng Việt),
   id của người khác (403).

## 4. Dọn và tắt

Xoá sạch bản ghi vừa tạo, rồi kiểm lại danh sách để chắc chắn chỉ còn dữ liệu demo gốc. Sau đó:

```bash
lsof -nP -iTCP:5399 -sTCP:LISTEN -t | xargs -r kill
```

Nếu một lệnh giữa chừng bị lỗi, **kiểm tra lại xem nó đã kịp tạo bản ghi chưa** — script hỏng ở dòng 3
vẫn có thể đã tạo xong bản ghi ở dòng 2.

## 5. Báo cáo

Đưa bảng thực tế đã quan sát (input → output), không phải mô tả "đã kiểm tra và hoạt động tốt".
Kèm kết quả `dotnet test`.
