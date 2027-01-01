using System.Text.Json;
using Anthropic;
using Anthropic.Exceptions;
using Anthropic.Models.Beta.Messages;
using DDD.Abstractions.Infrastructure;
using DDD.Assistant;
using DDD.Exceptions;
using Microsoft.Extensions.Logging;

namespace DDD.Infrastructure.Services;

/// <summary>Gọi Claude. Không ghi nội dung ảnh, câu hỏi hay câu trả lời vào log: đó là chuyện tiền bạc của người dùng.</summary>
public class ClaudeClient : IAiClient
{
    private const int MaxTokens = 16000;

    /// <summary>Mỗi vòng là một lần gọi tính tiền; câu hỏi về chi tiêu thường xong trong hai, ba vòng.</summary>
    private const int MaxRounds = 8;

    private readonly AiOptions _options;
    private readonly ILogger<ClaudeClient> _logger;
    private readonly Lazy<AnthropicClient> _client;

    public ClaudeClient(AiOptions options, ILogger<ClaudeClient> logger)
    {
        _options = options;
        _logger = logger;
        _client = new Lazy<AnthropicClient>(() =>
        {
            var timeout = TimeSpan.FromSeconds(90);
            return string.IsNullOrWhiteSpace(options.BaseUrl)
                ? new AnthropicClient { ApiKey = options.ApiKey, Timeout = timeout, MaxRetries = 1 }
                : new AnthropicClient { ApiKey = options.ApiKey, Timeout = timeout, MaxRetries = 1, BaseUrl = options.BaseUrl };
        });
    }

    public async Task<string> ReadImageAsync(
        byte[] image, string contentType, string instructions, IReadOnlyDictionary<string, object> schema,
        CancellationToken cancellationToken = default)
    {
        var message = await SendAsync(new MessageCreateParams
        {
            Model = _options.Model,
            MaxTokens = MaxTokens,
            Betas = ["server-side-fallback-2026-07-01"],
            Fallbacks = new Default(),
            OutputConfig = new BetaOutputConfig
            {
                Effort = Effort.Low,
                Format = new BetaJsonOutputFormat
                {
                    Schema = schema.ToDictionary(x => x.Key, x => JsonSerializer.SerializeToElement(x.Value))
                }
            },
            Messages =
            [
                new BetaUserMessageParam
                {
                    Content = new List<BetaContentBlockParam>
                    {
                        new BetaImageBlockParam
                        {
                            Source = new BetaBase64ImageSource
                            {
                                Data = Convert.ToBase64String(image),
                                MediaType = contentType switch
                                {
                                    "image/png" => MediaType.ImagePng,
                                    "image/webp" => MediaType.ImageWebP,
                                    _ => MediaType.ImageJpeg
                                }
                            }
                        },
                        new BetaTextBlockParam { Text = instructions }
                    }
                }
            ]
        }, cancellationToken);

        return FinalText(message);
    }

    public async Task<string> AnswerAsync(
        string instructions, IReadOnlyList<AssistantMessageDto> messages, IReadOnlyList<AiTool> tools,
        CancellationToken cancellationToken = default)
    {
        var history = messages
            .Select(m => m.FromUser
                ? new BetaMessageParam(new BetaUserMessageParam { Content = m.Text })
                : new BetaMessageParam(new BetaAssistantMessageParam { Content = m.Text }))
            .ToList();
        var definitions = tools.Select(t => new BetaToolUnion(new BetaTool
        {
            Name = t.Name,
            Description = t.Description,
            InputSchema = new InputSchema
            {
                Properties = t.Properties.ToDictionary(p => p.Key, p => JsonSerializer.SerializeToElement(p.Value))
            }
        })).ToList();

        for (var round = 0; round < MaxRounds; round++)
        {
            var message = await SendAsync(new MessageCreateParams
            {
                Model = _options.Model,
                MaxTokens = MaxTokens,
                Betas = ["server-side-fallback-2026-07-01"],
                Fallbacks = new Default(),
                OutputConfig = new BetaOutputConfig { Effort = Effort.Medium },
                CacheControl = new BetaCacheControlEphemeral(),
                System = instructions,
                Tools = definitions,
                Messages = history.ToList()
            }, cancellationToken);

            // Lượt bị cắt giữa chừng vẫn có thể mang lời gọi công cụ đọc được, nhưng tham số của nó thiếu.
            if (message.StopReason?.Raw() != "tool_use") return FinalText(message);

            var results = new List<BetaContentBlockParam>();
            foreach (var block in message.Content)
            {
                if (block.TryPickToolUse(out var use)) results.Add(await RunAsync(tools, use));
            }

            // Gửi lại nguyên văn: khối suy nghĩ bị sửa là API từ chối cả hội thoại.
            history.Add(new BetaAssistantMessageParam
            {
                Content = message.Content.Select(b => new BetaContentBlockParam(b.Json)).ToList()
            });
            history.Add(new BetaUserMessageParam { Content = results });
        }

        _logger.LogWarning("Trợ lý gọi công cụ quá {MaxRounds} vòng mà chưa trả lời", MaxRounds);
        throw new ServiceUnavailableException("Câu này phức tạp quá, hãy hỏi cụ thể hơn.");
    }

    private async Task<BetaToolResultBlockParam> RunAsync(IReadOnlyList<AiTool> tools, BetaToolUseBlock use)
    {
        try
        {
            var tool = tools.FirstOrDefault(t => t.Name == use.Name)
                ?? throw new ArgumentException($"Không có công cụ {use.Name}.");
            return new BetaToolResultBlockParam { ToolUseID = use.ID, Content = await tool.Run(use.Input) };
        }
        catch (ArgumentException ex)
        {
            // Sai tên ví, sai ngày: nói lại để nó tự sửa. Lỗi khác là lỗi của mình, để nó nổi lên.
            return new BetaToolResultBlockParam { ToolUseID = use.ID, Content = ex.Message, IsError = true };
        }
    }

    private async Task<BetaMessage> SendAsync(MessageCreateParams request, CancellationToken cancellationToken)
    {
        try
        {
            var message = await _client.Value.Beta.Messages.Create(request, cancellationToken);
            _logger.LogInformation(
                "AI {Model}: vào {Input}, ra {Output} token, dừng vì {StopReason}",
                message.Model.Raw(), message.Usage.InputTokens, message.Usage.OutputTokens, message.StopReason?.Raw());
            return message;
        }
        catch (AnthropicRateLimitException ex)
        {
            throw new ServiceUnavailableException("Trợ lý đang bận, hãy thử lại sau ít phút.", ex);
        }
        catch (AnthropicException ex)
        {
            _logger.LogError(ex, "Gọi dịch vụ AI thất bại");
            throw new ServiceUnavailableException("Dịch vụ AI đang gián đoạn, hãy thử lại sau.", ex);
        }
        catch (Exception ex) when (ex is HttpRequestException or TaskCanceledException
                                   && !cancellationToken.IsCancellationRequested)
        {
            _logger.LogError(ex, "Không gọi được dịch vụ AI");
            throw new ServiceUnavailableException("Dịch vụ AI đang gián đoạn, hãy thử lại sau.", ex);
        }
    }

    private string FinalText(BetaMessage message)
    {
        var text = message.Content.Select(b => b.TryPickText(out var t) ? t.Text : null).LastOrDefault(t => t is not null);
        if (message.StopReason?.Raw() == "end_turn" && !string.IsNullOrWhiteSpace(text)) return text.Trim();

        _logger.LogWarning("AI không trả lời được, dừng vì {StopReason}", message.StopReason?.Raw());
        throw new ServiceUnavailableException("Chưa trả lời được câu này, hãy thử lại.");
    }
}
