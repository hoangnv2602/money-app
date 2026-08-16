using DDD.Application.Contracts.Goal;

namespace DDD.Application.Goal;

public interface IGoalService
{
    /// <summary>Mục tiêu của người đang đăng nhập; đang thực hiện xếp trước.</summary>
    Task<List<GoalDto>> GetMineAsync();

    Task<GoalDto?> GetByIdAsync(Guid id);
    Task<GoalDto> CreateAsync(CreateGoalRequest request);
    Task<GoalDto> UpdateAsync(Guid id, UpdateGoalRequest request);
    Task DeleteAsync(Guid id);
}
