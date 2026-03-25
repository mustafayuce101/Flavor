using OrchardCore.ContentManagement.Display.ContentDisplay;
using OrchardCore.ContentManagement.Display.Models;
using OrchardCore.Discussions.Models;
using OrchardCore.Discussions.ViewModels;
using OrchardCore.DisplayManagement.Views;

namespace OrchardCore.Discussions.Drivers;

/// <summary>
/// Display driver for TopicPart — renders edit/display views in the admin panel.
/// This is how CMS administrators can edit topic properties like category, status, and pinning.
/// </summary>
public sealed class TopicPartDisplayDriver : ContentPartDisplayDriver<TopicPart>
{
    public override IDisplayResult Display(TopicPart part, BuildPartDisplayContext context)
    {
        return Initialize<TopicPartViewModel>("TopicPart", model =>
        {
            model.CategoryId = part.CategoryId;
            model.IsOpen = part.IsOpen;
            model.IsPinned = part.IsPinned;
            model.EntryCount = part.EntryCount;
            model.ViewCount = part.ViewCount;
            model.ModerationStatus = part.ModerationStatus;
        }).Location("Detail", "Content:5");
    }

    public override IDisplayResult Edit(TopicPart part, BuildPartEditorContext context)
    {
        return Initialize<TopicPartViewModel>("TopicPart_Edit", model =>
        {
            model.CategoryId = part.CategoryId;
            model.IsOpen = part.IsOpen;
            model.IsPinned = part.IsPinned;
            model.ModerationStatus = part.ModerationStatus;
        }).Location("Content:5");
    }

    public override async Task<IDisplayResult> UpdateAsync(TopicPart part, UpdatePartEditorContext context)
    {
        var model = new TopicPartViewModel();
        await context.Updater.TryUpdateModelAsync(model, Prefix);

        part.CategoryId = model.CategoryId;
        part.IsOpen = model.IsOpen;
        part.IsPinned = model.IsPinned;
        part.ModerationStatus = model.ModerationStatus;

        return Edit(part, context);
    }
}
