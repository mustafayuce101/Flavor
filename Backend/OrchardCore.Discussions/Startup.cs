using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Routing;
using Microsoft.Extensions.DependencyInjection;
using OrchardCore.ContentManagement;
using OrchardCore.ContentManagement.Display.ContentDisplay;
using OrchardCore.Data.Migration;
using OrchardCore.Discussions.Drivers;
using OrchardCore.Discussions.Endpoints;
using OrchardCore.Discussions.Handlers;
using OrchardCore.Discussions.Indexing;
using OrchardCore.Discussions.Models;
using OrchardCore.Modules;
using OrchardCore.Navigation;
using OrchardCore.Security.Permissions;
using YesSql.Indexes;

namespace OrchardCore.Discussions;

public sealed class Startup : StartupBase
{
    public override void ConfigureServices(IServiceCollection services)
    {
        // Content parts with display drivers and handlers
        services.AddContentPart<TopicPart>()
            .UseDisplayDriver<TopicPartDisplayDriver>()
            .AddHandler<TopicPartHandler>();

        services.AddContentPart<EntryPart>()
            .UseDisplayDriver<EntryPartDisplayDriver>()
            .AddHandler<EntryPartHandler>();

        services.AddContentPart<CategoryPart>()
            .UseDisplayDriver<CategoryPartDisplayDriver>();

        // YesSql indexes for fast querying
        services.AddSingleton<IIndexProvider, TopicPartIndexProvider>();
        services.AddSingleton<IIndexProvider, EntryPartIndexProvider>();

        // Permissions
        services.AddScoped<IPermissionProvider, DiscussionPermissions>();

        // Admin menu
        services.AddNavigationProvider<AdminMenu>();

        // Data migrations
        services.AddDataMigration<Migrations>();
    }

    public override void Configure(IApplicationBuilder app, IEndpointRouteBuilder routes, IServiceProvider serviceProvider)
    {
        // Register REST API endpoints
        routes.AddDiscussionEndpoints();
    }
}
