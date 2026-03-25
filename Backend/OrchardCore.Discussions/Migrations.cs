using OrchardCore.ContentManagement.Metadata;
using OrchardCore.ContentManagement.Metadata.Settings;
using OrchardCore.Data.Migration;
using OrchardCore.Discussions.Indexing;
using YesSql.Sql;

namespace OrchardCore.Discussions;

/// <summary>
/// Data migration for the Discussions module.
/// Creates content type definitions for Category, Topic, and Entry.
///
/// Key design decision: Topics and Entries are separate content types rather than
/// a single "Post" type. This allows:
/// - Topics to be containers with metadata (category, open/closed, pinned)
/// - Entries to be individually moderated, voted on, and attributed
/// - The CMS admin to manage topics and entries independently
/// </summary>
public sealed class Migrations : DataMigration
{
    private readonly IContentDefinitionManager _contentDefinitionManager;

    public Migrations(IContentDefinitionManager contentDefinitionManager)
    {
        _contentDefinitionManager = contentDefinitionManager;
    }

    public async Task<int> CreateAsync()
    {
        // ----- CategoryPart -----
        await _contentDefinitionManager.AlterPartDefinitionAsync("CategoryPart", part => part
            .Attachable()
            .WithDescription("Makes a content item a discussion category.")
        );

        await _contentDefinitionManager.AlterTypeDefinitionAsync("DiscussionCategory", type => type
            .WithDisplayName("Discussion Category")
            .Creatable()
            .Listable()
            .Draftable()
            .WithPart("TitlePart", part => part.WithPosition("0"))
            .WithPart("CategoryPart", part => part.WithPosition("1"))
        );

        // ----- TopicPart -----
        await _contentDefinitionManager.AlterPartDefinitionAsync("TopicPart", part => part
            .Attachable()
            .WithDescription("Makes a content item a discussion topic.")
        );

        await _contentDefinitionManager.AlterTypeDefinitionAsync("DiscussionTopic", type => type
            .WithDisplayName("Discussion Topic")
            .Creatable()
            .Listable()
            .Draftable()
            .Versionable()
            .WithPart("TitlePart", part => part.WithPosition("0"))
            .WithPart("TopicPart", part => part.WithPosition("1"))
        );

        // ----- EntryPart -----
        await _contentDefinitionManager.AlterPartDefinitionAsync("EntryPart", part => part
            .Attachable()
            .WithDescription("Makes a content item a discussion entry under a topic.")
        );

        await _contentDefinitionManager.AlterTypeDefinitionAsync("DiscussionEntry", type => type
            .WithDisplayName("Discussion Entry")
            .Creatable()
            .Listable()
            .Draftable()
            .Versionable()
            .WithPart("EntryPart", part => part.WithPosition("0"))
        );

        // ----- Indexes -----
        await SchemaBuilder.CreateMapIndexTableAsync<TopicPartIndex>(table => table
            .Column<string>("ContentItemId", col => col.WithLength(26))
            .Column<string>("CategoryId", col => col.WithLength(26))
            .Column<bool>("IsOpen")
            .Column<bool>("IsPinned")
            .Column<int>("EntryCount")
            .Column<int>("ViewCount")
            .Column<int>("ModerationStatus")
            .Column<DateTime?>("CreatedUtc")
            .Column<DateTime?>("ModifiedUtc")
            .Column<bool>("Published")
        );

        await SchemaBuilder.AlterIndexTableAsync<TopicPartIndex>(table => table
            .CreateIndex("IDX_TopicPartIndex_CategoryId",
                "DocumentId",
                "CategoryId",
                "Published",
                "ModerationStatus")
        );

        await SchemaBuilder.CreateMapIndexTableAsync<EntryPartIndex>(table => table
            .Column<string>("ContentItemId", col => col.WithLength(26))
            .Column<string>("TopicId", col => col.WithLength(26))
            .Column<int>("EntryNumber")
            .Column<int>("Upvotes")
            .Column<int>("Downvotes")
            .Column<int>("ModerationStatus")
            .Column<string>("Author", col => col.WithLength(255))
            .Column<DateTime?>("CreatedUtc")
            .Column<bool>("Published")
        );

        await SchemaBuilder.AlterIndexTableAsync<EntryPartIndex>(table => table
            .CreateIndex("IDX_EntryPartIndex_TopicId",
                "DocumentId",
                "TopicId",
                "Published",
                "ModerationStatus",
                "EntryNumber")
        );

        return 1;
    }
}
