extends Node3D

const PLAYER = preload("res://scripts/player.gd")
const JOY = preload("res://scripts/joystick.gd")

var player: CharacterBody3D
var ui: CanvasLayer
var menu_root: Control
var settings_root: Control
var hud_root: Control
var dialogue_root: PanelContainer
var dialogue_label: Label
var dialogue_timer := 0.0
var dialogue_full_text := ""
var dialogue_chars := 0
var dialogue_active := false
var speaking_npc: Node3D
var speaking_npc_index := -1
var current_language := "az"
var quality_level := 1
var current_dialogue := 0
var world_lights: Array[DirectionalLight3D] = []
var environment_node: WorldEnvironment
var shop_labels: Array[String] = []
var npc_nodes: Array[Node3D] = []
var menu_camera: Camera3D
var tts_voice_id := ""
var tts_available := false
var game_mode := "story"
var cash := 100.0
var bakikart_balance := 0.0
var cash_label: Label
var transit_label: Label
var mode_root: Control
var transit_root: Control
var metro_train: Node3D
var train_progress := 0.0
var train_direction := 1.0
var wandering_npcs: Array[Node3D] = []
var voice_profiles := {
    "RƏŞAD": {"pitch": 0.88, "rate": 0.94},
    "KAMAL": {"pitch": 1.04, "rate": 1.00},
    "MURAD": {"pitch": 0.82, "rate": 0.91}
}
const VOICE_LINES_AZ := [
    "Salam, Kamal. Səhər-səhər nə əcəb gəlmisən?",
    "Salam, Rəşad. Yeni bir başlanğıc etmək istəyirəm.",
    "Onda əvvəlcə bu maşına baxaq. Sonra sənə bir işdən danışaram."
]

const TEXTS = {
 "az": {"play":"OYUNA BAŞLA", "settings":"PARAMETRLƏR", "quit":"ÇIXIŞ", "story":"HEKAYƏ MODU", "free":"SƏRBƏST MOD", "mode_title":"OYUN MODUNU SEÇ", "cash":"Pul", "card":"BakıKart", "topup":"KARTA 5 AZN YÜKLƏ", "board":"QATARA MİN / SƏYAHƏT ET", "close":"BAĞLA", "pickup":"Pul tapıldı", "back":"GERİ", "language":"Oyun dili", "quality":"Qrafika keyfiyyəti", "low":"Aşağı", "medium":"Orta", "high":"Yüksək", "controls":"İdarəetmə", "move":"Hərəkət", "run":"QAÇ", "jump":"TULLAN", "interact":"QARŞILIQLI ƏLAQƏ", "mission":"Missiya 1: Yeni başlanğıc", "hint":"Rəşadın qarajına yaxınlaş və danış", "shops":"Yaxınlıqdakı yerlər", "barber":"Bərbər", "garage":"Avtomobil qarajı", "market":"Mini market", "resume":"DAVAM ET", "menu":"ANA MENYU", "caption":"Altyazı dili", "voice":"Danışıq dili: Azərbaycan dili"},
 "en": {"play":"START GAME", "settings":"SETTINGS", "quit":"EXIT", "story":"STORY MODE", "free":"FREE ROAM", "mode_title":"CHOOSE GAME MODE", "cash":"Cash", "card":"BakuCard", "topup":"TOP UP 5 AZN", "board":"BOARD TRAIN / TRAVEL", "close":"CLOSE", "pickup":"Money collected", "back":"BACK", "language":"Game language", "quality":"Graphics quality", "low":"Low", "medium":"Medium", "high":"High", "controls":"Controls", "move":"Move", "run":"RUN", "jump":"JUMP", "interact":"INTERACT", "mission":"Mission 1: A New Beginning", "hint":"Approach Rashad's garage and talk", "shops":"Nearby places", "barber":"Barber", "garage":"Car garage", "market":"Mini market", "resume":"RESUME", "menu":"MAIN MENU", "caption":"Subtitle language", "voice":"Spoken language: Azerbaijani"},
 "tr": {"play":"OYUNA BAŞLA", "settings":"AYARLAR", "quit":"ÇIKIŞ", "story":"HİKÂYE MODU", "free":"SERBEST MOD", "mode_title":"OYUN MODUNU SEÇ", "cash":"Para", "card":"BakıKart", "topup":"KARTA 5 AZN YÜKLE", "board":"TRENE BİN / YOLCULUK ET", "close":"KAPAT", "pickup":"Para bulundu", "back":"GERİ", "language":"Oyun dili", "quality":"Grafik kalitesi", "low":"Düşük", "medium":"Orta", "high":"Yüksek", "controls":"Kontroller", "move":"Hareket", "run":"KOŞ", "jump":"ZIPLA", "interact":"ETKİLEŞİM", "mission":"Görev 1: Yeni başlangıç", "hint":"Reşad'ın garajına yaklaş ve konuş", "shops":"Yakındaki yerler", "barber":"Berber", "garage":"Oto tamir garajı", "market":"Mini market", "resume":"DEVAM ET", "menu":"ANA MENÜ", "caption":"Altyazı dili", "voice":"Konuşma dili: Azerbaycanca"},
 "ru": {"play":"НАЧАТЬ ИГРУ", "settings":"НАСТРОЙКИ", "quit":"ВЫХОД", "story":"СЮЖЕТНЫЙ РЕЖИМ", "free":"СВОБОДНЫЙ РЕЖИМ", "mode_title":"ВЫБЕРИТЕ РЕЖИМ", "cash":"Деньги", "card":"BakıKart", "topup":"ПОПОЛНИТЬ НА 5 AZN", "board":"СЕСТЬ В ПОЕЗД / ЕХАТЬ", "close":"ЗАКРЫТЬ", "pickup":"Деньги найдены", "back":"НАЗАД", "language":"Язык игры", "quality":"Качество графики", "low":"Низкое", "medium":"Среднее", "high":"Высокое", "controls":"Управление", "move":"Движение", "run":"БЕГ", "jump":"ПРЫЖОК", "interact":"ВЗАИМОДЕЙСТВИЕ", "mission":"Задание 1: Новое начало", "hint":"Подойдите к гаражу Рашада и поговорите", "shops":"Места поблизости", "barber":"Парикмахерская", "garage":"Автосервис", "market":"Мини-маркет", "resume":"ПРОДОЛЖИТЬ", "menu":"ГЛАВНОЕ МЕНЮ", "caption":"Язык субтитров", "voice":"Язык речи: азербайджанский"}
}

const DIALOGUES = [
 {"az":"Salam, Kamal. Səhər-səhər nə əcəb gəlmisən?", "en":"Hello, Kamal. What brings you here so early?", "tr":"Selam Kamal. Bu saatte buraya nasıl geldin?", "ru":"Привет, Камал. Что привело тебя так рано?"},
 {"az":"Salam, Rəşad. Yeni bir başlanğıc etmək istəyirəm.", "en":"Hi, Rashad. I want to make a fresh start.", "tr":"Selam Reşad. Yeni bir başlangıç yapmak istiyorum.", "ru":"Привет, Рашад. Я хочу начать всё заново."},
 {"az":"Onda əvvəlcə bu maşına baxaq. Sonra sənə bir işdən danışaram.", "en":"Then let's look at this car first. After that, I'll tell you about a job.", "tr":"Öyleyse önce şu arabaya bakalım. Sonra sana bir işten bahsederim.", "ru":"Тогда сначала посмотрим эту машину. Потом я расскажу тебе о работе."}
]

func _ready() -> void:
    _inputs()
    _setup_voice()
    _world()
    player = CharacterBody3D.new()
    player.set_script(PLAYER)
    player.position = Vector3(0, 1, 20)
    add_child(player)
    player.visible = false
    _create_npc("Rəşad", Vector3(-5, 0, -8), Color(0.55, 0.22, 0.12))
    _create_npc("Kassir", Vector3(13, 0, -21), Color(0.12, 0.36, 0.25))
    # Three story characters are visible in the title-screen scene.
    _create_npc("Kamal", Vector3(-5.5, 0, 13), Color(0.12, 0.28, 0.48))
    _create_npc("Murad", Vector3(0, 0, 11), Color(0.18, 0.20, 0.25))
    _create_npc("RashadMenu", Vector3(5.5, 0, 13), Color(0.55, 0.22, 0.12))
    npc_nodes[-3].rotation.y = -0.25
    npc_nodes[-2].rotation.y = 0.0
    npc_nodes[-1].rotation.y = 0.25
    menu_camera = Camera3D.new()
    menu_camera.position = Vector3(0, 7.5, 39)
    menu_camera.look_at(Vector3(0, 2, 0), Vector3.UP)
    add_child(menu_camera)
    menu_camera.make_current()
    _create_ui()
    _show_main_menu()

func _inputs() -> void:
    for pair in [["forward", KEY_W], ["back", KEY_S], ["left", KEY_A], ["right", KEY_D], ["run", KEY_SHIFT], ["jump", KEY_SPACE], ["interact", KEY_E]]:
        if not InputMap.has_action(pair[0]): InputMap.add_action(pair[0])
        var ev := InputEventKey.new()
        ev.physical_keycode = pair[1]
        InputMap.action_add_event(pair[0], ev)

func _mat(color: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = 0.88
    return m

func _box(pos: Vector3, size: Vector3, color: Color, solid := true, parent: Node = self) -> Node3D:
    var mesh_node := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_node.mesh = mesh
    mesh_node.position = pos
    mesh_node.material_override = _mat(color)
    parent.add_child(mesh_node)
    if solid:
        var body := StaticBody3D.new()
        body.position = pos
        var collision := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = size
        collision.shape = shape
        body.add_child(collision)
        parent.add_child(body)
    return mesh_node

func _building(pos: Vector3, size: Vector3, color: Color, shop := false) -> void:
    _box(pos + Vector3(0, size.y / 2, 0), size, color)
    _box(pos + Vector3(0, size.y + 0.12, 0), Vector3(size.x + 0.2, 0.24, size.z + 0.2), color.darkened(0.22))
    var floors := int(max(2, size.y / 3.0))
    for y in range(floors):
        for x in range(2):
            _box(pos + Vector3(-size.x * 0.25 + x * size.x * 0.5, 1.5 + y * 2.6, -size.z * 0.501), Vector3(1.0, 1.1, 0.06), Color(0.10, 0.20, 0.28), false)
    if shop:
        _box(pos + Vector3(0, 2.2, -size.z * 0.51), Vector3(size.x * 0.72, 0.55, 0.08), Color(0.10, 0.38, 0.24), false)

func _tree(pos: Vector3) -> void:
    _box(pos + Vector3(0, 1.0, 0), Vector3(0.38, 2.0, 0.38), Color(0.28, 0.17, 0.10))
    var crown := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 1.25
    sphere.height = 2.5
    crown.mesh = sphere
    crown.position = pos + Vector3(0, 2.65, 0)
    crown.material_override = _mat(Color(0.14, 0.34, 0.16))
    add_child(crown)
    var trunk_body := StaticBody3D.new()
    trunk_body.position = pos + Vector3(0, 1, 0)
    var trunk_col := CollisionShape3D.new()
    var trunk_shape := CylinderShape3D.new()
    trunk_shape.radius = 0.28
    trunk_shape.height = 2.0
    trunk_col.shape = trunk_shape
    trunk_body.add_child(trunk_col)
    add_child(trunk_body)

func _world() -> void:
    environment_node = WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.72, 0.78, 0.88)
    env.ambient_light_energy = 0.72
    environment_node.environment = env
    add_child(environment_node)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-45, -30, 0)
    sun.shadow_enabled = false
    add_child(sun)
    world_lights.append(sun)
    _box(Vector3(0, -0.3, 0), Vector3(100, 0.5, 100), Color(0.30, 0.39, 0.28))
    _box(Vector3(0, -0.02, 0), Vector3(12, 0.12, 90), Color(0.12, 0.13, 0.15), false)
    _box(Vector3(0, 0, 0), Vector3(90, 0.13, 10), Color(0.14, 0.15, 0.17), false)
    _box(Vector3(-7.2, 0.08, 0), Vector3(2.2, 0.28, 90), Color(0.55, 0.53, 0.48))
    _box(Vector3(7.2, 0.08, 0), Vector3(2.2, 0.28, 90), Color(0.55, 0.53, 0.48))
    for z in range(-40, 45, 8): _box(Vector3(0, 0.07, z), Vector3(0.18, 0.025, 3.5), Color(0.9, 0.84, 0.58), false)
    _building(Vector3(-15, 0, -20), Vector3(10, 10, 13), Color(0.72, 0.62, 0.48))
    _building(Vector3(16, 0, -19), Vector3(12, 14, 14), Color(0.82, 0.78, 0.67), true)
    _building(Vector3(-17, 0, 3), Vector3(11, 8, 12), Color(0.68, 0.72, 0.70))
    _building(Vector3(17, 0, 5), Vector3(13, 11, 13), Color(0.76, 0.66, 0.54))
    _building(Vector3(-16, 0, 27), Vector3(12, 13, 13), Color(0.80, 0.74, 0.63))
    _building(Vector3(17, 0, 29), Vector3(12, 9, 12), Color(0.70, 0.67, 0.62))
    # A small, deliberate set of landmarks keeps the prototype lighter than a map full of shops.
    _building(Vector3(-7, 0, -12), Vector3(6, 5, 7), Color(0.67, 0.56, 0.43), true) # barber
    _building(Vector3(8, 0, 13), Vector3(7, 5, 7), Color(0.58, 0.62, 0.66), true) # garage
    for pos in [Vector3(-10, 0, -8), Vector3(11, 0, -7), Vector3(-10, 0, 17), Vector3(11, 0, 19)]: _tree(pos)
    _box(Vector3(0, 0.5, -30), Vector3(8, 1, 2), Color(0.22, 0.28, 0.34), true) # metro sign base
    _build_metro()
    _build_cash_pickups()
    _build_train()
    _spawn_city_pedestrians()

func _refresh_money_hud() -> void:
    if is_instance_valid(cash_label):
        cash_label.text = _t("cash") + ": $" + str(snapped(cash, 0.01))
    if is_instance_valid(transit_label):
        transit_label.text = _t("card") + ": " + str(snapped(bakikart_balance, 0.01)) + " AZN"

func _build_cash_pickups() -> void:
    var spots: Array = [
        [Vector3(-4, 0.65, 8), 5.0], [Vector3(5, 0.65, -2), 10.0],
        [Vector3(-12, 0.65, -24), 20.0], [Vector3(12, 0.65, 22), 50.0],
        [Vector3(0, 0.65, -27), 15.0]
    ]
    for spot in spots:
        var area := Area3D.new()
        area.position = spot[0]
        var coin := MeshInstance3D.new()
        var coin_mesh := CylinderMesh.new()
        coin_mesh.top_radius = 0.28
        coin_mesh.bottom_radius = 0.28
        coin_mesh.height = 0.06
        coin.mesh = coin_mesh
        coin.material_override = _mat(Color(0.95, 0.75, 0.18))
        area.add_child(coin)
        var col := CollisionShape3D.new()
        var shape := SphereShape3D.new()
        shape.radius = 0.9
        col.shape = shape
        area.add_child(col)
        area.set_meta("value", float(spot[1]))
        area.body_entered.connect(_on_cash_pickup.bind(area))
        add_child(area)

func _on_cash_pickup(body: Node3D, pickup: Area3D) -> void:
    if body != player or not pickup.visible: return
    cash += float(pickup.get_meta("value"))
    pickup.visible = false
    pickup.set_deferred("monitoring", false)
    _refresh_money_hud()
    _show_notice(_t("pickup") + ": +$" + str(pickup.get_meta("value")))

func _build_metro() -> void:
    _building(Vector3(-4, 0, -34), Vector3(13, 4, 8), Color(0.24, 0.30, 0.38), true)
    _box(Vector3(-4, 0.18, -28), Vector3(16, 0.22, 5), Color(0.32, 0.34, 0.36), true)
    _box(Vector3(-4, 2.8, -34), Vector3(7, 0.55, 0.16), Color(0.08, 0.24, 0.46), false)
    var sign := Label3D.new()
    sign.text = "METRO  •  BAKIKART"
    sign.position = Vector3(-4, 3.25, -29.7)
    sign.font_size = 42
    add_child(sign)
    _box(Vector3(5.0, 1.0, -29.2), Vector3(0.75, 1.8, 0.55), Color(0.10, 0.36, 0.30), true)
    var kiosk_label := Label3D.new()
    kiosk_label.text = "BAKIKART"
    kiosk_label.position = Vector3(5.0, 2.15, -28.85)
    kiosk_label.font_size = 28
    add_child(kiosk_label)

func _build_train() -> void:
    metro_train = Node3D.new()
    metro_train.position = Vector3(-18, 0.5, -26)
    add_child(metro_train)
    for i in range(3):
        _box(Vector3(float(i) * 4.2, 1.2, 0), Vector3(3.9, 2.3, 2.4), Color(0.72, 0.76, 0.80), false, metro_train)
        _box(Vector3(float(i) * 4.2, 1.25, -1.22), Vector3(2.7, 0.9, 0.05), Color(0.10, 0.22, 0.32), false, metro_train)

func _spawn_city_pedestrians() -> void:
    for i in range(6):
        var p := Vector3(-13.0 + float(i) * 5.0, 0, -4.0 + float(i % 3) * 7.0)
        _create_npc("Sakin_" + str(i + 1), p, [Color(0.35,0.22,0.16), Color(0.18,0.30,0.42), Color(0.34,0.36,0.22)][i % 3])
        var npc := npc_nodes[-1]
        npc.set_meta("walker", true)
        npc.set_meta("walk_phase", float(i) * 1.7)
        npc.set_meta("walk_speed", 0.65 + float(i % 3) * 0.18)
        npc.set_meta("walk_origin", p)
        wandering_npcs.append(npc)

func _show_notice(message: String) -> void:
    var note := Label.new()
    note.text = message
    note.position = Vector2(360, 155)
    note.add_theme_font_size_override("font_size", 22)
    note.add_theme_color_override("font_color", Color(1.0, 0.86, 0.36))
    hud_root.add_child(note)
    get_tree().create_timer(2.2).timeout.connect(func():
        if is_instance_valid(note): note.queue_free()
    )

func _open_transit_menu() -> void:
    if not hud_root.visible: return
    if player.global_position.distance_to(Vector3(5.0, 0.0, -29.2)) > 12.0:
        _show_notice("BakıKart terminalı üçün metro stansiyasına yaxınlaş.")
        return
    if is_instance_valid(transit_root): transit_root.queue_free()
    transit_root = Control.new()
    transit_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    hud_root.add_child(transit_root)
    var bg := ColorRect.new()
    bg.color = Color(0.01, 0.025, 0.045, 0.94)
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    transit_root.add_child(bg)
    var title := Label.new()
    title.text = "BAKIKART  •  METRO"
    title.position = Vector2(60, 80)
    title.add_theme_font_size_override("font_size", 30)
    transit_root.add_child(title)
    var balance := Label.new()
    balance.text = _t("cash") + ": $" + str(snapped(cash, 0.01)) + "     " + _t("card") + ": " + str(snapped(bakikart_balance, 0.01)) + " AZN"
    balance.position = Vector2(60, 145)
    balance.add_theme_font_size_override("font_size", 20)
    transit_root.add_child(balance)
    _button(transit_root, _t("topup"), Vector2(60, 220), Vector2(330, 58), func():
        if cash >= 5.0:
            cash -= 5.0
            bakikart_balance += 5.0
            _refresh_money_hud()
            balance.text = _t("cash") + ": $" + str(snapped(cash, 0.01)) + "     " + _t("card") + ": " + str(snapped(bakikart_balance, 0.01)) + " AZN"
        else:
            _show_notice("Kifayət qədər pul yoxdur.")
    )
    _button(transit_root, _t("board"), Vector2(60, 300), Vector2(330, 58), func():
        if player.global_position.distance_to(Vector3(-4.0, 0.0, -28.0)) > 16.0:
            _show_notice("Qatara minmək üçün platformaya yaxınlaş.")
        elif bakikart_balance >= 0.50:
            bakikart_balance -= 0.50
            _refresh_money_hud()
            player.position = Vector3(24, 1, -18)
            _show_notice("Metro ilə növbəti stansiyaya çatdın.")
            transit_root.queue_free()
        else:
            _show_notice("Əvvəlcə BakıKart-a pul yüklə.")
    )
    _button(transit_root, _t("close"), Vector2(60, 390), Vector2(220, 52), func(): transit_root.queue_free())

func _create_npc(npc_name: String, pos: Vector3, color: Color) -> void:
    var npc := Node3D.new()
    npc.name = npc_name
    npc.position = pos
    add_child(npc)
    var body := StaticBody3D.new()
    npc.add_child(body)
    var col := CollisionShape3D.new()
    var capsule_shape := CapsuleShape3D.new()
    capsule_shape.radius = 0.42
    capsule_shape.height = 1.8
    col.shape = capsule_shape
    col.position.y = 0.9
    body.add_child(col)
    var torso := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.4
    capsule.height = 1.55
    torso.mesh = capsule
    torso.position.y = 0.9
    torso.material_override = _mat(color)
    npc.add_child(torso)
    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.28
    head_mesh.height = 0.56
    head.mesh = head_mesh
    head.position.y = 1.85
    head.material_override = _mat(Color(0.72, 0.54, 0.40))
    npc.add_child(head)
    var mouth := MeshInstance3D.new()
    var mouth_mesh := BoxMesh.new()
    mouth_mesh.size = Vector3(0.13, 0.035, 0.025)
    mouth.mesh = mouth_mesh
    mouth.position = Vector3(0, 1.83, -0.265)
    mouth.material_override = _mat(Color(0.16, 0.06, 0.05))
    npc.add_child(mouth)
    npc.set_meta("mouth", mouth)
    npc.set_meta("torso", torso)
    npc.set_meta("head", head)
    # Eyes and eyebrows make the simple prototype faces more readable.
    for side in [-1.0, 1.0]:
        var eye := MeshInstance3D.new()
        var eye_mesh := SphereMesh.new()
        eye_mesh.radius = 0.035
        eye_mesh.height = 0.07
        eye.mesh = eye_mesh
        eye.position = Vector3(0.095 * side, 1.91, -0.238)
        eye.material_override = _mat(Color(0.035, 0.03, 0.025))
        npc.add_child(eye)
        var brow := MeshInstance3D.new()
        var brow_mesh := BoxMesh.new()
        brow_mesh.size = Vector3(0.09, 0.018, 0.025)
        brow.mesh = brow_mesh
        brow.position = Vector3(0.095 * side, 1.985, -0.245)
        brow.material_override = _mat(Color(0.16, 0.10, 0.07))
        npc.add_child(brow)
        if side < 0:
            npc.set_meta("brow_left", brow)
        else:
            npc.set_meta("brow_right", brow)
    var arms: Array[MeshInstance3D] = []
    for side in [-1.0, 1.0]:
        var arm := MeshInstance3D.new()
        var arm_mesh := CapsuleMesh.new()
        arm_mesh.radius = 0.12
        arm_mesh.height = 0.85
        arm.mesh = arm_mesh
        arm.position = Vector3(0.46 * side, 0.94, 0)
        arm.rotation.z = -0.12 * side
        arm.material_override = _mat(color.darkened(0.08))
        npc.add_child(arm)
        arms.append(arm)
    npc.set_meta("arms", arms)
    npc_nodes.append(npc)

func _create_ui() -> void:
    ui = CanvasLayer.new()
    add_child(ui)
    menu_root = Control.new()
    menu_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ui.add_child(menu_root)
    settings_root = Control.new()
    settings_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    settings_root.visible = false
    ui.add_child(settings_root)
    hud_root = Control.new()
    hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    hud_root.visible = false
    ui.add_child(hud_root)
    _build_hud()
    _build_dialogue_panel()

func _button(parent: Control, caption: String, pos: Vector2, size: Vector2, callback: Callable) -> Button:
    var b := Button.new()
    b.text = caption
    b.position = pos
    b.size = size
    b.add_theme_font_size_override("font_size", 18)
    b.add_theme_color_override("font_color", Color(0.95, 0.96, 1))
    b.add_theme_color_override("font_hover_color", Color(1, 0.82, 0.42))
    b.pressed.connect(callback)
    parent.add_child(b)
    return b

func _show_main_menu() -> void:
    if tts_available:
        DisplayServer.tts_stop()
    menu_root.visible = true
    settings_root.visible = false
    hud_root.visible = false
    player.visible = false
    for child in menu_root.get_children(): child.queue_free()
    var shade := ColorRect.new()
    shade.color = Color(0.015, 0.025, 0.045, 0.78)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    menu_root.add_child(shade)
    var title := Label.new()
    title.text = "BAKU LIFE SIMULATOR"
    title.position = Vector2(55, 65)
    title.add_theme_font_size_override("font_size", 42)
    title.add_theme_color_override("font_color", Color(0.96, 0.83, 0.56))
    menu_root.add_child(title)
    var sub := Label.new()
    sub.text = "SHADOWS OF BAKU  •  STORY MODE"
    sub.position = Vector2(60, 118)
    sub.add_theme_font_size_override("font_size", 18)
    sub.add_theme_color_override("font_color", Color(0.83, 0.88, 0.94))
    menu_root.add_child(sub)
    var cast := Label.new()
    cast.text = "KAMAL       RƏŞAD       MURAD"
    cast.position = Vector2(65, 250)
    cast.add_theme_font_size_override("font_size", 22)
    cast.add_theme_color_override("font_color", Color(0.96, 0.9, 0.78))
    menu_root.add_child(cast)
    var desc := Label.new()
    desc.text = "BAKI • HƏYAT • SEÇİMLƏR • HEKAYƏ"
    desc.position = Vector2(65, 295)
    desc.add_theme_font_size_override("font_size", 16)
    menu_root.add_child(desc)
    _button(menu_root, _t("play"), Vector2(65, 390), Vector2(270, 55), _start_game)
    _button(menu_root, _t("settings"), Vector2(65, 455), Vector2(270, 50), _show_settings)
    _button(menu_root, _t("quit"), Vector2(65, 515), Vector2(270, 45), func(): get_tree().quit())
    var note := Label.new()
    note.text = "EARLY ACCESS PROTOTYPE"
    note.position = Vector2(65, 585)
    note.add_theme_font_size_override("font_size", 12)
    note.add_theme_color_override("font_color", Color(0.65, 0.7, 0.76))
    menu_root.add_child(note)

func _show_settings() -> void:
    menu_root.visible = false
    settings_root.visible = true
    for child in settings_root.get_children(): child.queue_free()
    var bg := ColorRect.new()
    bg.color = Color(0.025, 0.04, 0.065, 0.96)
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    settings_root.add_child(bg)
    var heading := Label.new()
    heading.text = _t("settings")
    heading.position = Vector2(55, 45)
    heading.add_theme_font_size_override("font_size", 34)
    settings_root.add_child(heading)
    _setting_label(settings_root, _t("language"), Vector2(65, 140))
    var lang := OptionButton.new()
    lang.position = Vector2(65, 180)
    lang.size = Vector2(330, 48)
    for item in ["Azərbaycan dili", "English", "Türkçe", "Русский"]: lang.add_item(item)
    lang.select(["az", "en", "tr", "ru"].find(current_language))
    lang.item_selected.connect(func(index: int):
        current_language = ["az", "en", "tr", "ru"][index]
        _show_settings()
        _refresh_hud()
    )
    settings_root.add_child(lang)
    _setting_label(settings_root, _t("caption"), Vector2(65, 250))
    var voice := Label.new()
    voice.text = _t("voice")
    voice.position = Vector2(65, 290)
    voice.add_theme_font_size_override("font_size", 17)
    settings_root.add_child(voice)
    _setting_label(settings_root, _t("quality"), Vector2(65, 355))
    var quality := OptionButton.new()
    quality.position = Vector2(65, 395)
    quality.size = Vector2(330, 48)
    for item in [_t("low"), _t("medium"), _t("high")]: quality.add_item(item)
    quality.select(quality_level)
    quality.item_selected.connect(func(index: int):
        quality_level = index
        _apply_quality()
    )
    settings_root.add_child(quality)
    _button(settings_root, _t("back"), Vector2(65, 500), Vector2(230, 52), _show_main_menu)
    var tip := Label.new()
    tip.text = "Qeyd: Danışıq dili Azərbaycan dilidir; yalnız menyu və altyazılar dəyişir."
    tip.position = Vector2(65, 575)
    tip.add_theme_font_size_override("font_size", 13)
    tip.add_theme_color_override("font_color", Color(0.75, 0.8, 0.86))
    settings_root.add_child(tip)

func _setting_label(parent: Control, value: String, pos: Vector2) -> void:
    var l := Label.new()
    l.text = value
    l.position = pos
    l.add_theme_font_size_override("font_size", 19)
    parent.add_child(l)

func _apply_quality() -> void:
    # The three presets change real-time rendering cost; device performance still needs testing.
    var shadow_on := quality_level == 2
    for light in world_lights: light.shadow_enabled = shadow_on
    if environment_node and environment_node.environment:
        environment_node.environment.ambient_light_energy = [0.55, 0.72, 0.9][quality_level]

func _refresh_hud() -> void:
    for child in hud_root.get_children(): child.queue_free()
    _build_hud()
    _build_dialogue_panel()

func _build_hud() -> void:
    var mission := Label.new()
    mission.text = _t("mission") if game_mode == "story" else _t("free")
    mission.position = Vector2(20, 15)
    mission.add_theme_font_size_override("font_size", 20)
    hud_root.add_child(mission)
    var hint := Label.new()
    hint.text = _t("hint")
    hint.position = Vector2(20, 45)
    hint.add_theme_font_size_override("font_size", 15)
    hud_root.add_child(hint)
    var joy := Control.new()
    joy.set_script(JOY)
    joy.position = Vector2(25, 390)
    joy.size = Vector2(180, 180)
    hud_root.add_child(joy)
    player.joystick = joy
    var run := _button(hud_root, _t("run"), Vector2(850, 430), Vector2(120, 52), func(): pass)
    run.button_down.connect(func(): Input.action_press("run"))
    run.button_up.connect(func(): Input.action_release("run"))
    var jump := _button(hud_root, _t("jump"), Vector2(850, 495), Vector2(120, 52), func(): Input.action_press("jump"))
    jump.button_down.connect(func(): Input.action_press("jump"))
    jump.button_up.connect(func(): Input.action_release("jump"))
    _button(hud_root, _t("interact"), Vector2(690, 495), Vector2(145, 52), _advance_dialogue)
    _button(hud_root, "Ⅱ", Vector2(930, 18), Vector2(55, 45), _show_pause_menu)
    var places := Label.new()
    places.text = _t("shops") + ":  " + _t("barber") + "  •  " + _t("garage") + "  •  " + _t("market")
    places.position = Vector2(20, 78)
    places.add_theme_font_size_override("font_size", 13)
    hud_root.add_child(places)
    cash_label = Label.new()
    cash_label.position = Vector2(760, 72)
    cash_label.add_theme_font_size_override("font_size", 18)
    hud_root.add_child(cash_label)
    transit_label = Label.new()
    transit_label.position = Vector2(760, 100)
    transit_label.add_theme_font_size_override("font_size", 16)
    hud_root.add_child(transit_label)
    _refresh_money_hud()
    _button(hud_root, "METRO", Vector2(850, 365), Vector2(120, 48), _open_transit_menu)

func _build_dialogue_panel() -> void:
    dialogue_root = PanelContainer.new()
    dialogue_root.position = Vector2(240, 500)
    dialogue_root.size = Vector2(530, 105)
    dialogue_root.visible = false
    hud_root.add_child(dialogue_root)
    dialogue_label = Label.new()
    dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    dialogue_label.add_theme_font_size_override("font_size", 18)
    dialogue_label.add_theme_color_override("font_color", Color(0.08, 0.1, 0.13))
    dialogue_root.add_child(dialogue_label)

func _start_game() -> void:
    _show_mode_select()

func _show_mode_select() -> void:
    menu_root.visible = false
    settings_root.visible = false
    mode_root = Control.new()
    mode_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ui.add_child(mode_root)
    var bg := ColorRect.new()
    bg.color = Color(0.02, 0.04, 0.07, 0.96)
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mode_root.add_child(bg)
    var title := Label.new()
    title.text = _t("mode_title")
    title.position = Vector2(55, 100)
    title.add_theme_font_size_override("font_size", 32)
    mode_root.add_child(title)
    _button(mode_root, _t("story"), Vector2(65, 220), Vector2(330, 65), func():
        game_mode = "story"
        _enter_world()
    )
    _button(mode_root, _t("free"), Vector2(65, 305), Vector2(330, 65), func():
        game_mode = "free"
        _enter_world()
    )
    _button(mode_root, _t("back"), Vector2(65, 405), Vector2(220, 52), func():
        mode_root.queue_free()
        _show_main_menu()
    )

func _enter_world() -> void:
    if is_instance_valid(mode_root): mode_root.queue_free()
    cash = 100.0
    bakikart_balance = 0.0
    player.set_physics_process(true)
    menu_root.visible = false
    settings_root.visible = false
    hud_root.visible = true
    player.visible = true
    player.position = Vector3(0, 1, 20)
    player.get_node("Pivot/SpringArm3D/Camera3D").make_current()
    _refresh_money_hud()

func _show_pause_menu() -> void:
    if tts_available:
        DisplayServer.tts_stop()
    player.set_physics_process(false)
    menu_root.visible = true
    hud_root.visible = false
    for child in menu_root.get_children(): child.queue_free()
    var shade := ColorRect.new()
    shade.color = Color(0.015, 0.025, 0.045, 0.9)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    menu_root.add_child(shade)
    _button(menu_root, _t("resume"), Vector2(60, 200), Vector2(260, 55), func():
        menu_root.visible = false
        hud_root.visible = true
        player.set_physics_process(true)
    )
    _button(menu_root, _t("settings"), Vector2(60, 270), Vector2(260, 55), _show_settings)
    _button(menu_root, _t("menu"), Vector2(60, 340), Vector2(260, 55), func():
        player.set_physics_process(true)
        _show_main_menu()
    )

func _advance_dialogue() -> void:
    if not hud_root.visible: return
    dialogue_active = true
    var line_index := current_dialogue % DIALOGUES.size()
    var entry: Dictionary = DIALOGUES[line_index]
    # Conversation alternates between Rashad and Kamal.
    speaking_npc_index = 0 if line_index != 1 else 2
    speaking_npc = npc_nodes[speaking_npc_index] if speaking_npc_index < npc_nodes.size() else null
    var speaker_name := "RƏŞAD" if line_index != 1 else "KAMAL"
    dialogue_full_text = speaker_name + ": " + str(entry[current_language])
    _speak_dialogue(VOICE_LINES_AZ[line_index], speaker_name)
    dialogue_chars = 0
    dialogue_timer = 0.0
    dialogue_label.text = ""
    dialogue_root.visible = true
    current_dialogue += 1

func _setup_voice() -> void:
    # Use the Android/device speech engine when Godot exposes it.
    # Azerbaijani voice availability depends on installed system TTS voices.
    if not DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
        tts_available = false
        return
    var voices: Array[Dictionary] = DisplayServer.tts_get_voices_for_language("az")
    if voices.is_empty():
        voices = DisplayServer.tts_get_voices()
        for voice_info in voices:
            var language := str(voice_info.get("language", "")).to_lower()
            if language.begins_with("az") or language.contains("azer"):
                tts_voice_id = str(voice_info.get("id", ""))
                break
    else:
        tts_voice_id = str(voices[0].get("id", ""))
    tts_available = not tts_voice_id.is_empty()

func _speak_dialogue(az_text: String, speaker_name: String) -> void:
    if not tts_available:
        return
    DisplayServer.tts_stop()
    var profile: Dictionary = voice_profiles.get(speaker_name, {"pitch": 1.0, "rate": 1.0})
    # Different pitch/rate profiles give the main characters distinguishable voices.
    # The actual timbre and fluency are supplied by the installed device TTS engine.
    DisplayServer.tts_speak(az_text, tts_voice_id, 80, float(profile["pitch"]), float(profile["rate"]), 1, true)

func _process(delta: float) -> void:
    var t := Time.get_ticks_msec() / 1000.0
    if is_instance_valid(metro_train):
        train_progress += delta * 2.2 * train_direction
        if train_progress > 36.0: train_direction = -1.0
        if train_progress < 0.0: train_direction = 1.0
        metro_train.position.x = -18.0 + train_progress
    for npc in wandering_npcs:
        if is_instance_valid(npc):
            var origin: Vector3 = npc.get_meta("walk_origin")
            var phase: float = float(npc.get_meta("walk_phase"))
            var speed: float = float(npc.get_meta("walk_speed"))
            var dx := sin(t * speed + phase) * 5.0
            var dz := cos(t * speed * 0.7 + phase) * 3.0
            var target := origin + Vector3(dx, 0, dz)
            npc.position.x = move_toward(npc.position.x, target.x, delta * 1.4)
            npc.position.z = move_toward(npc.position.z, target.z, delta * 1.4)
            npc.rotation.y = atan2(-dx, -dz)
    for i in range(npc_nodes.size()):
        var npc := npc_nodes[i]
        if is_instance_valid(npc):
            var torso: MeshInstance3D = npc.get_meta("torso")
            torso.position.y = 0.9 + sin(t * 1.8 + float(i)) * 0.025
            var head: MeshInstance3D = npc.get_meta("head")
            var mouth: MeshInstance3D = npc.get_meta("mouth")
            var arms: Array = npc.get_meta("arms")
            var is_speaking := dialogue_active and npc == speaking_npc
            # Mouth movement follows the subtitle reveal, and only the current speaker moves.
            mouth.scale.y = (0.18 + 2.15 * abs(sin(t * 14.0))) if is_speaking else 0.12
            head.rotation.x = (sin(t * 5.0) * 0.07) if is_speaking else sin(t * 1.2 + float(i)) * 0.012
            head.rotation.y = (sin(t * 2.8) * 0.045) if is_speaking else 0.0
            if arms.size() >= 2:
                arms[0].rotation.z = -0.12 + (sin(t * 5.0) * 0.32 if is_speaking else 0.0)
                arms[1].rotation.z = 0.12 - (sin(t * 5.0) * 0.24 if is_speaking else 0.0)
            var brow_left: MeshInstance3D = npc.get_meta("brow_left")
            var brow_right: MeshInstance3D = npc.get_meta("brow_right")
            if is_speaking:
                brow_left.rotation.z = sin(t * 3.0) * 0.08
                brow_right.rotation.z = -sin(t * 3.0) * 0.08
            else:
                brow_left.rotation.z = 0.0
                brow_right.rotation.z = 0.0
    if dialogue_active:
        dialogue_timer += delta
        dialogue_chars = min(dialogue_full_text.length(), int(dialogue_timer * 42.0))
        dialogue_label.text = dialogue_full_text.substr(0, dialogue_chars)
        if dialogue_chars >= dialogue_full_text.length():
            dialogue_active = false
            speaking_npc = null
    if Input.is_action_just_pressed("interact") and hud_root.visible: _advance_dialogue()

func _t(key: String) -> String:
    return str(TEXTS.get(current_language, TEXTS["az"]).get(key, key))
