extends Node
## Packs the painted plant picture for the game: test=plant_tool from=/path/plants.png
var main: Node
func _ready() -> void:
	var f := ""; for x in OS.get_cmdline_user_args(): if x.begins_with("from="): f = x.substr(5)
	var im := Image.load_from_file(f); im.convert(Image.FORMAT_RGBA8); im.generate_mipmaps(); var err := im.compress(Image.COMPRESS_S3TC, Image.COMPRESS_SOURCE_GENERIC); var h := FileAccess.open_compressed("res://art/plants.tex", FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD); h.store_var({"w": im.get_width(), "h": im.get_height(), "f": im.get_format(), "d": im.get_data()}); h.close(); print("plants ", im.get_size(), " format ", im.get_format(), " err ", err); get_tree().quit()
