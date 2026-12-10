extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const MONSTER_SCRIPT = preload("res://scripts/monster.gd")
const JOY_SCRIPT = preload("res://scripts/joystick.gd")

var player: CharacterBody3D
var monster: CharacterBody3D
var ui: CanvasLayer
var root_ui: Control
var objective: Label
var message: Label
var health_bar: ProgressBar
var stamina_bar: ProgressBar
var collected := {"note": false, "key": false, "card": false}
var items: Array[Dictionary] = []
var exit_pos := Vector3(0, 0, -42)
var door: MeshInstance3D
var ended := false
var paused := false
var scare_lock := false
var music: AudioStreamPlayer
var ambience: AudioStreamPlayer
var stinger: AudioStreamPlayer
var heartbeat: AudioStreamPlayer
var hidden_zone := false
var hide_spot := Vector3(6, 0, -16)
var inventory_label: Label
var device_quality := "BALANCED"
var inventory := {"note": 0, "key": 0, "card": 0, "med": 0, "battery": 0}
var dialogue_panel: PanelContainer
var dialogue_speaker: Label
var dialogue_text: Label
var dialogue_next: Button
var dialogue_lines: Array[Dictionary] = []
var dialogue_index := 0
var story_choice := ""
var story_started := false
var journal_entries: Array[String] = []

func _ready() -> void:
    randomize()
    _make_input()
    _make_world()
    _make_player()
    _make_items()
    _make_enemy()
    _make_audio()
    _make_ui()
    device_quality = DarkWhisperDeviceProfile.apply(self)
    _restore_save()
    _message("KAMU TERBANGUN DI RUMAH SAKIT YANG SUDAH LAMA DITINGGALKAN.", 5.0)

func _make_input() -> void:
    var binds := {"move_forward":KEY_W,"move_backward":KEY_S,"move_left":KEY_A,"move_right":KEY_D,"sprint":KEY_SHIFT,"interact":KEY_E}
    for a in binds:
        if not InputMap.has_action(a):
            InputMap.add_action(a)
        var k := InputEventKey.new()
        k.physical_keycode = binds[a]
        InputMap.action_add_event(a,k)

func _material(c: Color, rough := 0.9, metal := 0.0) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = c
    m.roughness = rough
    m.metallic = metal
    return m

func _cube(parent: Node3D, p: Vector3, s: Vector3, mat: Material, solid := false) -> MeshInstance3D:
    var mesh_node := MeshInstance3D.new()
    var bm := BoxMesh.new()
    bm.size = s
    mesh_node.mesh = bm
    mesh_node.position = p
    mesh_node.material_override = mat
    parent.add_child(mesh_node)
    if solid:
        var body := StaticBody3D.new()
        body.position = p
        var cs := CollisionShape3D.new()
        var bs := BoxShape3D.new()
        bs.size = s
        cs.shape = bs
        body.add_child(cs)
        add_child(body)
    return mesh_node

func _make_world() -> void:
    var we := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var skym := ProceduralSkyMaterial.new()
    skym.sky_top_color = Color(0.002,0.003,0.006)
    skym.sky_horizon_color = Color(0.01,0.013,0.02)
    skym.ground_bottom_color = Color(0.003,0.004,0.006)
    skym.ground_horizon_color = Color(0.01,0.012,0.016)
    sky.sky_material = skym
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.12,0.14,0.17)
    env.ambient_light_energy = 0.2
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.fog_enabled = true
    env.fog_light_color = Color(0.025,0.03,0.04)
    env.fog_density = 0.026
    we.environment = env
    add_child(we)

    var floor_mat := _material(Color(0.075,0.08,0.085),0.48)
    var wall_mat := _material(Color(0.095,0.10,0.105),0.95)
    var rusty := _material(Color(0.13,0.055,0.035),0.65,0.45)
    var dark := _material(Color(0.025,0.03,0.038),0.55,0.2)
    _cube(self,Vector3(0,-0.25,-12),Vector3(20,0.5,72),floor_mat,true)
    _cube(self,Vector3(-10,2,-12),Vector3(0.5,4.5,72),wall_mat,true)
    _cube(self,Vector3(10,2,-12),Vector3(0.5,4.5,72),wall_mat,true)
    _cube(self,Vector3(0,4.35,-12),Vector3(20,0.35,72),dark,true)
    for z in [-43.0,-31.0,-19.0,-7.0,5.0,17.0]:
        _cube(self,Vector3(-7.8,3.45,z),Vector3(0.16,0.16,7.0),rusty)
        _cube(self,Vector3(7.8,3.45,z),Vector3(0.16,0.16,7.0),rusty)
        var light := OmniLight3D.new()
        light.position = Vector3(0,3.9,z)
        light.light_color = Color(0.55,0.62,0.75)
        light.light_energy = 0.25
        light.omni_range = 5.0
        add_child(light)
        _cube(self,Vector3(0,4.05,z),Vector3(1.25,0.08,0.32),_material(Color(0.17,0.19,0.21),0.3))
    for z in [-36.0,-24.0,-12.0,0.0,12.0]:
        _cube(self,Vector3(-6.0,1.9,z),Vector3(8.0,3.8,0.35),wall_mat,true)
        _cube(self,Vector3(6.0,1.9,z),Vector3(8.0,3.8,0.35),wall_mat,true)
    _cube(self,Vector3(0,2,-48),Vector3(20,4.5,0.5),wall_mat,true)
    door = _cube(self,Vector3(0,1.6,-47.7),Vector3(3,3.2,0.22),_material(Color(0.055,0.04,0.032),0.65,0.25),true)
    # Props: gurneys, cabinets, warning panels, debris.
    for z in [-34.0,-22.0,-10.0,2.0,14.0]:
        _cube(self,Vector3(-5.7,0.55,z),Vector3(2.5,0.25,1.0),dark)
        _cube(self,Vector3(-5.7,0.95,z),Vector3(2.3,0.18,0.85),_material(Color(0.22,0.22,0.2),0.7))
        _cube(self,Vector3(5.9,1.0,z+3),Vector3(1.4,2.0,1.1),rusty)
    # Exit sign red glow.
    var exit_light := OmniLight3D.new()
    exit_light.position = Vector3(0,3.1,-46.7)
    exit_light.light_color = Color(0.9,0.025,0.01)
    exit_light.light_energy = 0.8
    exit_light.omni_range = 4.0
    add_child(exit_light)

func _make_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector3(0,0.1,20)
    var col := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.36
    shape.height = 1.8
    col.shape = shape
    col.position.y = 0.9
    player.add_child(col)
    var head := Node3D.new()
    head.name = "Head"
    head.position.y = 1.58
    player.add_child(head)
    var cam := Camera3D.new()
    cam.name = "Camera3D"
    cam.current = true
    cam.fov = 78
    head.add_child(cam)
    var lamp := SpotLight3D.new()
    lamp.name = "Flashlight"
    lamp.light_energy = 4.5
    lamp.spot_range = 24
    lamp.spot_angle = 34
    lamp.shadow_enabled = true
    cam.add_child(lamp)
    add_child(player)
    player.game_ref = self

func _add_item(label: String, pos: Vector3, kind: String, color: Color, description: String) -> void:
    var n := Node3D.new()
    n.position = pos
    var m := MeshInstance3D.new()
    var b := BoxMesh.new()
    b.size = Vector3(0.35,0.42,0.13)
    m.mesh = b
    m.material_override = _material(color,0.4,0.2)
    n.add_child(m)
    var glow := OmniLight3D.new()
    glow.light_color = color
    glow.light_energy = 0.35
    glow.omni_range = 2.0
    n.add_child(glow)
    add_child(n)
    items.append({"node":n,"kind":kind,"description":description,"taken":false})

func _make_items() -> void:
    _add_item("Patient Note",Vector3(-5.7,1.0,8),"note",Color(0.75,0.72,0.58),"CATATAN PASIEN 17: Jika kau membaca ini, berarti prosedur penghapusan ingatan gagal. Jangan ikuti suara dari ruang bawah tanah. Mereka bukan perawat. Dr. Voss berbohong tentang evakuasi.")
    _add_item("Storage Key",Vector3(5.8,1.1,-8),"key",Color(0.95,0.55,0.12),"KUNCI BERKARAT ditemukan. Dari ujung lorong terdengar langkah kaki.")
    _add_item("Access Card",Vector3(-5.7,1.0,-32),"card",Color(0.1,0.7,0.9),"KARTU AKSES ditemukan. GERBANG UTAMA BISA DIBUKA.")
    _add_item("Medkit",Vector3(5.8,0.6,-20),"med",Color(0.8,0.06,0.06),"P3K ditemukan. Kesehatan dipulihkan.")
    _add_item("Battery",Vector3(-5.8,0.8,-18),"battery",Color(0.75,0.85,0.3),"BATERAI ditemukan. Senter kembali terang.")

func _make_enemy() -> void:
    monster = CharacterBody3D.new()
    monster.name = "ThePatient"
    monster.set_script(MONSTER_SCRIPT)
    monster.position = Vector3(0,0,-42)
    monster.target = player
    monster.active = false
    monster.game_ref = self
    add_child(monster)

func _make_audio() -> void:
    music = _audio_player("Music", "res://audio/horror_ambience.wav", -12.0)
    ambience = _audio_player("RoomTone", "res://audio/hospital_drone.wav", -8.0)
    stinger = _audio_player("ScareStinger", "res://audio/jumpscare_stinger.wav", -2.0)
    heartbeat = _audio_player("Heartbeat", "res://audio/heartbeat.wav", -10.0)
    music.play()
    ambience.play()

func _audio_player(n: String, path: String, volume: float) -> AudioStreamPlayer:
    var a := AudioStreamPlayer.new()
    a.name = n
    a.stream = load(path)
    if a.stream is AudioStreamWAV:
        a.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
    a.volume_db = volume
    a.bus = "Master"
    add_child(a)
    return a

func _make_ui() -> void:
    ui = CanvasLayer.new()
    add_child(ui)
    root_ui = Control.new()
    root_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root_ui.mouse_filter = Control.MOUSE_FILTER_PASS
    ui.add_child(root_ui)

    var title := Label.new()
    title.position = Vector2(25,18)
    title.text = "DARK WHISPER  |  CHAPTER 01"
    title.add_theme_font_size_override("font_size",22)
    title.add_theme_color_override("font_color",Color(0.85,0.88,0.92))
    root_ui.add_child(title)

    objective = Label.new()
    objective.position = Vector2(25,54)
    objective.text = "TUJUAN: PERIKSA CATATAN PASIEN"
    objective.add_theme_font_size_override("font_size",18)
    objective.add_theme_color_override("font_color",Color(0.74,0.79,0.84))
    root_ui.add_child(objective)

    health_bar = ProgressBar.new()
    health_bar.position = Vector2(25,94)
    health_bar.size = Vector2(180,17)
    health_bar.value = 100
    root_ui.add_child(health_bar)
    stamina_bar = ProgressBar.new()
    stamina_bar.position = Vector2(25,116)
    stamina_bar.size = Vector2(180,14)
    stamina_bar.value = 100
    root_ui.add_child(stamina_bar)

    inventory_label = Label.new()
    inventory_label.position = Vector2(25, 142)
    inventory_label.text = "INVENTORY  |  CATATAN 0  KUNCI 0  KARTU 0"
    inventory_label.add_theme_font_size_override("font_size", 14)
    inventory_label.add_theme_color_override("font_color", Color(0.65, 0.72, 0.78))
    root_ui.add_child(inventory_label)

    message = Label.new()
    message.set_anchors_preset(Control.PRESET_CENTER_TOP)
    message.position = Vector2(-360,105)
    message.size = Vector2(720,75)
    message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    message.add_theme_font_size_override("font_size",20)
    message.add_theme_color_override("font_color",Color(0.95,0.88,0.78))
    root_ui.add_child(message)

    var joy := JOY_SCRIPT.new()
    joy.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    joy.position = Vector2(32,-205)
    joy.moved.connect(func(v): player.joystick = v)
    root_ui.add_child(joy)

    _button("SENTER",Vector2(-178,-88),Vector2(145,54),Control.PRESET_BOTTOM_RIGHT,func(): player.toggle_flashlight())
    var run_btn := _button("LARI",Vector2(-178,-150),Vector2(145,54),Control.PRESET_BOTTOM_RIGHT,func(): pass)
    run_btn.button_down.connect(func(): Input.action_press("sprint"))
    run_btn.button_up.connect(func(): Input.action_release("sprint"))
    _button("AKSI",Vector2(-178,-212),Vector2(145,54),Control.PRESET_BOTTOM_RIGHT,func(): _interact())
    _button("JEDA",Vector2(-178,-274),Vector2(145,54),Control.PRESET_BOTTOM_RIGHT,func(): toggle_pause())
    var journal_button := Button.new()
    journal_button.text = "JURNAL"
    journal_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
    journal_button.position = Vector2(-178, 24)
    journal_button.size = Vector2(145, 48)
    journal_button.add_theme_font_size_override("font_size", 16)
    root_ui.add_child(journal_button)
    journal_button.pressed.connect(_show_journal)

    var center := Label.new()
    center.name = "ScareOverlay"
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    center.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    center.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    center.add_theme_font_size_override("font_size",54)
    center.add_theme_color_override("font_color",Color(0.95,0.02,0.015))
    center.text = ""
    root_ui.add_child(center)

    _show_main_title()

func _button(text_value: String, pos: Vector2, sz: Vector2, preset: Control.LayoutPreset, callback: Callable) -> Button:
    var b := Button.new()
    b.text = text_value
    b.set_anchors_preset(preset)
    b.position = pos
    b.size = sz
    b.add_theme_font_size_override("font_size",17)
    root_ui.add_child(b)
    b.pressed.connect(callback)
    return b

func _show_main_title() -> void:
    # Cinematic HD splash / loading screen. The progress animation is a presentation
    # sequence; the game world has already been initialized by _ready().
    var panel := Control.new()
    panel.name = "StartPanel"
    panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    panel.mouse_filter = Control.MOUSE_FILTER_STOP
    root_ui.add_child(panel)

    var background := TextureRect.new()
    background.name = "HospitalArtwork"
    background.texture = load("res://art/loading_hospital.png")
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    background.mouse_filter = Control.MOUSE_FILTER_IGNORE
    panel.add_child(background)

    var shade := ColorRect.new()
    shade.name = "CinematicShade"
    shade.color = Color(0.002, 0.006, 0.012, 0.58)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
    panel.add_child(shade)

    # Extra left-side shade keeps the title readable over the artwork.
    var left_shade := ColorRect.new()
    left_shade.color = Color(0.0, 0.003, 0.008, 0.38)
    left_shade.position = Vector2(0, 0)
    left_shade.size = Vector2(900, 900)
    left_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
    panel.add_child(left_shade)

    var top_tag := Label.new()
    top_tag.text = "A SURVIVAL HORROR EXPERIENCE  /  WARD B3"
    top_tag.position = Vector2(78, 112)
    top_tag.size = Vector2(720, 34)
    top_tag.add_theme_font_size_override("font_size", 17)
    top_tag.add_theme_color_override("font_color", Color(0.72, 0.78, 0.83))
    panel.add_child(top_tag)

    var heading := Label.new()
    heading.text = "DARK WHISPER"
    heading.position = Vector2(70, 300)
    heading.size = Vector2(900, 105)
    heading.add_theme_font_size_override("font_size", 76)
    heading.add_theme_color_override("font_color", Color(0.91, 0.93, 0.95))
    heading.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))
    heading.add_theme_constant_override("shadow_offset_x", 3)
    heading.add_theme_constant_override("shadow_offset_y", 4)
    panel.add_child(heading)

    var subtitle := Label.new()
    subtitle.text = "THE ABANDONED WARD"
    subtitle.position = Vector2(78, 405)
    subtitle.size = Vector2(650, 38)
    subtitle.add_theme_font_size_override("font_size", 23)
    subtitle.add_theme_color_override("font_color", Color(0.78, 0.20, 0.17))
    panel.add_child(subtitle)

    var developer_mark := Label.new()
    developer_mark.text = "◆  RYU DEVELOPER"
    developer_mark.position = Vector2(80, 448)
    developer_mark.size = Vector2(420, 26)
    developer_mark.add_theme_font_size_override("font_size", 16)
    developer_mark.add_theme_color_override("font_color", Color(0.82, 0.16, 0.13))
    panel.add_child(developer_mark)

    var story_line := Label.new()
    story_line.text = "MEREKA MENGHAPUS INGATANMU.
TAPI SESUATU DI RUMAH SAKIT INI MASIH MENGENALIMU."
    story_line.position = Vector2(80, 475)
    story_line.size = Vector2(690, 76)
    story_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    story_line.add_theme_font_size_override("font_size", 18)
    story_line.add_theme_color_override("font_color", Color(0.72, 0.77, 0.81))
    panel.add_child(story_line)

    var status := Label.new()
    status.name = "LoadingStatus"
    status.text = "INITIALIZING NIGHTMARE..."
    status.position = Vector2(82, 610)
    status.size = Vector2(520, 28)
    status.add_theme_font_size_override("font_size", 15)
    status.add_theme_color_override("font_color", Color(0.82, 0.30, 0.25))
    panel.add_child(status)

    var progress := ProgressBar.new()
    progress.name = "LoadingProgress"
    progress.position = Vector2(80, 646)
    progress.size = Vector2(500, 12)
    progress.min_value = 0.0
    progress.max_value = 100.0
    progress.value = 0.0
    progress.show_percentage = false
    var progress_bg := StyleBoxFlat.new()
    progress_bg.bg_color = Color(0.08, 0.10, 0.12, 0.9)
    progress_bg.set_corner_radius_all(3)
    progress.add_theme_stylebox_override("background", progress_bg)
    var progress_fill := StyleBoxFlat.new()
    progress_fill.bg_color = Color(0.72, 0.075, 0.055, 1.0)
    progress_fill.set_corner_radius_all(3)
    progress.add_theme_stylebox_override("fill", progress_fill)
    panel.add_child(progress)

    var start := Button.new()
    start.name = "StartButton"
    start.text = "MULAI CERITA     ▶"
    start.position = Vector2(80, 690)
    start.size = Vector2(280, 62)
    start.disabled = true
    start.modulate = Color(1, 1, 1, 0.45)
    start.add_theme_font_size_override("font_size", 19)
    start.add_theme_color_override("font_color", Color(0.96, 0.96, 0.96))
    start.add_theme_color_override("font_hover_color", Color(1.0, 0.78, 0.72))
    var button_normal := StyleBoxFlat.new()
    button_normal.bg_color = Color(0.28, 0.035, 0.03, 0.96)
    button_normal.border_color = Color(0.72, 0.12, 0.09, 1.0)
    button_normal.set_border_width_all(1)
    button_normal.set_corner_radius_all(4)
    button_normal.content_margin_left = 18
    button_normal.content_margin_right = 18
    start.add_theme_stylebox_override("normal", button_normal)
    var button_hover := StyleBoxFlat.new()
    button_hover.bg_color = Color(0.48, 0.055, 0.04, 1.0)
    button_hover.border_color = Color(0.95, 0.22, 0.15, 1.0)
    button_hover.set_border_width_all(1)
    button_hover.set_corner_radius_all(4)
    start.add_theme_stylebox_override("hover", button_hover)
    panel.add_child(start)
    start.pressed.connect(func():
        panel.queue_free()
        _start_prologue_dialogue()
    )

    var footer := Label.new()
    footer.text = "WASD / JOYSTICK: MOVE     •     DRAG: LOOK     •     E / AKSI: INTERACT"
    footer.position = Vector2(80, 820)
    footer.size = Vector2(900, 28)
    footer.add_theme_font_size_override("font_size", 13)
    footer.add_theme_color_override("font_color", Color(0.52, 0.58, 0.64))
    panel.add_child(footer)

    var version := Label.new()
    version.text = "DARK WHISPER  //  RYU DEVELOPER"
    version.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    version.position = Vector2(-330, -52)
    version.size = Vector2(300, 24)
    version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    version.add_theme_font_size_override("font_size", 12)
    version.add_theme_color_override("font_color", Color(0.46, 0.51, 0.57))
    panel.add_child(version)

    var loading_tween := create_tween()
    loading_tween.tween_property(progress, "value", 100.0, 3.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
    loading_tween.tween_callback(func():
        status.text = "SYSTEM READY  //  ENTER THE WARD"
        start.disabled = false
        start.modulate = Color.WHITE
    )

func _start_prologue_dialogue() -> void:
    story_started = true
    dialogue_lines = [
        {"speaker":"...", "text":"Gelap. Dingin. Bau antiseptik bercampur sesuatu yang membusuk memenuhi paru-parumu."},
        {"speaker":"SUARA DI KEPALA", "text":"Bangun... kalau kau tetap di sana, mereka akan menemukanmu."},
        {"speaker":"AKU", "text":"Di mana aku? Kenapa aku tidak bisa mengingat namaku?"},
        {"speaker":"RADIO RUSAK", "text":"...Pasien tujuh belas... jangan biarkan dia mencapai lift... ulangi, jangan biarkan..."},
        {"speaker":"AKU", "text":"Pasien tujuh belas? Apa itu aku?"},
        {"speaker":"SUARA DI KEPALA", "text":"Kau punya dua pilihan: percaya pada suara itu, atau cari tahu sendiri siapa dirimu."}
    ]
    dialogue_index = 0
    _build_dialogue_panel()
    _render_dialogue_line()

func _build_dialogue_panel() -> void:
    dialogue_panel = PanelContainer.new()
    dialogue_panel.name = "StoryDialogue"
    dialogue_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
    dialogue_panel.position = Vector2(-560,-250)
    dialogue_panel.size = Vector2(1120,220)
    dialogue_panel.add_theme_stylebox_override("panel", _dialogue_style())
    root_ui.add_child(dialogue_panel)
    var layout := VBoxContainer.new()
    layout.add_theme_constant_override("separation", 12)
    dialogue_panel.add_child(layout)
    dialogue_speaker = Label.new()
    dialogue_speaker.add_theme_font_size_override("font_size", 18)
    dialogue_speaker.add_theme_color_override("font_color", Color(0.85,0.28,0.22))
    layout.add_child(dialogue_speaker)
    dialogue_text = Label.new()
    dialogue_text.custom_minimum_size = Vector2(1060,95)
    dialogue_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    dialogue_text.add_theme_font_size_override("font_size", 21)
    dialogue_text.add_theme_color_override("font_color", Color(0.9,0.91,0.93))
    layout.add_child(dialogue_text)
    dialogue_next = Button.new()
    dialogue_next.text = "LANJUT  ›"
    dialogue_next.custom_minimum_size = Vector2(170,48)
    dialogue_next.size_flags_horizontal = Control.SIZE_SHRINK_END
    layout.add_child(dialogue_next)
    dialogue_next.pressed.connect(_advance_dialogue)

func _dialogue_style() -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.008,0.012,0.018,0.97)
    style.border_color = Color(0.42,0.08,0.07,0.95)
    style.set_border_width_all(2)
    style.set_corner_radius_all(8)
    style.content_margin_left = 24
    style.content_margin_right = 24
    style.content_margin_top = 18
    style.content_margin_bottom = 16
    return style

func _render_dialogue_line() -> void:
    if dialogue_index >= dialogue_lines.size():
        _finish_prologue_dialogue()
        return
    var line: Dictionary = dialogue_lines[dialogue_index]
    dialogue_speaker.text = str(line.get("speaker", ""))
    dialogue_text.text = str(line.get("text", ""))
    dialogue_next.text = "PILIHAN..." if dialogue_index == 5 else "LANJUT  ›"

func _advance_dialogue() -> void:
    if dialogue_index == 5:
        _show_story_choices()
        return
    dialogue_index += 1
    _render_dialogue_line()

func _show_story_choices() -> void:
    dialogue_next.disabled = true
    var choices := HBoxContainer.new()
    choices.add_theme_constant_override("separation", 16)
    dialogue_panel.get_child(0).add_child(choices)
    var trust := Button.new()
    trust.text = "PERCAYA SUARA RADIO"
    trust.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    choices.add_child(trust)
    var doubt := Button.new()
    doubt.text = "JANGAN PERCAYA SIAPA PUN"
    doubt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    choices.add_child(doubt)
    trust.pressed.connect(func(): _choose_story_path("radio"))
    doubt.pressed.connect(func(): _choose_story_path("alone"))

func _choose_story_path(path: String) -> void:
    story_choice = path
    dialogue_lines.append({"speaker":"AKU", "text":""})
    if path == "radio":
        dialogue_lines[dialogue_lines.size()-1].text = "Baik. Aku akan mengikuti petunjuk radio itu. Tapi kalau ini jebakan, aku akan mencari orang yang mengirim pesan ini."
    else:
        dialogue_lines[dialogue_lines.size()-1].text = "Tidak ada yang bisa dipercaya. Aku akan mencari jalan keluar dan mengumpulkan bukti sendiri."
    dialogue_index = dialogue_lines.size()-1
    var choices := dialogue_panel.get_child(0).get_child(3)
    choices.queue_free()
    dialogue_next.disabled = false
    dialogue_next.text = "MULAI"
    dialogue_next.pressed.disconnect(_advance_dialogue)
    dialogue_next.pressed.connect(func(): _finish_prologue_dialogue())
    _render_dialogue_line()

func _finish_prologue_dialogue() -> void:
    if is_instance_valid(dialogue_panel):
        dialogue_panel.queue_free()
    _message("CHAPTER 01: THE ABANDONED WARD — TEMUKAN CATATAN PASIEN.", 5.0)
    _save_progress()

func _process(_delta: float) -> void:
    if ended or paused:
        return
    health_bar.value = player.health
    stamina_bar.value = player.stamina
    if not collected.note:
        objective.text = "TUJUAN: TEMUKAN CATATAN PASIEN"
    elif not collected.key:
        objective.text = "TUJUAN: CARI KUNCI RUANG PENYIMPANAN"
    elif not collected.card:
        objective.text = "TUJUAN: TEMUKAN KARTU AKSES • ADA YANG MENGEJAR"
    else:
        objective.text = "TUJUAN: KEMBALI KE PINTU KELUAR"
    var d := player.global_position.distance_to(monster.global_position)
    if monster.active and d < 11.0:
        if not heartbeat.playing:
            heartbeat.play()
        heartbeat.volume_db = lerpf(-18.0,-4.0,1.0 - clampf(d/11.0,0.0,1.0))
    elif heartbeat.playing:
        heartbeat.stop()

func _interact() -> void:
    if ended or paused:
        return
    var best := -1
    var best_d := 2.8
    for i in range(items.size()):
        if items[i].taken:
            continue
        var n: Node3D = items[i].node
        var d := player.global_position.distance_to(n.global_position)
        if d < best_d:
            best = i
            best_d = d
    if best >= 0:
        var item := items[best]
        item.taken = true
        item.node.queue_free()
        inventory[item.kind] = int(inventory.get(item.kind, 0)) + 1
        _update_inventory()
        match item.kind:
            "note":
                collected.note = true
                _add_journal_entry("CATATAN PASIEN 17", "Prosedur penghapusan ingatan gagal. Jangan ikuti suara dari ruang bawah tanah. Dr. Voss berbohong tentang evakuasi.")
            "key":
                collected.key = true
                _add_journal_entry("KUNCI BERKARAT", "Kunci penyimpanan ditemukan di lorong rumah sakit. Ada bekas goresan baru di permukaannya.")
                monster.active = true
                monster.speed = 2.15
                _message("KUNCI DITEMUKAN. DARI BALIK LORONG, SESUATU MULAI BERGERAK.",5.0)
                trigger_jumpscare(false)
            "card":
                collected.card = true
                _add_journal_entry("KARTU AKSES", "Kartu akses membuka gerbang utama. Label di belakangnya bertuliskan WARD B3.")
                monster.speed = 2.7
                _message("KARTU AKSES DITEMUKAN. LARI KE PINTU KELUAR!",4.0)
            "med":
                player.health = minf(100.0,player.health+45.0)
            "battery":
                player.toggle_flashlight()
                player.toggle_flashlight()
        if item.kind == "note":
            if story_choice == "radio":
                _message("CATATAN: PROSEDUR PENGHAPUSAN INGATAN GAGAL. RADIO MUNGKIN TAHU LEBIH BANYAK.",6.0)
            else:
                _message("CATATAN: PROSEDUR PENGHAPUSAN INGATAN GAGAL. DR. VOSS MENYEMBUNYIKAN SESUATU.",6.0)
        elif item.kind == "med":
            _message("KOTAK P3K: KESEHATAN DIPULIHKAN.",3.0)
        elif item.kind == "battery":
            _message("BATERAI CADANGAN DITEMUKAN.",3.0)
        _save_progress()
        return
    if player.global_position.distance_to(exit_pos) < 4.0:
        if collected.key and collected.card:
            _win()
        else:
            _message("GERBANG TERKUNCI. KAMU MEMBUTUHKAN KUNCI DAN KARTU AKSES.",3.0)
        return
    if player.global_position.distance_to(hide_spot) < 3.0:
        player.hidden = not player.hidden
        _message("KAMU BERSEMBUNYI..." if player.hidden else "KAMU KELUAR DARI TEMPAT PERSEMBUNYIAN.",2.5)
        if player.hidden:
            monster.active = false
        elif collected.key:
            monster.active = true
        return
    _message("TIDAK ADA YANG BISA DIGUNAKAN DI DEKATMU.",2.0)

func trigger_jumpscare(play_sound := true) -> void:
    if scare_lock or ended:
        return
    scare_lock = true
    if play_sound and stinger:
        stinger.play()
    var overlay: Label = root_ui.get_node("ScareOverlay")
    overlay.text = "!!!"
    overlay.add_theme_font_size_override("font_size",randi_range(64,92))
    overlay.modulate = Color(1,0.02,0.02,1)
    var tween := create_tween()
    tween.tween_property(overlay,"modulate",Color(1,0.02,0.02,0),0.75)
    tween.tween_callback(func():
        overlay.text = ""
        scare_lock = false
    )

func _message(t: String, duration: float) -> void:
    message.text = t
    get_tree().create_timer(duration).timeout.connect(func():
        if is_instance_valid(message):
            message.text = ""
    )

func toggle_pause() -> void:
    if ended:
        return
    paused = not paused
    get_tree().paused = paused
    if paused:
        _pause_panel()
    else:
        var old := root_ui.get_node_or_null("PausePanel")
        if old:
            old.queue_free()

func _pause_panel() -> void:
    var panel := ColorRect.new()
    panel.name = "PausePanel"
    panel.color = Color(0.002,0.003,0.006,0.9)
    panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root_ui.add_child(panel)
    var b := Button.new()
    b.text = "LANJUTKAN"
    b.set_anchors_preset(Control.PRESET_CENTER)
    b.position = Vector2(-110,-30)
    b.size = Vector2(220,60)
    panel.add_child(b)
    var save_button := Button.new()
    save_button.text = "SIMPAN PERMAINAN"
    save_button.set_anchors_preset(Control.PRESET_CENTER)
    save_button.position = Vector2(-110, 42)
    save_button.size = Vector2(220, 54)
    panel.add_child(save_button)
    save_button.pressed.connect(func():
        _save_progress()
        _message("PROGRES BERHASIL DISIMPAN.", 2.0)
    )
    var settings_button := Button.new()
    settings_button.text = "PENGATURAN GRAFIS"
    settings_button.set_anchors_preset(Control.PRESET_CENTER)
    settings_button.position = Vector2(-110, 108)
    settings_button.size = Vector2(220, 54)
    panel.add_child(settings_button)
    settings_button.pressed.connect(_settings_panel)
    b.pressed.connect(func():
        panel.queue_free()
        paused = false
        get_tree().paused = false
    )

func _add_journal_entry(title_text: String, body_text: String) -> void:
    var entry := title_text + "\n" + body_text
    if not journal_entries.has(entry):
        journal_entries.append(entry)

func _show_journal() -> void:
    var panel := AcceptDialog.new()
    panel.title = "JURNAL INVESTIGASI  /  RYU DEVELOPER"
    var journal_text := ""
    for entry in journal_entries:
        if not journal_text.is_empty():
            journal_text += "\n\n— — —\n\n"
        journal_text += entry
    panel.dialog_text = "Belum ada bukti ditemukan." if journal_entries.is_empty() else journal_text
    panel.min_size = Vector2i(760, 520)
    root_ui.add_child(panel)
    panel.popup_centered()

func _update_inventory() -> void:
    if not is_instance_valid(inventory_label):
        return
    inventory_label.text = "INVENTORY  |  CATATAN %d  KUNCI %d  KARTU %d  P3K %d" % [inventory.note, inventory.key, inventory.card, inventory.med]

func _save_progress() -> void:
    if not is_instance_valid(player):
        return
    var item_states: Array[bool] = []
    for item in items:
        item_states.append(bool(item.taken))
    DarkWhisperSave.write({
        "player_position": var_to_str(player.global_position),
        "health": player.health,
        "stamina": player.stamina,
        "collected_note": collected.note,
        "collected_key": collected.key,
        "collected_card": collected.card,
        "monster_active": monster.active,
        "monster_speed": monster.speed,
        "items": item_states,
        "inventory": inventory,
        "story_choice": story_choice,
        "story_started": story_started,
        "journal_entries": journal_entries
    })

func _restore_save() -> void:
    var data := DarkWhisperSave.read()
    if data.is_empty():
        return
    var pos_value = str_to_var(str(data.get("player_position", "")))
    if pos_value is Vector3:
        player.global_position = pos_value
    player.health = float(data.get("health", 100.0))
    player.stamina = float(data.get("stamina", 100.0))
    collected.note = bool(data.get("collected_note", false))
    collected.key = bool(data.get("collected_key", false))
    collected.card = bool(data.get("collected_card", false))
    monster.active = bool(data.get("monster_active", false))
    monster.speed = float(data.get("monster_speed", 2.2))
    inventory = data.get("inventory", inventory)
    story_choice = str(data.get("story_choice", ""))
    story_started = bool(data.get("story_started", false))
    journal_entries.clear()
    for entry in data.get("journal_entries", []):
        journal_entries.append(str(entry))
    var states: Array = data.get("items", [])
    for i in range(mini(items.size(), states.size())):
        if bool(states[i]):
            items[i].taken = true
            items[i].node.queue_free()
    _update_inventory()
    _message("PROGRES SEBELUMNYA BERHASIL DIPULIHKAN.", 3.0)

func _settings_panel() -> void:
    var panel := AcceptDialog.new()
    panel.title = "PENGATURAN GRAFIS"
    panel.dialog_text = "Profil aktif: %s. Pengaturan diterapkan saat permainan dimulai ulang." % device_quality
    var choices := OptionButton.new()
    choices.add_item("AUTO ADAPTIVE", 0)
    choices.add_item("LOW - HEMAT BATERAI", 1)
    choices.add_item("BALANCED", 2)
    choices.add_item("HIGH - VISUAL MAKSIMAL", 3)
    var cfg := ConfigFile.new()
    var current := "auto"
    if cfg.load("user://settings.cfg") == OK:
        current = str(cfg.get_value("graphics", "quality", "auto"))
    var selected := {"auto": 0, "low": 1, "balanced": 2, "high": 3}
    choices.select(int(selected.get(current, 0)))
    panel.add_child(choices)
    panel.confirmed.connect(func():
        var values := ["auto", "low", "balanced", "high"]
        cfg.set_value("graphics", "quality", values[choices.selected])
        cfg.save("user://settings.cfg")
        _message("PENGATURAN DISIMPAN. MULAI ULANG GAME UNTUK MENERAPKAN.", 4.0)
    )
    root_ui.add_child(panel)
    panel.popup_centered(Vector2i(520, 240))

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
        if is_instance_valid(player) and not ended:
            _save_progress()

func player_died() -> void:
    ended = true
    _end_panel("KAMU TERTANGKAP", "RUMAH SAKIT ITU MENJADI MAKAMMU.")

func _win() -> void:
    ended = true
    _end_panel("CHAPTER 01 SELESAI", "KAMU BERHASIL KELUAR. TAPI IA MASIH HIDUP. SEBUAH PESAN MUNCUL: PASIEN 17 HARUS DIKEMBALIKAN.")

func _end_panel(headline: String, subtitle: String) -> void:
    _save_progress()
    if music:
        music.stop()
    var panel := ColorRect.new()
    panel.color = Color(0.002,0.003,0.006,0.96)
    panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root_ui.add_child(panel)
    var l := Label.new()
    l.text = headline + "\n" + subtitle
    l.set_anchors_preset(Control.PRESET_CENTER)
    l.position = Vector2(-380,-100)
    l.size = Vector2(760,200)
    l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    l.add_theme_font_size_override("font_size",30)
    l.add_theme_color_override("font_color",Color(0.88,0.88,0.9))
    panel.add_child(l)
    var restart := Button.new()
    restart.text = "MAIN LAGI"
    restart.set_anchors_preset(Control.PRESET_CENTER)
    restart.position = Vector2(-100,70)
    restart.size = Vector2(200,58)
    panel.add_child(restart)
    restart.pressed.connect(func(): get_tree().reload_current_scene())
