using Microsoft.AspNetCore.Routing;
using Microsoft.Extensions.Localization;
using OrchardCore.Navigation;

namespace OrchardCore.Discussions;

/// <summary>
/// Adds "Discussions" to the admin navigation menu.
/// Moderators and admins will see this in the left sidebar.
/// </summary>
public sealed class AdminMenu : AdminNavigationProvider
{
    private readonly IStringLocalizer S;

    public AdminMenu(IStringLocalizer<AdminMenu> localizer)
    {
        S = localizer;
    }

    protected override ValueTask BuildAsync(NavigationBuilder builder)
    {
        builder
            .Add(S["Content"], content => content
                .Add(S["Discussions"], S["Discussions"].PrefixPosition(), discussions => discussions
                    .AddClass("discussions")
                    .Id("discussions")
                    .Action("Index", "Admin", "OrchardCore.Discussions")
                    .Permission(DiscussionPermissions.ModerateEntries)
                    .LocalNav()
                ));

        return ValueTask.CompletedTask;
    }
}
