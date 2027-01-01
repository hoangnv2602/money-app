using DDD.AdminUsers;
using DDD.Authorization;
using DDD.Common;
using DDD.Permissions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace DDD.Transactions;

/// <summary>
/// Transactions — dữ liệu riêng của customer. Admin view-only (cần <c>transactions.view</c>);
/// customer CRUD của mình qua ResourceGuard.
/// </summary>
[ApiController]
[Route("api/transactions")]
[Authorize]
public class TransactionController : ControllerBase
{
    private readonly ITransactionService _transactionService;

    public TransactionController(ITransactionService transactionService)
    {
        _transactionService = transactionService;
    }

    /// <summary>Danh sách giao dịch trong một ví ("Sổ giao dịch"), mới nhất trước.</summary>
    [HttpGet("wallet/{walletId:guid}")]
    [RequirePermission(PermissionDefinitions.Transactions.View)]
    [AllowCustomer]
    public async Task<ActionResult<PagedResult<TransactionDto>>> GetByWalletId(
        Guid walletId,
        [FromQuery] DateTime? startDate,
        [FromQuery] DateTime? endDate,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 50)
    {
        var transactions = startDate.HasValue && endDate.HasValue
            ? await _transactionService.GetByDateRangeAsync(walletId, startDate.Value, endDate.Value, page, pageSize)
            : await _transactionService.GetByWalletIdAsync(walletId, page, pageSize);

        return Ok(transactions);
    }

    /// <summary>
    /// Sổ giao dịch của chính mình. Bỏ trống walletId để xem gộp mọi ví.
    /// </summary>
    [HttpGet]
    public async Task<ActionResult<PagedResult<TransactionDto>>> GetMine(
        [FromQuery] Guid? walletId,
        [FromQuery] DateTime? startDate,
        [FromQuery] DateTime? endDate,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 50)
    {
        return Ok(await _transactionService.GetMineAsync(walletId, startDate, endDate, page, pageSize));
    }

    /// <summary>
    /// Tổng thu/chi của phạm vi đang xem ở sổ giao dịch. Bỏ trống ngày = toàn bộ lịch sử.
    /// </summary>
    [HttpGet("totals")]
    public async Task<ActionResult<TransactionTotalsDto>> GetTotals(
        [FromQuery] Guid? walletId,
        [FromQuery] DateTime? startDate,
        [FromQuery] DateTime? endDate)
    {
        return Ok(await _transactionService.GetTotalsAsync(walletId, startDate, endDate));
    }

    /// <summary>
    /// Số liệu cho màn hình tổng quan: tổng thu/chi tháng, danh mục chi nhiều nhất và
    /// giao dịch gần đây — gộp mọi ví, trả trong một lần gọi.
    /// Bỏ trống month/year thì lấy tháng hiện tại.
    /// </summary>
    [HttpGet("overview")]
    public async Task<ActionResult<TransactionOverviewDto>> GetOverview(
        [FromQuery] int? month,
        [FromQuery] int? year,
        [FromQuery] Guid? walletId,
        [FromQuery] int monthStartDay = 1) =>
        Ok(await _transactionService.GetOverviewAsync(month, year, walletId, monthStartDay));

    /// <summary>Mọi giao dịch trong phạm vi, không phân trang: client tự dựng file và dò khoản trùng.</summary>
    [HttpGet("export")]
    public async Task<ActionResult<List<TransactionDto>>> Export(
        [FromQuery] Guid? walletId,
        [FromQuery] DateTime? startDate,
        [FromQuery] DateTime? endDate) =>
        Ok(await _transactionService.ExportAsync(walletId, startDate, endDate));

    /// <summary>Ghi nhiều giao dịch đọc từ file trong một lần, trả về số khoản vừa ghi.</summary>
    [HttpPost("import")]
    public async Task<ActionResult<int>> Import([FromBody] List<CreateTransactionRequest> requests) =>
        Ok(await _transactionService.ImportAsync(requests));

    [HttpPost("import/undo")]
    public async Task<ActionResult<int>> UndoImport([FromBody] List<Guid> ids) =>
        Ok(await _transactionService.UndoImportAsync(ids));

    /// <summary>Tìm trong toàn bộ lịch sử theo nhiều điều kiện.</summary>
    [HttpGet("search")]
    public async Task<ActionResult<PagedResult<TransactionDto>>> Search(
        [FromQuery] SearchTransactionsRequest request,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 50) =>
        Ok(await _transactionService.SearchAsync(request, page, pageSize));

    [HttpGet("search/totals")]
    public async Task<ActionResult<TransactionSearchTotalsDto>> GetSearchTotals(
        [FromQuery] SearchTransactionsRequest request) =>
        Ok(await _transactionService.GetSearchTotalsAsync(request));

    [HttpGet("calendar")]
    public async Task<ActionResult<TransactionCalendarDto>> GetCalendar(
        [FromQuery] int month, [FromQuery] int year, [FromQuery] Guid? walletId) =>
        Ok(await _transactionService.GetCalendarAsync(month, year, walletId));

    [HttpGet("report")]
    public async Task<ActionResult<ReportDto>> GetReport([FromQuery] ReportRequest request) =>
        Ok(await _transactionService.GetReportAsync(request));

    /// <summary>Lặp lại tham số dates cho từng mốc: dates=2026-12-01&amp;dates=2027-01-01.</summary>
    [HttpGet("cash-flow")]
    public async Task<ActionResult<CashFlowDto>> GetCashFlow([FromQuery] CashFlowRequest request) =>
        Ok(await _transactionService.GetCashFlowAsync(request));

    [HttpGet("debts")]
    public async Task<ActionResult<DebtBookDto>> GetDebtBook() => Ok(await _transactionService.GetDebtBookAsync());

    /// <summary>Các khoản với một người; bỏ trống tên để lấy những khoản chưa ghi tên.</summary>
    [HttpGet("debts/items")]
    public async Task<ActionResult<List<TransactionDto>>> GetDebtTransactions(
        [FromQuery] string? name, [FromQuery] string? currency) =>
        Ok(await _transactionService.GetDebtTransactionsAsync(name, currency));

    /// <summary>Đổi tên một người trong sổ nợ; trùng tên người khác là gộp hai người.</summary>
    [HttpPut("debts/person")]
    public async Task<ActionResult<int>> RenameDebtPerson([FromBody] RenameDebtPersonRequest request) =>
        Ok(await _transactionService.RenameDebtPersonAsync(request));

    [HttpGet("{id:guid}")]
    [RequirePermission(PermissionDefinitions.Transactions.View)]
    [AllowCustomer]
    public async Task<ActionResult<TransactionDto>> GetById(Guid id)
    {
        var transaction = await _transactionService.GetByIdAsync(id);
        if (transaction == null) return NotFound();
        return Ok(transaction);
    }

    // Create/Update/Delete — service tự check ownership qua ResourceGuard
    [HttpPost]
    public async Task<ActionResult<TransactionDto>> Create([FromBody] CreateTransactionRequest request)
    {
        var transaction = await _transactionService.CreateAsync(request);
        return CreatedAtAction(nameof(GetById), new { id = transaction.Id }, transaction);
    }

    /// <summary>
    /// Chuyển tiền giữa hai ví. Ghi hai vế đối ứng và loại khỏi thống kê thu/chi —
    /// đừng dùng hai lệnh tạo giao dịch thường để thay thế.
    /// </summary>
    [HttpPost("transfer")]
    public async Task<ActionResult<TransferDto>> CreateTransfer([FromBody] CreateTransferRequest request)
    {
        var transfer = await _transactionService.CreateTransferAsync(request);
        return Ok(transfer);
    }

    [HttpPut("{id:guid}")]
    public async Task<ActionResult<TransactionDto>> Update(Guid id, [FromBody] UpdateTransactionRequest request)
    {
        var transaction = await _transactionService.UpdateAsync(id, request);
        return Ok(transaction);
    }

    [HttpDelete("{id:guid}")]
    public async Task<IActionResult> Delete(Guid id)
    {
        await _transactionService.DeleteAsync(id);
        return NoContent();
    }
}
