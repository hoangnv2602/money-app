namespace Api.Shared.Domain.Entities;

public class BaseEntity
{
    public int Id { get; set; }
    public DateTime CreationTime { get; set; } = DateTime.UtcNow;
    public DateTime? LastModificationTime { get; set; }
}

public class DeletionAuditedEntity : BaseEntity
{
    public bool IsDeleted { get; set; }
    public int? DeleterId { get; set; }
    public DateTime? DeletionTime { get; set; }
    public int? CreatorId { get; set; }
    public int? LastModifierId { get; set; }
}

public interface ISoftDelete
{
    bool IsDeleted { get; set; }
    DateTime? DeletionTime { get; set; }
}

public interface IMustHaveTenant
{
    int TenantId { get; set; }
}

public interface IMayHaveTenant
{
    int? TenantId { get; set; }
}
