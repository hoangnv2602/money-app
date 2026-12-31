namespace DDD.Categories;

public class MergeCategoryRequest
{
    /// <summary>Danh mục giữ lại, nhận mọi giao dịch của danh mục bị gộp.</summary>
    public Guid TargetCategoryId { get; set; }
}
