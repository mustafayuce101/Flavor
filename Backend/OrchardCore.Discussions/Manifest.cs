using OrchardCore.Modules.Manifest;

[assembly: Module(
    Name = "Discussions",
    Author = "Flavor Platform",
    Website = "https://flavor.app",
    Version = "1.0.0",
    Description = "Provides topic-based discussions with entries, moderation, and community features.",
    Dependencies = ["OrchardCore.Contents", "OrchardCore.Title"],
    Category = "Content Management"
)]
