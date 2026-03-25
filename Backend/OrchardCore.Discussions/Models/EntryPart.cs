using OrchardCore.ContentManagement;

namespace OrchardCore.Discussions.Models;

/// <summary>
/// Attached to a content item to make it a discussion entry.
/// Entries belong to a topic and are authored by individual users.
/// This is the core content unit of the platform — users "add their flavor" through entries.
/// </summary>
public class EntryPart : ContentPart
{
    /// <summary>
    /// The topic this entry belongs to (content item ID of the parent Topic).
    /// </summary>
    public string TopicId { get; set; }

    /// <summary>
    /// The entry body content (plain text or markdown).
    /// </summary>
    public string Body { get; set; }

    /// <summary>
    /// Net upvotes count.
    /// </summary>
    public int Upvotes { get; set; }

    /// <summary>
    /// Net downvotes count.
    /// </summary>
    public int Downvotes { get; set; }

    /// <summary>
    /// Sequential entry number within the topic (e.g., #1, #2, #3...).
    /// </summary>
    public int EntryNumber { get; set; }

    /// <summary>
    /// Moderation status for this individual entry.
    /// </summary>
    public ModerationStatus ModerationStatus { get; set; } = ModerationStatus.Published;
}
