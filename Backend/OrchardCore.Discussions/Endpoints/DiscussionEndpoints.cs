using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Routing;
using OrchardCore.ContentManagement;
using OrchardCore.ContentManagement.Records;
using OrchardCore.Discussions.Indexing;
using OrchardCore.Discussions.Models;
using YesSql;
using YesSql.Services;
using ISession = YesSql.ISession;

namespace OrchardCore.Discussions.Endpoints;

/// <summary>
/// REST API endpoints for the Discussions module.
///
/// Design: All read endpoints are public (anonymous). Write endpoints require authentication
/// via the "Api" scheme (bearer token). This matches the mobile app's usage pattern where
/// browsing is anonymous but posting requires login.
///
/// Endpoints:
///   GET  /api/discussions/categories          - List all categories
///   GET  /api/discussions/topics               - List topics (filterable by category)
///   GET  /api/discussions/topics/{id}          - Get topic with its entries
///   POST /api/discussions/topics               - Create a new topic
///   POST /api/discussions/entries              - Add entry to a topic
///   PUT  /api/discussions/entries/{id}/vote    - Vote on an entry
///   GET  /api/discussions/trending             - Get trending topics
///   GET  /api/discussions/user/{userId}/entries - Get entries by a user
/// </summary>
public static class DiscussionEndpoints
{
    public static IEndpointRouteBuilder AddDiscussionEndpoints(this IEndpointRouteBuilder builder)
    {
        var group = builder.MapGroup("/api/discussions");

        // ---- Categories ----
        group.MapGet("/categories", ListCategories)
            .AllowAnonymous()
            .Produces<CategoryListResponse>(200);

        // ---- Topics ----
        group.MapGet("/topics", ListTopics)
            .AllowAnonymous()
            .Produces<TopicListResponse>(200);

        group.MapGet("/topics/{contentItemId}", GetTopicWithEntries)
            .AllowAnonymous()
            .Produces<TopicDetailResponse>(200);

        group.MapPost("/topics", CreateTopic)
            .RequireAuthorization(new AuthorizeAttribute { AuthenticationSchemes = "Api" })
            .Produces<TopicResponse>(201);

        // ---- Entries ----
        group.MapPost("/entries", CreateEntry)
            .RequireAuthorization(new AuthorizeAttribute { AuthenticationSchemes = "Api" })
            .Produces<EntryResponse>(201);

        group.MapPut("/entries/{contentItemId}/vote", VoteOnEntry)
            .RequireAuthorization(new AuthorizeAttribute { AuthenticationSchemes = "Api" })
            .Produces(200);

        // ---- Trending ----
        group.MapGet("/trending", GetTrending)
            .AllowAnonymous()
            .Produces<TopicListResponse>(200);

        // ---- User Entries ----
        group.MapGet("/user/{author}/entries", GetUserEntries)
            .AllowAnonymous()
            .Produces<EntryListResponse>(200);

        return builder;
    }

    // ---- Handler Implementations ----

    private static async Task<IResult> ListCategories(
        ISession session,
        IContentManager contentManager)
    {
        var categories = await session.Query<ContentItem, ContentItemIndex>(x =>
            x.ContentType == "DiscussionCategory" && x.Published).ListAsync();

        var items = categories.Select(ci =>
        {
            var part = ci.As<CategoryPart>();
            return new CategoryResponse
            {
                Id = ci.ContentItemId,
                Name = ci.DisplayText,
                Icon = part?.Icon,
                ColorHex = part?.ColorHex,
                SortOrder = part?.SortOrder ?? 0,
                TopicCount = part?.TopicCount ?? 0,
            };
        }).OrderBy(c => c.SortOrder).ToList();

        return Results.Ok(new CategoryListResponse { Categories = items });
    }

    private static async Task<IResult> ListTopics(
        ISession session,
        string categoryId = null,
        int page = 1,
        int pageSize = 20)
    {
        var query = session.Query<ContentItem, TopicPartIndex>(x =>
            x.Published && x.ModerationStatus == (int)ModerationStatus.Published);

        if (!string.IsNullOrEmpty(categoryId))
        {
            query = session.Query<ContentItem, TopicPartIndex>(x =>
                x.Published && x.CategoryId == categoryId &&
                x.ModerationStatus == (int)ModerationStatus.Published);
        }

        var totalCount = await query.CountAsync();
        var topics = await query
            .OrderByDescending(x => x.CreatedUtc)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ListAsync();

        var items = topics.Select(ci =>
        {
            var part = ci.As<TopicPart>();
            return new TopicResponse
            {
                Id = ci.ContentItemId,
                Title = ci.DisplayText,
                CategoryId = part?.CategoryId,
                Author = ci.Author,
                CreatedUtc = ci.CreatedUtc,
                EntryCount = part?.EntryCount ?? 0,
                ViewCount = part?.ViewCount ?? 0,
                IsOpen = part?.IsOpen ?? true,
                IsPinned = part?.IsPinned ?? false,
            };
        }).ToList();

        return Results.Ok(new TopicListResponse
        {
            Topics = items,
            TotalCount = (int)totalCount,
            Page = page,
            PageSize = pageSize,
        });
    }

    private static async Task<IResult> GetTopicWithEntries(
        string contentItemId,
        ISession session,
        IContentManager contentManager)
    {
        var topicItem = await contentManager.GetAsync(contentItemId);
        if (topicItem == null)
        {
            return Results.NotFound();
        }

        var topicPart = topicItem.As<TopicPart>();

        // Load entries for this topic
        var entries = await session.Query<ContentItem, EntryPartIndex>(x =>
            x.TopicId == contentItemId &&
            x.Published &&
            x.ModerationStatus == (int)ModerationStatus.Published)
            .OrderBy(x => x.EntryNumber)
            .ListAsync();

        var entryResponses = entries.Select(ci =>
        {
            var part = ci.As<EntryPart>();
            return new EntryResponse
            {
                Id = ci.ContentItemId,
                TopicId = part?.TopicId,
                Body = part?.Body,
                Author = ci.Author,
                CreatedUtc = ci.CreatedUtc,
                Upvotes = part?.Upvotes ?? 0,
                Downvotes = part?.Downvotes ?? 0,
                EntryNumber = part?.EntryNumber ?? 0,
            };
        }).ToList();

        return Results.Ok(new TopicDetailResponse
        {
            Topic = new TopicResponse
            {
                Id = topicItem.ContentItemId,
                Title = topicItem.DisplayText,
                CategoryId = topicPart?.CategoryId,
                Author = topicItem.Author,
                CreatedUtc = topicItem.CreatedUtc,
                EntryCount = topicPart?.EntryCount ?? 0,
                ViewCount = topicPart?.ViewCount ?? 0,
                IsOpen = topicPart?.IsOpen ?? true,
                IsPinned = topicPart?.IsPinned ?? false,
            },
            Entries = entryResponses,
        });
    }

    private static async Task<IResult> CreateTopic(
        CreateTopicRequest request,
        IContentManager contentManager,
        IAuthorizationService authorizationService,
        HttpContext httpContext)
    {
        var user = httpContext.User;
        if (!await authorizationService.AuthorizeAsync(user, DiscussionPermissions.CreateTopics))
        {
            return Results.Forbid();
        }

        var topic = await contentManager.NewAsync("DiscussionTopic");
        topic.DisplayText = request.Title;
        topic.Author = user.Identity?.Name;

        var topicPart = topic.As<TopicPart>();
        topicPart.CategoryId = request.CategoryId;
        topicPart.IsOpen = true;
        topicPart.EntryCount = 1;
        topic.Apply(topicPart);

        await contentManager.CreateAsync(topic, VersionOptions.Published);

        // Create the first entry
        if (!string.IsNullOrWhiteSpace(request.FirstEntryBody))
        {
            var entry = await contentManager.NewAsync("DiscussionEntry");
            entry.Author = user.Identity?.Name;

            var entryPart = entry.As<EntryPart>();
            entryPart.TopicId = topic.ContentItemId;
            entryPart.Body = request.FirstEntryBody;
            entryPart.EntryNumber = 1;
            entry.Apply(entryPart);

            await contentManager.CreateAsync(entry, VersionOptions.Published);
        }

        return Results.Created($"/api/discussions/topics/{topic.ContentItemId}", new TopicResponse
        {
            Id = topic.ContentItemId,
            Title = topic.DisplayText,
            CategoryId = topicPart.CategoryId,
            Author = topic.Author,
            CreatedUtc = topic.CreatedUtc,
            EntryCount = topicPart.EntryCount,
        });
    }

    private static async Task<IResult> CreateEntry(
        CreateEntryRequest request,
        IContentManager contentManager,
        ISession session,
        IAuthorizationService authorizationService,
        HttpContext httpContext)
    {
        var user = httpContext.User;
        if (!await authorizationService.AuthorizeAsync(user, DiscussionPermissions.CreateEntries))
        {
            return Results.Forbid();
        }

        // Verify topic exists and is open
        var topicItem = await contentManager.GetAsync(request.TopicId);
        if (topicItem == null)
        {
            return Results.NotFound(new { Error = "Topic not found" });
        }

        var topicPart = topicItem.As<TopicPart>();
        if (topicPart != null && !topicPart.IsOpen)
        {
            return Results.BadRequest(new { Error = "Topic is closed for new entries" });
        }

        // Get next entry number
        var entryCount = await session.Query<ContentItem, EntryPartIndex>(x =>
            x.TopicId == request.TopicId && x.Published).CountAsync();

        var entry = await contentManager.NewAsync("DiscussionEntry");
        entry.Author = user.Identity?.Name;

        var entryPart = entry.As<EntryPart>();
        entryPart.TopicId = request.TopicId;
        entryPart.Body = request.Body;
        entryPart.EntryNumber = (int)entryCount + 1;
        entry.Apply(entryPart);

        await contentManager.CreateAsync(entry, VersionOptions.Published);

        // Update topic entry count
        if (topicPart != null)
        {
            topicPart.EntryCount = (int)entryCount + 1;
            topicItem.Apply(topicPart);
            await contentManager.UpdateAsync(topicItem);
        }

        return Results.Created($"/api/discussions/entries/{entry.ContentItemId}", new EntryResponse
        {
            Id = entry.ContentItemId,
            TopicId = entryPart.TopicId,
            Body = entryPart.Body,
            Author = entry.Author,
            CreatedUtc = entry.CreatedUtc,
            Upvotes = 0,
            Downvotes = 0,
            EntryNumber = entryPart.EntryNumber,
        });
    }

    private static async Task<IResult> VoteOnEntry(
        string contentItemId,
        VoteRequest request,
        IContentManager contentManager)
    {
        var entryItem = await contentManager.GetAsync(contentItemId, VersionOptions.DraftRequired);
        if (entryItem == null)
        {
            return Results.NotFound();
        }

        var entryPart = entryItem.As<EntryPart>();
        if (entryPart == null)
        {
            return Results.BadRequest();
        }

        if (request.IsUpvote)
        {
            entryPart.Upvotes++;
        }
        else
        {
            entryPart.Downvotes++;
        }

        entryItem.Apply(entryPart);
        await contentManager.PublishAsync(entryItem);

        return Results.Ok(new { entryPart.Upvotes, entryPart.Downvotes });
    }

    private static async Task<IResult> GetTrending(
        ISession session,
        int count = 10)
    {
        var topics = await session.Query<ContentItem, TopicPartIndex>(x =>
            x.Published && x.ModerationStatus == (int)ModerationStatus.Published)
            .OrderByDescending(x => x.EntryCount)
            .Take(count)
            .ListAsync();

        var items = topics.Select(ci =>
        {
            var part = ci.As<TopicPart>();
            return new TopicResponse
            {
                Id = ci.ContentItemId,
                Title = ci.DisplayText,
                CategoryId = part?.CategoryId,
                Author = ci.Author,
                CreatedUtc = ci.CreatedUtc,
                EntryCount = part?.EntryCount ?? 0,
                ViewCount = part?.ViewCount ?? 0,
            };
        }).ToList();

        return Results.Ok(new TopicListResponse { Topics = items, TotalCount = items.Count });
    }

    private static async Task<IResult> GetUserEntries(
        string author,
        ISession session,
        int page = 1,
        int pageSize = 20)
    {
        var entries = await session.Query<ContentItem, EntryPartIndex>(x =>
            x.Author == author && x.Published &&
            x.ModerationStatus == (int)ModerationStatus.Published)
            .OrderByDescending(x => x.CreatedUtc)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ListAsync();

        var items = entries.Select(ci =>
        {
            var part = ci.As<EntryPart>();
            return new EntryResponse
            {
                Id = ci.ContentItemId,
                TopicId = part?.TopicId,
                Body = part?.Body,
                Author = ci.Author,
                CreatedUtc = ci.CreatedUtc,
                Upvotes = part?.Upvotes ?? 0,
                Downvotes = part?.Downvotes ?? 0,
                EntryNumber = part?.EntryNumber ?? 0,
            };
        }).ToList();

        return Results.Ok(new EntryListResponse { Entries = items });
    }
}

// ---- Request / Response DTOs ----

public class CreateTopicRequest
{
    public string Title { get; set; }
    public string CategoryId { get; set; }
    public string FirstEntryBody { get; set; }
}

public class CreateEntryRequest
{
    public string TopicId { get; set; }
    public string Body { get; set; }
}

public class VoteRequest
{
    public bool IsUpvote { get; set; }
}

public class CategoryResponse
{
    public string Id { get; set; }
    public string Name { get; set; }
    public string Icon { get; set; }
    public string ColorHex { get; set; }
    public int SortOrder { get; set; }
    public int TopicCount { get; set; }
}

public class CategoryListResponse
{
    public List<CategoryResponse> Categories { get; set; } = [];
}

public class TopicResponse
{
    public string Id { get; set; }
    public string Title { get; set; }
    public string CategoryId { get; set; }
    public string Author { get; set; }
    public DateTime? CreatedUtc { get; set; }
    public int EntryCount { get; set; }
    public int ViewCount { get; set; }
    public bool IsOpen { get; set; }
    public bool IsPinned { get; set; }
}

public class TopicListResponse
{
    public List<TopicResponse> Topics { get; set; } = [];
    public int TotalCount { get; set; }
    public int Page { get; set; }
    public int PageSize { get; set; }
}

public class TopicDetailResponse
{
    public TopicResponse Topic { get; set; }
    public List<EntryResponse> Entries { get; set; } = [];
}

public class EntryResponse
{
    public string Id { get; set; }
    public string TopicId { get; set; }
    public string Body { get; set; }
    public string Author { get; set; }
    public DateTime? CreatedUtc { get; set; }
    public int Upvotes { get; set; }
    public int Downvotes { get; set; }
    public int EntryNumber { get; set; }
}

public class EntryListResponse
{
    public List<EntryResponse> Entries { get; set; } = [];
}
