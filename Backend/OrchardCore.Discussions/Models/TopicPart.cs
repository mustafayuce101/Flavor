using OrchardCore.ContentManagement;

namespace OrchardCore.Discussions.Models;

/// <summary>
/// Attached to a content item to make it a discussion topic.
/// Topics are containers that hold entries from multiple users.
/// </summary>
public class TopicPart : ContentPart
{
    /// <summary>
    /// The category this topic belongs to (references a Category content item ID).
    /// </summary>
    public string CategoryId { get; set; }

    /// <summary>
    /// Whether this topic is currently open for new entries.
    /// </summary>
    public bool IsOpen { get; set; } = true;

    /// <summary>
    /// Whether this topic is pinned to the top of its category.
    /// </summary>
    public bool IsPinned { get; set; }

    /// <summary>
    /// Total number of entries in this topic (denormalized for performance).
    /// </summary>
    public int EntryCount { get; set; }

    /// <summary>
    /// Total view count.
    /// </summary>
    public int ViewCount { get; set; }

    /// <summary>
    /// Moderation status: Published, Flagged, Hidden, Removed.
    /// </summary>
    public ModerationStatus ModerationStatus { get; set; } = ModerationStatus.Published;
}

public enum ModerationStatus
{
    Draft = 0,
    Published = 1,
    Flagged = 2,
    Hidden = 3,
    Removed = 4,
}
