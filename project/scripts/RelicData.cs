using Godot;

[GlobalClass]
public partial class RelicData : Resource
{
    [Export] public string Name { get; set; } = "";
    [Export(PropertyHint.MultilineText)] public string Description { get; set; } = "";
}
