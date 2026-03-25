using OrchardCore.ContentManagement;
using OrchardCore.Discussions.Models;
using YesSql.Indexes;

namespace OrchardCore.Discussions.Indexing;

/// <summary>
/// YesSql index for fast querying of topics by category, status, and activity.
/// This enables efficient listing of topics filtered by category with proper sorting.
/// </summary>
public class TopicPartIndex : MapIndex
{
    public string ContentItemId { get; set; }
    public string CategoryId { get; set; }
    public bool IsOpen { get; set; }
    public bool IsPinned { get; set; }
    public int EntryCount { get; set; }
    public int ViewCount { get; set; }
    public int ModerationStatus { get; set; }
    public DateTime? CreatedUtc { get; set; }
    public DateTime? ModifiedUtc { get; set; }
    public bool Published { get; set; }
}

public class TopicPartIndexProvider : IndexProvider<ContentItem>
{
    public override void Describe(DescribeContext<ContentItem> context)
    {
        context.For<TopicPartIndex>()
            .Map(contentItem =>
            {
                if (!contentItem.Published && !contentItem.Latest)
                {
                    return null;
                }

                var topicPart = contentItem.As<TopicPart>();
                if (topicPart == null)
                {
                    return null;
                }

                return new TopicPartIndex
                {
                    ContentItemId = contentItem.ContentItemId,
                    CategoryId = topicPart.CategoryId,
                    IsOpen = topicPart.IsOpen,
                    IsPinned = topicPart.IsPinned,
                    EntryCount = topicPart.EntryCount,
                    ViewCount = topicPart.ViewCount,
                    ModerationStatus = (int)topicPart.ModerationStatus,
                    CreatedUtc = contentItem.CreatedUtc,
                    ModifiedUtc = contentItem.ModifiedUtc,
                    Published = contentItem.Published,
                };
            });
    }
}
