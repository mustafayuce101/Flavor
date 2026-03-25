using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using OrchardCore.Admin;
using OrchardCore.ContentManagement;
using OrchardCore.Discussions.Indexing;
using OrchardCore.Discussions.Models;
using YesSql;
using ISession = YesSql.ISession;

namespace OrchardCore.Discussions.Controllers;

/// <summary>
/// Admin controller for the Discussions module.
///
/// Provides CMS admin panels for moderating discussions:
/// - View all topics with filtering by status (Published, Flagged, Hidden)
/// - View all entries for a topic with moderation actions
/// - Bulk moderation: hide, remove, or restore entries
/// - Close/reopen topics
///
/// This is the key moderation layer. Admins and moderators can:
/// 1. See flagged content that needs review
/// 2. Edit or delete any entry regardless of author
/// 3. Close topics to prevent new entries
/// 4. Remove entire topics from public view
/// </summary>
[OrchardCore.Admin.Admin("Discussions/{action}/{id?}", "Discussions.{action}")]
public class AdminController : Controller
{
    private readonly ISession _session;
    private readonly IContentManager _contentManager;
    private readonly IAuthorizationService _authorizationService;

    public AdminController(
        ISession session,
        IContentManager contentManager,
        IAuthorizationService authorizationService)
    {
        _session = session;
        _contentManager = contentManager;
        _authorizationService = authorizationService;
    }

    // GET: /admin/discussions/index
    public async Task<IActionResult> Index(string status = null)
    {
        if (!await _authorizationService.AuthorizeAsync(User, DiscussionPermissions.ModerateEntries))
        {
            return Forbid();
        }

        var query = _session.Query<ContentItem, TopicPartIndex>(x => x.Published);

        if (!string.IsNullOrEmpty(status) && Enum.TryParse<ModerationStatus>(status, out var moderationStatus))
        {
            query = _session.Query<ContentItem, TopicPartIndex>(x =>
                x.Published && x.ModerationStatus == (int)moderationStatus);
        }

        var topics = await query.OrderByDescending(x => x.CreatedUtc).Take(50).ListAsync();

        var model = topics.Select(ci =>
        {
            var part = ci.As<TopicPart>();
            return new TopicModerationViewModel
            {
                ContentItemId = ci.ContentItemId,
                Title = ci.DisplayText,
                Author = ci.Author,
                CreatedUtc = ci.CreatedUtc,
                EntryCount = part?.EntryCount ?? 0,
                IsOpen = part?.IsOpen ?? true,
                IsPinned = part?.IsPinned ?? false,
                ModerationStatus = part?.ModerationStatus ?? ModerationStatus.Published,
            };
        }).ToList();

        ViewBag.CurrentStatus = status;
        return View(model);
    }

    // GET: /admin/discussions/entries/{topicId}
    public async Task<IActionResult> Entries(string id)
    {
        if (!await _authorizationService.AuthorizeAsync(User, DiscussionPermissions.ModerateEntries))
        {
            return Forbid();
        }

        var topicItem = await _contentManager.GetAsync(id);
        if (topicItem == null)
        {
            return NotFound();
        }

        var entries = await _session.Query<ContentItem, EntryPartIndex>(x =>
            x.TopicId == id && x.Published)
            .OrderBy(x => x.EntryNumber)
            .ListAsync();

        var model = new TopicEntriesViewModel
        {
            TopicId = id,
            TopicTitle = topicItem.DisplayText,
            Entries = entries.Select(ci =>
            {
                var part = ci.As<EntryPart>();
                return new EntryModerationViewModel
                {
                    ContentItemId = ci.ContentItemId,
                    Body = part?.Body,
                    Author = ci.Author,
                    CreatedUtc = ci.CreatedUtc,
                    Upvotes = part?.Upvotes ?? 0,
                    Downvotes = part?.Downvotes ?? 0,
                    EntryNumber = part?.EntryNumber ?? 0,
                    ModerationStatus = part?.ModerationStatus ?? ModerationStatus.Published,
                };
            }).ToList(),
        };

        return View(model);
    }

    // POST: /admin/discussions/moderate
    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> Moderate(string contentItemId, ModerationStatus newStatus, string returnUrl = null)
    {
        if (!await _authorizationService.AuthorizeAsync(User, DiscussionPermissions.ModerateEntries))
        {
            return Forbid();
        }

        var contentItem = await _contentManager.GetAsync(contentItemId, VersionOptions.DraftRequired);
        if (contentItem == null)
        {
            return NotFound();
        }

        // Check if it's a topic or entry and update status
        var topicPart = contentItem.As<TopicPart>();
        if (topicPart != null)
        {
            topicPart.ModerationStatus = newStatus;
            contentItem.Apply(topicPart);
        }

        var entryPart = contentItem.As<EntryPart>();
        if (entryPart != null)
        {
            entryPart.ModerationStatus = newStatus;
            contentItem.Apply(entryPart);
        }

        await _contentManager.PublishAsync(contentItem);

        if (!string.IsNullOrEmpty(returnUrl))
        {
            return LocalRedirect(returnUrl);
        }

        return RedirectToAction(nameof(Index));
    }

    // POST: /admin/discussions/toggleopen
    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> ToggleOpen(string id)
    {
        if (!await _authorizationService.AuthorizeAsync(User, DiscussionPermissions.ModerateEntries))
        {
            return Forbid();
        }

        var contentItem = await _contentManager.GetAsync(id, VersionOptions.DraftRequired);
        if (contentItem == null)
        {
            return NotFound();
        }

        var topicPart = contentItem.As<TopicPart>();
        if (topicPart != null)
        {
            topicPart.IsOpen = !topicPart.IsOpen;
            contentItem.Apply(topicPart);
            await _contentManager.PublishAsync(contentItem);
        }

        return RedirectToAction(nameof(Index));
    }

    // POST: /admin/discussions/delete
    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> Delete(string id)
    {
        if (!await _authorizationService.AuthorizeAsync(User, DiscussionPermissions.ManageDiscussions))
        {
            return Forbid();
        }

        var contentItem = await _contentManager.GetAsync(id);
        if (contentItem != null)
        {
            await _contentManager.RemoveAsync(contentItem);
        }

        return RedirectToAction(nameof(Index));
    }
}

// ---- Admin ViewModels ----

public class TopicModerationViewModel
{
    public string ContentItemId { get; set; }
    public string Title { get; set; }
    public string Author { get; set; }
    public DateTime? CreatedUtc { get; set; }
    public int EntryCount { get; set; }
    public bool IsOpen { get; set; }
    public bool IsPinned { get; set; }
    public ModerationStatus ModerationStatus { get; set; }
}

public class TopicEntriesViewModel
{
    public string TopicId { get; set; }
    public string TopicTitle { get; set; }
    public List<EntryModerationViewModel> Entries { get; set; } = [];
}

public class EntryModerationViewModel
{
    public string ContentItemId { get; set; }
    public string Body { get; set; }
    public string Author { get; set; }
    public DateTime? CreatedUtc { get; set; }
    public int Upvotes { get; set; }
    public int Downvotes { get; set; }
    public int EntryNumber { get; set; }
    public ModerationStatus ModerationStatus { get; set; }
}
