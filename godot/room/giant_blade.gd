class_name GiantBlade
extends GiantFan
## The katana grows into a huge blade of lightning for one swing.


func _light() -> Color:
	return Electric.BLUE


func _paint(hand: Vector2, way: Vector2, tall: float, _size: float, fade: float) -> void:
	var side := way.orthogonal()
	for layer: Array in [[17.0, Color(Electric.BLUE, 0.2)], [12.0, Color(Electric.BLUE, 0.45)], [8.0, Color("bfe6ff")], [3.4, Color.WHITE]]:
		var wide: float = layer[0] * clampf(tall / 90.0, 0.05, 1.0)
		var shade: Color = layer[1]
		shade.a *= fade
		draw_colored_polygon(PackedVector2Array([hand - side * wide * 0.55, hand + way * tall * 0.86 - side * wide, hand + way * (tall + wide), hand + way * tall * 0.8 + side * wide * 0.7, hand + side * wide * 0.55]), shade)
	var beat := int(_age * 24.0) * 7
	for i in 3:
		Electric.draw(self, Electric.arc(hand + way * tall * 0.25 * i, hand + way * tall * (0.4 + 0.3 * i), 13.0, beat + i, 4), 1.3, fade)
