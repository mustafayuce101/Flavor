using OrchardCore.ContentManagement;
using OrchardCore.ContentManagement.Handlers;
using OrchardCore.Discussions.Models;

namespace OrchardCore.Discussions.Handlers;

/// <summary>
/// Content handler for EntryPart.
/// Initializes default values for new entries.
/// </summary>
public sealed class EntryPartHandler : ContentPartHandler<EntryPart>
{
    public override Task InitializingAsync(InitializingContentContext context, EntryPart part)
    {
        part.ModerationStatus = ModerationStatus.Published;
        part.Upvotes = 0;
        part.Downvotes = 0;

        return Task.CompletedTask;
    }
}
