extends XRCamera3D

## Altura mínima para aceptar la calibración de pie.
@export var minimum_calibration_height: float = 0.8

## Por debajo de este porcentaje de la altura calibrada se considera
## que el jugador está sentado o agachado.
@export_range(0.5, 0.95, 0.01) var standing_threshold: float = 0.82

var calibrated_standing_height: float = 0.0
var is_calibrated: bool = false

var status_label: Label
var calibration_button: Button


func _ready() -> void:
	_create_calibration_ui()
	status_label.text = "Calibración necesaria: ponte de pie y pulsa el botón."
	calibration_button.pressed.connect(_calibrate_camera)


func _process(_delta: float) -> void:
	if not is_calibrated:
		return

	var current_height: float = position.y

	if current_height < 0.1:
		status_label.text = "Seguimiento de altura no disponible. Comprueba el seguimiento XR."
		return

	if current_height >= calibrated_standing_height * standing_threshold:
		status_label.text = "Estado detectado: DE PIE"
	else:
		status_label.text = "Estado detectado: SENTADO o AGACHADO"


func _create_calibration_ui() -> void:
	var canvas := CanvasLayer.new()
	canvas.name = "CalibracionUI"
	add_child(canvas)

	var panel := PanelContainer.new()
	panel.position = Vector2(24, 24)
	panel.custom_minimum_size = Vector2(440, 120)
	canvas.add_child(panel)

	var layout := VBoxContainer.new()
	panel.add_child(layout)

	status_label = Label.new()
	status_label.text = "Esperando calibración..."
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(status_label)

	calibration_button = Button.new()
	calibration_button.text = "Calibrar estando de pie"
	layout.add_child(calibration_button)


func _calibrate_camera() -> void:
	var measured_height: float = position.y

	if measured_height < minimum_calibration_height:
		status_label.text = "No se pudo calibrar: no se detecta una altura de pie válida. Comprueba el seguimiento XR y la referencia a nivel del suelo."
		return

	calibrated_standing_height = measured_height
	is_calibrated = true
	status_label.text = "Cámara calibrada. Ahora puedes agacharte para probar la detección."
