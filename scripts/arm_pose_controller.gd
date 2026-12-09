extends Node
class_name ArmPoseController

# ==============================================================================
# ARM POSE CONTROLLER (Клиентский скрипт фиксации руки на 90 градусов)
# Реализует механику позы удержания предмета строго как в «99 Nights in the Forest»:
#  1. Как только игрок берет в руки ЛЮБОЙ предмет («Старый мешок», «Старый топор»,
#     «Саженец», «Бревно»):
#     - Правая рука (RightUpperArm / Right Arm / RightArmPivot) поднимается ровно
#       на 90 градусов вперед (строго горизонтально земле: rotation.x = -PI / 2).
#     - Персонаж держит и демонстрирует предмет прямо перед собой на вытянутой руке.
#     - Анимации ходьбы и бега туловища и ног продолжают работать нормально.
#  2. При деэкипировке предмета (руки пустые, активный слот = 0):
#     - Правая рука плавно опускается вниз и участвует в обычном шаге/покое.
#  3. При ударе топором (ЛКМ):
#     - Короткий рубящий выпад вперед прямо из горизонтальной позы на 90°
#       и возврат в исходное положение на 90°.
# ==============================================================================

const DEG_90_RAD: float = PI / 2.0 # +90.0 degrees = horizontal forward along -Z!

static func apply_right_arm_pose(
	delta: float,
	right_arm_pivot: Node3D,
	is_holding_any_item: bool,
	is_chopping: bool,
	chop_progress: float, # 0.0 .. 1.0
	is_moving: bool,
	walk_cycle: float,
	is_in_air: bool
) -> void:
	if not right_arm_pivot:
		return

	if is_chopping:
		# Короткий рубящий выпад вперед прямо из горизонтальной позы на 90° и возврат
		var swing_offset = -sin(chop_progress * PI) * deg_to_rad(45.0)
		right_arm_pivot.rotation.x = DEG_90_RAD + swing_offset
		right_arm_pivot.rotation.y = lerp_angle(right_arm_pivot.rotation.y, deg_to_rad(8.0), delta * 15.0)
		right_arm_pivot.rotation.z = deg_to_rad(-8.0)
	elif is_holding_any_item:
		# Рука строго на 90 градусов вперед (горизонтально земле), демонстрируя предмет
		right_arm_pivot.rotation.x = lerp_angle(right_arm_pivot.rotation.x, DEG_90_RAD, delta * 18.0)
		right_arm_pivot.rotation.y = lerp_angle(right_arm_pivot.rotation.y, 0.0, delta * 18.0)
		right_arm_pivot.rotation.z = lerp_angle(right_arm_pivot.rotation.z, 0.0, delta * 18.0)
	else:
		# Руки пустые (предмет не выбран): рука плавно опускается вниз и участвует в ходьбе/прыжке
		if is_in_air:
			# В прыжке руки поднимаются вверх и вперед (+130°), как в Roblox R6!
			right_arm_pivot.rotation.x = lerp_angle(right_arm_pivot.rotation.x, deg_to_rad(130.0), delta * 12.0)
			right_arm_pivot.rotation.z = lerp_angle(right_arm_pivot.rotation.z, deg_to_rad(15.0), delta * 12.0)
		elif is_moving:
			var swing = sin(walk_cycle) * 0.65
			right_arm_pivot.rotation.x = swing * 0.5
			right_arm_pivot.rotation.z = lerp_angle(right_arm_pivot.rotation.z, 0.0, delta * 12.0)
		else:
			right_arm_pivot.rotation.x = lerp_angle(right_arm_pivot.rotation.x, 0.0, delta * 10.0)
			right_arm_pivot.rotation.z = lerp_angle(right_arm_pivot.rotation.z, 0.0, delta * 12.0)
			
		right_arm_pivot.rotation.y = lerp_angle(right_arm_pivot.rotation.y, 0.0, delta * 12.0)
