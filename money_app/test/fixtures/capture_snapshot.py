"""Chụp lại api_snapshot.json từ API thật.

Chạy khi quy tắc tính tiền đổi ở một trong hai bên:

    cd api
    dotnet run --project src/DDD.DbMigrator -- demo                 # dựng lại dữ liệu demo
    ASPNETCORE_ENVIRONMENT=Development dotnet run \
        --project src/DDD.HttpApi.Host --no-launch-profile --urls http://localhost:5399

    python3 money_app/test/fixtures/capture_snapshot.py
    cd money_app && flutter test test/finance_parity_test.dart
"""

import json, urllib.request, urllib.parse

API = 'http://localhost:5399/api'

def login():
    req = urllib.request.Request(API + '/auth/login', method='POST',
        # deviceId cố định: đăng nhập của khách hàng bắt buộc có thông tin thiết bị, và
        # dùng lại đúng một id thì script không ăn dần hạn mức thiết bị của tài khoản demo.
        data=json.dumps({
            'email': 'demo@supperapp.com',
            'password': 'Demo@12345',
            'device': {
                'deviceId': 'parity-snapshot-script',
                'deviceName': 'Script chụp fixture',
                'platform': 'linux',
            },
        }).encode(),
        headers={'Content-Type': 'application/json'})
    with urllib.request.urlopen(req) as r:
        return json.load(r)['data']['accessToken']

TOK = login()

def get(path, **params):
    q = {k: v for k, v in params.items() if v is not None}
    url = API + path + ('?' + urllib.parse.urlencode(q) if q else '')
    req = urllib.request.Request(url, headers={'Authorization': 'Bearer ' + TOK})
    with urllib.request.urlopen(req) as r:
        return json.load(r)['data']

wallets = get('/wallets')
txns = get('/transactions', page=1, pageSize=500)
budgets = get('/budgets')
categories = get('/categories')
overview = get('/transactions/overview')

# Không có endpoint /goals riêng: một ví tiết kiệm có targetAmount CHÍNH LÀ một mục
# tiêu, xem WalletService.MapWalletToDto bên api/.
goals = [w for w in wallets if w.get('targetAmount') is not None]

# Tổng theo nhiều kỳ, cả gộp lẫn từng ví.
periods = {
    'all_time':   (None, None),
    'thang_8':    ('2026-08-01T00:00:00Z', '2026-08-31T23:59:59Z'),
    'thang_7':    ('2026-07-01T00:00:00Z', '2026-07-31T23:59:59Z'),
    'tuong_lai':  ('2026-08-16T00:00:00Z', None),
}

totals = {}
for name, (s, e) in periods.items():
    totals[f'{name}|all'] = get('/transactions/totals', startDate=s, endDate=e)
    for w in wallets:
        totals[f'{name}|{w["id"]}'] = get('/transactions/totals', walletId=w['id'], startDate=s, endDate=e)

from datetime import datetime, timezone
fixture = {
    '_comment': 'Chụp từ API thật với tài khoản demo. Dùng để đối chiếu bản tính phía client.',
    '_capturedAt': datetime.now(timezone.utc).replace(microsecond=0).isoformat().replace('+00:00', 'Z'),
    '_capturedAtNote': 'spentAmount của ngân sách phụ thuộc thời điểm chụp (giao dịch tương lai chưa tính), nên bản tính client phải dùng đúng mốc này.',
    'wallets': wallets,
    'transactions': txns,
    'budgets': budgets,
    'categories': categories,
    'overview': overview,
    'totals': totals,
}

import os
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'api_snapshot.json')
with open(out, 'w', encoding='utf-8') as f:
    json.dump(fixture, f, ensure_ascii=False, indent=2)

print('ví:', len(wallets), '| giao dịch:', len(txns), '| ngân sách:', len(budgets), '| mục tiêu:', len(goals), '| bộ tổng:', len(totals))
