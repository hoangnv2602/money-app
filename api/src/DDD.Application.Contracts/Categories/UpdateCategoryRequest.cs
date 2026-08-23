namespace DDD.Categories;

public class UpdateCategoryRequest
{
    public string? Name { get; set; }
    public string? Color { get; set; }
    public string? Icon { get; set; }
    public int? SortOrder { get; set; }
    public bool? IsActive { get; set; }

    /// <summary>
    /// Null nghĩa là không đổi (quy ước chung của các trường Update*). Muốn bỏ cha, đưa
    /// danh mục về cấp cao nhất thì gửi <see cref="Guid.Empty"/> — Guid rỗng không phải
    /// id thật của bản ghi nào nên dùng được làm giá trị "xoá" cho một trường Guid?.
    /// </summary>
    public Guid? ParentCategoryId { get; set; }
}
