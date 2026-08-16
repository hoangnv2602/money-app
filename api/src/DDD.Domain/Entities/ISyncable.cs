namespace DDD.Domain.Entities;

/// <summary>
/// Bản ghi có đồng bộ xuống thiết bị.
///
/// <see cref="UpdatedAt"/> là mốc phiên bản của dòng: client giữ mốc lần đồng bộ gần nhất
/// rồi hỏi "có gì đổi sau mốc đó không". Vì vậy nó phải được đóng dấu ở **mọi** lần ghi,
/// kể cả lúc tạo mới và lúc xoá mềm — sót một đường ghi là bản ghi đó vô hình với client
/// mãi mãi. Việc đóng dấu do <c>AppDbContext.SaveChanges</c> lo, không để từng service tự nhớ.
/// </summary>
public interface ISyncable : ISoftDelete
{
    DateTime CreatedAt { get; set; }
    DateTime? UpdatedAt { get; set; }
}
