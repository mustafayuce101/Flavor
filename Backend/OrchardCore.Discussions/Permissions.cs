using OrchardCore.Security.Permissions;

namespace OrchardCore.Discussions;

/// <summary>
/// Defines permissions for the Discussions module.
///
/// Permission hierarchy:
/// - ManageDiscussions: Full control (admin) — create/edit/delete categories, topics, entries
/// - ModerateEntries: Can flag, hide, or remove entries and close topics (moderator)
/// - CreateTopics: Can create new topics (authenticated users)
/// - CreateEntries: Can add entries to existing topics (authenticated users)
/// - ViewDiscussions: Can read topics and entries (everyone including anonymous)
/// </summary>
public sealed class DiscussionPermissions : IPermissionProvider
{
    public static readonly Permission ManageDiscussions = new(
        "ManageDiscussions",
        "Manage all discussions including categories, topics, and entries");

    public static readonly Permission ModerateEntries = new(
        "ModerateEntries",
        "Moderate discussion entries (flag, hide, remove) and close topics");

    public static readonly Permission CreateTopics = new(
        "CreateTopics",
        "Create new discussion topics");

    public static readonly Permission CreateEntries = new(
        "CreateEntries",
        "Add entries to existing discussion topics");

    public static readonly Permission ViewDiscussions = new(
        "ViewDiscussions",
        "View discussion topics and entries");

    public Task<IEnumerable<Permission>> GetPermissionsAsync()
        => Task.FromResult<IEnumerable<Permission>>(
        [
            ManageDiscussions,
            ModerateEntries,
            CreateTopics,
            CreateEntries,
            ViewDiscussions,
        ]);

    public IEnumerable<PermissionStereotype> GetDefaultStereotypes() =>
    [
        new PermissionStereotype
        {
            Name = "Administrator",
            Permissions = [ManageDiscussions],
        },
        new PermissionStereotype
        {
            Name = "Moderator",
            Permissions = [ModerateEntries, CreateTopics, CreateEntries, ViewDiscussions],
        },
        new PermissionStereotype
        {
            Name = "Editor",
            Permissions = [ModerateEntries, CreateTopics, CreateEntries, ViewDiscussions],
        },
        new PermissionStereotype
        {
            Name = "Authenticated",
            Permissions = [CreateTopics, CreateEntries, ViewDiscussions],
        },
        new PermissionStereotype
        {
            Name = "Anonymous",
            Permissions = [ViewDiscussions],
        },
    ];
}
