@tool
extends EditorInspectorPlugin

var undo_redo: EditorUndoRedoManager

func _can_handle(object: Object) -> bool:
    return object is Node2D and _find_marker(object) != null

func _parse_begin(object: Object) -> void:
    if _find_marker(object):
        add_custom_control(_build_row(_find_marker(object)))


func _find_marker(node: Node) -> Rotator:
    if node == null:
        return null
    for c in node.get_children():
        if c is Rotator:
            return c
    return null

# this func is slop code. replace later
func _build_row(marker: Rotator) -> Control:
    var row := HBoxContainer.new()

    var label := Label.new()
    label.text = "Direction"
    label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    row.add_child(label)

    var opt := OptionButton.new()
    opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    for n in Rotator.Direction.keys():
        opt.add_item(n.capitalize())
    opt.selected = marker.direction
    row.add_child(opt)

    opt.item_selected.connect(func(i: int) -> void:
        undo_redo.create_action("Set Direction", UndoRedo.MERGE_DISABLE, marker)
        undo_redo.add_do_property(marker, "direction", i)
        undo_redo.add_undo_property(marker, "direction", marker.direction)
        undo_redo.commit_action()
    )
    return row