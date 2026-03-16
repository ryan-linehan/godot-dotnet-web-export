using Godot;

public partial class RelicModal : Control
{
    private Label _nameLabel;
    private Label _descriptionLabel;
    private Button _closeButton;

    public override void _Ready()
    {
        _nameLabel = GetNode<Label>("Panel/VBoxContainer/RelicName");
        _descriptionLabel = GetNode<Label>("Panel/VBoxContainer/RelicDescription");
        _closeButton = GetNode<Button>("Panel/VBoxContainer/CloseButton");

        _closeButton.Pressed += Hide;
        EventBus.Instance.RelicModalRequested += ShowRelic;

        Visible = false;
    }

    private void ShowRelic(RelicData relic)
    {
        _nameLabel.Text = relic.Name;
        _descriptionLabel.Text = relic.Description;
        Visible = true;
    }
}
