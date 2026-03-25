using OrchardCore.Discussions.Models;

namespace OrchardCore.Discussions.ViewModels;

public class TopicPartViewModel
{
    public string CategoryId { get; set; }
    public bool IsOpen { get; set; }
    public bool IsPinned { get; set; }
    public int EntryCount { get; set; }
    public int ViewCount { get; set; }
    public ModerationStatus ModerationStatus { get; set; }
}
