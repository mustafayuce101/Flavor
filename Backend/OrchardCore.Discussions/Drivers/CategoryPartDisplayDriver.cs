using OrchardCore.ContentManagement.Display.ContentDisplay;
using OrchardCore.ContentManagement.Display.Models;
using OrchardCore.Discussions.Models;
using OrchardCore.Discussions.ViewModels;
using OrchardCore.DisplayManagement.Views;

namespace OrchardCore.Discussions.Drivers;

/// <summary>
/// Display driver for CategoryPart.
/// Admins manage categories (icon, color, sort order) from the CMS admin panel.
/// </summary>
public sealed class CategoryPartDisplayDriver : ContentPartDisplayDriver<CategoryPart>
{
    public override IDisplayResult Display(CategoryPart part, BuildPartDisplayContext context)
    {
        return Initialize<CategoryPartViewModel>("CategoryPart", model =>
        {
            model.Icon = part.Icon;
            model.ColorHex = part.ColorHex;
            model.SortOrder = part.SortOrder;
            model.TopicCount = part.TopicCount;
        }).Location("Detail", "Content:5");
    }

    public override IDisplayResult Edit(CategoryPart part, BuildPartEditorContext context)
    {
        return Initialize<CategoryPartViewModel>("CategoryPart_Edit", model =>
        {
            model.Icon = part.Icon;
            model.ColorHex = part.ColorHex;
            model.SortOrder = part.SortOrder;
        }).Location("Content:5");
    }

    public override async Task<IDisplayResult> UpdateAsync(CategoryPart part, UpdatePartEditorContext context)
    {
        var model = new CategoryPartViewModel();
        await context.Updater.TryUpdateModelAsync(model, Prefix);

        part.Icon = model.Icon;
        part.ColorHex = model.ColorHex;
        part.SortOrder = model.SortOrder;

        return Edit(part, context);
    }
}
