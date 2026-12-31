using DDD.Common;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace DDD.Transactions;

/// <summary>
/// Ảnh đính kèm của giao dịch. Nội dung đi thẳng trong body, cả lúc gửi lẫn lúc nhận: đây là chỗ duy
/// nhất trả về không có lớp vỏ response.
/// </summary>
[ApiController]
[Route("api/transactions/{transactionId:guid}/photos/{photoId:guid}")]
[Authorize]
public class TransactionPhotoController : ControllerBase
{
    /// <summary>Rộng hơn giới hạn thật để service còn trả được câu báo lỗi của nó.</summary>
    private const int RequestLimit = 10 * 1024 * 1024;

    private readonly ITransactionPhotoService _photos;

    public TransactionPhotoController(ITransactionPhotoService photos)
    {
        _photos = photos;
    }

    /// <summary>Id ảnh do client sinh, nên gửi lại sau khi mất mạng không tạo ảnh thứ hai.</summary>
    [HttpPut]
    [RequestSizeLimit(RequestLimit)]
    public async Task<IActionResult> Put(Guid transactionId, Guid photoId, CancellationToken cancellationToken)
    {
        using var buffer = new MemoryStream();
        await Request.Body.CopyToAsync(buffer, cancellationToken);

        await _photos.AddAsync(transactionId, photoId, buffer.ToArray(), cancellationToken);
        return NoContent();
    }

    [HttpGet]
    public async Task<IActionResult> Get(Guid transactionId, Guid photoId, CancellationToken cancellationToken)
    {
        var photo = await _photos.GetAsync(transactionId, photoId, cancellationToken);

        Response.Headers.CacheControl = "private, max-age=86400";
        Response.Headers.XContentTypeOptions = "nosniff";
        return File(photo.Content, photo.ContentType);
    }

    [HttpDelete]
    public async Task<IActionResult> Delete(Guid transactionId, Guid photoId, CancellationToken cancellationToken)
    {
        await _photos.DeleteAsync(transactionId, photoId, cancellationToken);
        return NoContent();
    }
}
