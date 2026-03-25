using OrchardCore.ContentManagement;
using OrchardCore.ContentManagement.Handlers;
using OrchardCore.Discussions.Models;

namespace OrchardCore.Discussions.Handlers;

/// <summary>
/// Content handler for TopicPart.
/// Automatically sets default values when a topic is initialized
/// and handles lifecycle events for moderation tracking.
/// </summary>
public sealed class TopicPartHandler : ContentPartHandler<TopicPart>
{
    public override Task InitializingAsync(InitializingContentContext context, TopicPart part)
    {
        part.IsOpen = true;
        part.ModerationStatus = ModerationStatus.Published;
        part.EntryCount = 0;
        part.ViewCount = 0;

        return Task.CompletedTask;
    }
}
