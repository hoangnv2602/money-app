# Database Analysis - Supper App (Expense Management)

## 1. Cấu trúc hiện tại đúng chưa?

### ✅ Đúng (Entity chính)
```
Customer
├── Wallet (Ví: tiền mặt, ngân hàng, ví điện tử)
├── Book (Sổ: ledger để phân loại chi tiêu)
│   └── BookTransaction (Giao dịch trong sổ)
├── Budget (Ngân sách tháng)
└── SubscriptionPlan (Gói subscription)
```

### ❌ Vấn đề: 2 bảng giao dịch song song

**Hiện tại có:**
- `WalletTransaction` - giao dịch ví (thu/chi tiền thật)
- `BookTransaction` - giao dịch sổ (kế toán)

**Vấn đề:**
1. **Data duplication** - Mỗi giao dịch phải nhập 2 lần (vào wallet + vào book)
2. **Sync complexity** - Cần đồng bộ giữa 2 bảng
3. **Confusion** - Khi lấy báo cáo phải query cả 2 bảng

## 2. Nên gộp WalletTransaction và BookTransaction không?

### ❌ KHÔNG nên gộp - Vì lý do này:

**Cách hoạt động hiện tại:**
```
Khi bạn chi tiêu 500k:
├── Wallet: -500k (trừ tiền thật trong ví)
└── Book: Ghi nhận "Ăn uống - 500k" (phân loại)
```

**Tại sao tách ra là ĐÚNG:**
- `Wallet` = quản lý **tiền thật** (balance)
- `Book` = quản lý **phân loại** chi tiêu (category, tags, budget)
- Tách ra giúp: báo cáo tiền mặt vs báo cáo theo danh mục là 2 thứ khác nhau

### ✅ NÊN cải thiện:

**Thay vì 2 bảng transaction, nên dùng CHỈ `BookTransaction`:**

```csharp
// BookTransaction - bảng CHÍNH duy nhất
public class BookTransaction
{
    public Guid Id { get; set; }
    public Guid BookId { get; set; }
    public Guid? WalletId { get; set; }        // NULL = không dùng ví (tiền mặt)
    public Guid CategoryId { get; set; }
    public decimal Amount { get; set; }
    public int TransactionType { get; set; }  // 1=Income, 2=Expense
    // ... các trường khác
}
```

**Lý do:**
- `WalletTransaction` chỉ cần cho việc tracking balance
- Balance có thể tính SUM() từ BookTransaction theo wallet
- Không cần lưu trữ 2 bảng riêng biệt

**XÓA:** `WalletTransaction` table

## 3. Các bảng cần thêm

### A. RecurringTransaction (Giao dịch định kỳ)

```csharp
public class RecurringRule
{
    public Guid Id { get; set; }
    public Guid CustomerId { get; set; }
    public Guid CategoryId { get; set; }
    public Guid? WalletId { get; set; }
    public decimal Amount { get; set; }
    public string Description { get; set; }
    public int Frequency { get; set; }  // 1=Daily, 7=Weekly, 30=Monthly, 365=Yearly
    public DateTime NextRunDate { get; set; }
    public DateTime? EndDate { get; set; }
    public bool IsActive { get; set; }
    public DateTime CreatedAt { get; set; }
}
```

**Tại sao cần:**
- `BookTransaction.IsRecurring` chỉ đánh dấu, không có rule riêng
- Cần bảng để quản lý recurring transactions sinh ra tự động

### B. Goal (Mục tiêu tiết kiệm)

```csharp
public class Goal
{
    public Guid Id { get; set; }
    public Guid CustomerId { get; set; }
    public Guid? WalletId { get; set; }           // Ví gắn với mục tiêu
    public string Name { get; set; }               // "Mua xe 2024"
    public decimal TargetAmount { get; set; }
    public decimal CurrentAmount { get; set; }     // Tính từ Wallet.Balance
    public DateTime? TargetDate { get; set; }
    public int Status { get; set; }                // 1=InProgress, 2=Completed, 3=Expired
    public DateTime CreatedAt { get; set; }
}
```

### C. Notification/Reminder

```csharp
public class Reminder
{
    public Guid Id { get; set; }
    public Guid CustomerId { get; set; }
    public string Title { get; set; }
    public string Message { get; set; }
    public int ReminderType { get; set; }         // 1=Budget, 2=Bill, 3=Goal
    public Guid? RelatedId { get; set; }           // BudgetId, GoalId, etc.
    public DateTime RemindAt { get; set; }
    public bool IsSent { get; set; }
}
```

### D. Asset (Tài sản) - Optional

```csharp
public class Asset
{
    public Guid Id { get; set; }
    public Guid CustomerId { get; set; }
    public string Name { get; set; }
    public decimal Value { get; set; }
    public int AssetType { get; set; }            // 1=RealEstate, 2=Vehicle, 3=Other
    public DateTime PurchaseDate { get; set; }
    public decimal? DepreciationRate { get; set; }
}
```

## 4. Mối quan hệ Entities (Hoàn chỉnh)

```
┌─────────────────────────────────────────────────────────────────┐
│                          CUSTOMER                                │
│  id, email, fullName, phoneNumber, isActive, createdAt          │
└────────────────────────┬────────────────────────────────────────┘
                         │
      ┌──────────────────┼──────────────────┬──────────────────┐
      │                  │                  │                  │
      ▼                  ▼                  ▼                  ▼
┌─────────┐        ┌─────────┐        ┌────────────┐     ┌─────────────┐
│  WALLET │        │  BOOK   │        │   BUDGET   │     │ SUBSCRIPTION│
│         │        │         │        │            │     │             │
│ ví tiền │        │ sổ kế   │        │ ngân sách  │     │ gói premium │
│ thật    │        │ toán    │        │ tháng      │     │             │
└────┬────┘        └───┬─────┘        └─────┬──────┘     └──────┬──────┘
     │                │                    │                   │
     │                │                    │                   │
     │                │                    │                   │
     │         ┌──────┴──────┐            │                   │
     │         │             │            │                   │
     │         ▼             ▼            │                   │
     │  ┌──────────────────────────┐     │                   │
     │  │    BOOKTRANSACTION        │     │                   │
     │  │  (Giao dịch CHÍNH)       │     │                   │
     │  │                          │     │                   │
     │  │  - bookId (required)     │     │                   │
     │  │  - walletId (optional)    │     │                   │
     │  │  - categoryId (required)  │     │                   │
     │  │  - amount, type, date    │     │                   │
     │  │  - isRecurring, recurringGroupId│                 │
     │  └──────────────────────────┘     │                   │
     │                                    │                   │
     │                                    │                   │
     │         ┌──────────────────────────┴───────────────┐    │
     │         │                                      │        │
     ▼         ▼                                      ▼        ▼
┌─────────┐   ┌─────────────────────┐         ┌─────────────────────┐
│ WALLET  │   │      CATEGORY       │         │  SUBSCRIPTION_PLAN  │
│ TYPE    │   │                     │         │                     │
│         │   │  - categoryGroupId  │         │  - price            │
│ 1=Cash  │   │  - transactionType   │         │  - durationDays     │
│ 2=Bank  │   │    (1=Income        │         │  - features[]        │
│ 3=E-wallet│ │     2=Expense       │         │                     │
│ 4=Saving│   │     3=Debt)         │         └─────────────────────┘
└─────────┘   └─────────────────────┘
                    ▲
                    │
                    │ N
                    │
          ┌─────────────────┐
          │  CATEGORY_GROUP │
          │                 │
          │ nhóm danh mục   │
          │ (thu/chi/nợ)    │
          └─────────────────┘


RECURRING RULES (bảng MỚI):
┌─────────────────────┐       ┌─────────────────────┐
│   RECURRING_RULE    │       │        GOAL         │
│                     │       │                     │
│ - customerId        │       │ - customerId       │
│ - categoryId        │       │ - walletId (gắn ví)│
│ - walletId          │       │ - targetAmount      │
│ - frequency         │       │ - targetDate       │
│ - nextRunDate       │       └─────────────────────┘
└─────────────────────┘
```

## Tổng kết

| Task | Kết luận |
|------|----------|
| **1. Cấu trúc đúng?** | 🟡 Cần cải thiện - bỏ WalletTransaction |
| **2. Gộp transaction?** | ✅ Nên gộp - chỉ dùng BookTransaction làm bảng chính |
| **3. Thêm bảng?** | ✅ Cần thêm: RecurringRule, Goal, Reminder |
| **4. Mối quan hệ?** | ✅ Như sơ đồ trên |