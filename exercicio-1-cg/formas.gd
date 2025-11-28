extends Node2D

func _ready():
	# Aguarda o primeiro frame para garantir que a viewport está carregada
	await get_tree().process_frame
	# Configura os polígonos com posicionamento centralizado
	setup_triangulo()
	setup_hexagono()
	setup_estrela()

func setup_triangulo():
	var triangulo = $Triangulo
	
	# Define os pontos do triângulo
	var pontos_triangulo = PackedVector2Array([
		Vector2(0, -100),
		Vector2(100, 100),
		Vector2(-100, 100)
	])
	triangulo.polygon = pontos_triangulo
	
	# Configura cores dos vértices (interpolação)
	triangulo.vertex_colors = PackedColorArray([
		Color.RED,
		Color.GREEN,
		Color.BLUE
	])
	
	# Configura textura
	var texture = load("res://texture.png")
	if texture:
		triangulo.texture = texture
		triangulo.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	else:
		texture = criar_textura_procedural()
		triangulo.texture = texture
		triangulo.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	
	# Adiciona contorno
	add_contorno(triangulo, pontos_triangulo, Color.WHITE)
	
	# POSICIONAMENTO CENTRALIZADO - 1ª coluna
	var viewport_size = get_viewport_rect().size
	triangulo.position = Vector2(viewport_size.x * 0.25, viewport_size.y * 0.5)
	
	# Adiciona área de colisão para detecção de clique
	add_area_colisao(triangulo, "triangulo")

func setup_hexagono():
	var hexagono = $Hexagono
	
	# Define os pontos do hexágono
	var pontos_hexagono = PackedVector2Array()
	var raio = 80
	var lados = 6
	
	for i in range(lados):
		var angulo = i * (2 * PI / lados)
		var ponto = Vector2(cos(angulo) * raio, sin(angulo) * raio)
		pontos_hexagono.append(ponto)
	
	hexagono.polygon = pontos_hexagono
	
	# Configura cores dos vértices
	hexagono.vertex_colors = PackedColorArray([
		Color.CYAN,
		Color.MAGENTA,
		Color.YELLOW,
		Color.ORANGE,
		Color.PURPLE,
		Color.PINK
	])
	
	# Configura textura
	var texture = load("res://texture.png")
	if texture:
		hexagono.texture = texture
		hexagono.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		hexagono.texture_scale = Vector2(0.5, 0.5)
	else:
		texture = criar_textura_procedural()
		hexagono.texture = texture
		hexagono.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		hexagono.texture_scale = Vector2(0.5, 0.5)
	
	# Adiciona contorno
	add_contorno(hexagono, pontos_hexagono, Color.WHITE)
	
	# POSICIONAMENTO CENTRALIZADO - 2ª coluna (centro)
	var viewport_size = get_viewport_rect().size
	hexagono.position = Vector2(viewport_size.x * 0.5, viewport_size.y * 0.5)
	
	# Adiciona área de colisão para detecção de clique
	add_area_colisao(hexagono, "hexagono")

func setup_estrela():
	var estrela = $Estrela
	
	# Define os pontos da estrela
	var pontos_estrela = PackedVector2Array()
	var raio_externo = 100
	var raio_interno = 40
	var pontas = 5
	
	for i in range(pontas * 2):
		var angulo = i * (PI / pontas)
		var raio = raio_externo if i % 2 == 0 else raio_interno
		var ponto = Vector2(cos(angulo) * raio, sin(angulo) * raio)
		pontos_estrela.append(ponto)
	
	estrela.polygon = pontos_estrela
	
	# Configura cores dos vértices
	var cores_estrela = PackedColorArray()
	for i in range(pontas * 2):
		var t = float(i) / (pontas * 2)
		cores_estrela.append(Color.from_hsv(t, 0.8, 1.0))
	
	estrela.vertex_colors = cores_estrela
	
	# Configura textura
	var texture = load("res://texture.png")
	if texture:
		estrela.texture = texture
		estrela.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		estrela.texture_scale = Vector2(0.3, 0.3)
	else:
		texture = criar_textura_procedural()
		estrela.texture = texture
		estrela.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		estrela.texture_scale = Vector2(0.3, 0.3)
	
	# Adiciona contorno
	add_contorno(estrela, pontos_estrela, Color.WHITE)
	
	# POSICIONAMENTO CENTRALIZADO - 3ª coluna
	var viewport_size = get_viewport_rect().size
	estrela.position = Vector2(viewport_size.x * 0.75, viewport_size.y * 0.5)
	
	# Adiciona área de colisão para detecção de clique
	add_area_colisao(estrela, "estrela")

func add_contorno(polygon_node: Polygon2D, pontos: PackedVector2Array, cor: Color):
	var line2d = Line2D.new()
	line2d.points = pontos
	line2d.closed = true
	line2d.width = 3.0
	line2d.default_color = cor
	line2d.z_index = 1
	
	polygon_node.add_child(line2d)

func add_area_colisao(polygon_node: Polygon2D, nome: String):
	var area = Area2D.new()
	var collision = CollisionPolygon2D.new()
	
	# Usa o mesmo polígono para a colisão
	collision.polygon = polygon_node.polygon
	
	area.add_child(collision)
	area.name = "Area_" + nome
	polygon_node.add_child(area)
	
	# Conecta o sinal de input
	area.input_event.connect(_on_polygon_input.bind(polygon_node))

func _on_polygon_input(viewport, event, shape_idx, polygon_node: Polygon2D):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			mudar_cores_polygon(polygon_node)

func mudar_cores_polygon(polygon: Polygon2D):
	var novas_cores = PackedColorArray()
	for i in range(polygon.vertex_colors.size()):
		novas_cores.append(Color.from_hsv(randf(), 0.8, 1.0))
	polygon.vertex_colors = novas_cores
	
	# Efeito visual de feedback
	polygon.modulate = Color(1.2, 1.2, 1.2)
	var tween = create_tween()
	tween.tween_property(polygon, "modulate", Color.WHITE, 0.2)

func criar_textura_procedural() -> ImageTexture:
	var image = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	
	for x in range(64):
		for y in range(64):
			var color = Color()
			if (x / 8 + y / 8) % 2 == 0:
				color = Color.from_hsv(x / 64.0, 0.7, 0.8)
			else:
				color = Color.from_hsv(y / 64.0, 0.7, 0.6)
			
			image.set_pixel(x, y, color)
	
	var texture = ImageTexture.create_from_image(image)
	return texture

# Função para redimensionar quando a janela for redimensionada
func _notification(what):
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_WM_SIZE_CHANGED:
		# Recalcula as posições quando a janela mudar de tamanho
		await get_tree().process_frame
		var viewport_size = get_viewport_rect().size
		$Triangulo.position = Vector2(viewport_size.x * 0.25, viewport_size.y * 0.5)
		$Hexagono.position = Vector2(viewport_size.x * 0.5, viewport_size.y * 0.5)
		$Estrela.position = Vector2(viewport_size.x * 0.75, viewport_size.y * 0.5)
