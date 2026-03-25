using OrchardCore.ContentManagement;
using OrchardCore.Discussions.Models;
using YesSql.Indexes;

namespace OrchardCore.Discussions.Indexing;

/// <summary>
/// YesSql index for fast querying of entries by topic.
/// Enables efficient loading of all entries for a given topic with proper ordering.
/// </summary>
public class EntryPartIndex : MapIndex
{
    public string ContentItemId { get; set; }
    public string TopicId { get; set; }
    public int EntryNumber { get; set; }
    public int Upvotes { get; set; }
    public int Downvotes { get; set; }
    public int ModerationStatus { get; set; }
    public string Author { get; set; }
    public DateTime? CreatedUtc { get; set; }
    public bool Published { get; set; }
}

public class EntryPartIndexProvider : IndexProvider<ContentItem>
{
    public override void Describe(DescribeContext<ContentItem> context)
    {
        context.For<EntryPartIndex>()
            .Map(contentItem =>
            {
                if (!contentItem.Published && !contentItem.Latest)
                {
                    return null;
                }

                var entryPart = contentItem.As<EntryPart>();
                if (entryPart == null)
                {
                    return null;
                }

                return new EntryPartIndex
                {
                    ContentItemId = contentItem.ContentItemId,
                    TopicId = entryPart.TopicId,
                    EntryNumber = entryPart.EntryNumber,
                    Upvotes = entryPart.Upvotes,
                    Downvotes = entryPart.Downvotes,
                    ModerationStatus = (int)entryPart.ModerationStatus,
                    Author = contentItem.Author,
                    CreatedUtc = contentItem.CreatedUtc,
                    Published = contentItem.Published,
                };
            });
    }
}
