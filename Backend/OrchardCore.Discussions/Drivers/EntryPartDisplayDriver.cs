using OrchardCore.ContentManagement.Display.ContentDisplay;
using OrchardCore.ContentManagement.Display.Models;
using OrchardCore.Discussions.Models;
using OrchardCore.Discussions.ViewModels;
using OrchardCore.DisplayManagement.Views;

namespace OrchardCore.Discussions.Drivers;

/// <summary>
/// Display driver for EntryPart — renders edit/display views in the admin panel.
/// Moderators can edit entry content, change moderation status, and view vote counts.
/// </summary>
public sealed class EntryPartDisplayDriver : ContentPartDisplayDriver<EntryPart>
{
    public override IDisplayResult Display(EntryPart part, BuildPartDisplayContext context)
    {
        return Initialize<EntryPartViewModel>("EntryPart", model =>
        {
            model.TopicId = part.TopicId;
            model.Body = part.Body;
            model.Upvotes = part.Upvotes;
            model.Downvotes = part.Downvotes;
            model.EntryNumber = part.EntryNumber;
            model.ModerationStatus = part.ModerationStatus;
        }).Location("Detail", "Content:5");
    }

    public override IDisplayResult Edit(EntryPart part, BuildPartEditorContext context)
    {
        return Initialize<EntryPartViewModel>("EntryPart_Edit", model =>
        {
            model.TopicId = part.TopicId;
            model.Body = part.Body;
            model.ModerationStatus = part.ModerationStatus;
        }).Location("Content:5");
    }

    public override async Task<IDisplayResult> UpdateAsync(EntryPart part, UpdatePartEditorContext context)
    {
        var model = new EntryPartViewModel();
        await context.Updater.TryUpdateModelAsync(model, Prefix);

        part.TopicId = model.TopicId;
        part.Body = model.Body;
        part.ModerationStatus = model.ModerationStatus;

        return Edit(part, context);
    }
}
