using OrchardCore.ContentManagement;

namespace OrchardCore.Discussions.Models;

/// <summary>
/// Attached to a content item to make it a discussion category.
/// Categories organize topics into browsable groups (e.g., Technology, Science, Culture).
/// </summary>
public class CategoryPart : ContentPart
{
    /// <summary>
    /// Icon name for display (SF Symbol name or similar).
    /// </summary>
    public string Icon { get; set; }

    /// <summary>
    /// Hex color code for the category badge (e.g., "007AFF").
    /// </summary>
    public string ColorHex { get; set; }

    /// <summary>
    /// Display order for sorting categories.
    /// </summary>
    public int SortOrder { get; set; }

    /// <summary>
    /// Denormalized topic count for performance.
    /// </summary>
    public int TopicCount { get; set; }
}
