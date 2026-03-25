using OrchardCore.Discussions.Models;

namespace OrchardCore.Discussions.ViewModels;

public class EntryPartViewModel
{
    public string TopicId { get; set; }
    public string Body { get; set; }
    public int Upvotes { get; set; }
    public int Downvotes { get; set; }
    public int EntryNumber { get; set; }
    public ModerationStatus ModerationStatus { get; set; }
}
