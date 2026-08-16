using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using DDD.Application.Contracts.Sync;
using DDD.Application.Sync;

namespace DDD.HttpApi.Host.Controllers;

/// <summary>
/// Đồng bộ delta cho thiết bị.
/// </summary>
[ApiController]
[Route("api/sync")]
[Authorize]
public class SyncController : ControllerBase
{
    private readonly ISyncService _syncService;

    public SyncController(ISyncService syncService)
    {
        _syncService = syncService;
    }

    /// <summary>
    /// Thay đổi kể từ <paramref name="since"/>.
    /// </summary>
    /// <param name="since">
    /// Mốc client nhận được ở lần đồng bộ trước (<c>serverTime</c>). Bỏ trống = lấy toàn
    /// bộ, dùng cho thiết bị mới cài.
    /// </param>
    [HttpGet("changes")]
    public async Task<ActionResult<SyncChangesDto>> GetChanges([FromQuery] DateTime? since)
    {
        return Ok(await _syncService.GetChangesAsync(since));
    }
}
