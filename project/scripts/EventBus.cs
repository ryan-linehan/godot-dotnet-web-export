using Godot;

public partial class EventBus : Node
{
    [Signal]
    public delegate void RelicModalRequestedEventHandler(RelicData relic);

    public static EventBus Instance { get; private set; }

    public override void _Ready()
    {
        Instance = this;
    }
}
