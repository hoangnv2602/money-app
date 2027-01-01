using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace DDD.Assistant;

[ApiController]
[Route("api/assistant")]
[Authorize]
public class AssistantController : ControllerBase
{
    /// <summary>Rộng hơn giới hạn thật để service còn trả được câu báo lỗi của nó.</summary>
    private const int ReceiptLimit = 10 * 1024 * 1024;

    private readonly IAssistantService _assistant;

    public AssistantController(IAssistantService assistant)
    {
        _assistant = assistant;
    }

    [HttpGet("status")]
    public async Task<ActionResult<AssistantStatusDto>> GetStatus() => Ok(await _assistant.GetStatusAsync());

    [HttpPut("consent")]
    public async Task<ActionResult<AssistantStatusDto>> SetConsent([FromBody] AiConsentRequest request) =>
        Ok(await _assistant.SetConsentAsync(request.Accepted));

    /// <summary>Nội dung ảnh đi thẳng trong body. Ảnh không được lưu lại.</summary>
    [HttpPost("receipt")]
    [RequestSizeLimit(ReceiptLimit)]
    public async Task<ActionResult<ReceiptDto>> ReadReceipt(CancellationToken cancellationToken)
    {
        using var buffer = new MemoryStream();
        await Request.Body.CopyToAsync(buffer, cancellationToken);
        return Ok(await _assistant.ReadReceiptAsync(buffer.ToArray(), cancellationToken));
    }

    [HttpPost("ask")]
    public async Task<ActionResult<AnswerDto>> Ask([FromBody] AskRequest request, CancellationToken cancellationToken) =>
        Ok(await _assistant.AskAsync(request, cancellationToken));
}
