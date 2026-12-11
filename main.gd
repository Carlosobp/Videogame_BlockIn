# Blockout-inspired 3D falling-block game — independent Godot implementation.
# Inspired by the 1989 game Blockout, developed by P.Z.Karen Co. Development Group.
# Reference: https://archive.org/details/msdos_Blockout_1989
# Author: Carlos Omar Barreto Peña
# GitHub: https://github.com/Carlosobp
# This project is a new implementation and is not presented as an official release.

extends Node3D

# Default pit dimensions; the setup screen can change these before a new game.
var ancho_pozo: int = 4
var largo_pozo: int = 4
var alto_pozo: int = 10

# Supported pit and level ranges used by the setup screen.
const MIN_XY := 3
const MAX_XY := 7
const MIN_ALTO := 6
const MAX_ALTO := 18
const TOTAL_POSICIONES_BARRA := 19

# Layout tuning: 0.94 uses 94% of the right-hand column width.
const RATIO_ANCHO_CAJAS_DATO := 0.94

# Shared vertical bounds for the game grid and both side columns, as screen percentages.
const GRID_TOP_PCT := 0.14
const GRID_BOTTOM_PCT := 0.86

# Pixel/time thresholds used to distinguish swipes from a double-tap drop gesture.
const UMBRAL_SWIPE_PX := 28.0
const VENTANA_DOBLE_TAP_SEG := 0.30
const DISTANCIA_MAX_DOBLE_TAP_PX := 40.0

# Change this resource path if the background music file has a different name or format.
const RUTA_MUSICA := "res://musica.ogg"

const PUNTOS_POR_CELDA_APOYADA := 5
const PUNTOS_POR_NIVEL_COMPLETO := 100
const MAX_TOP_SCORES := 10
const MAX_NOMBRE_LEN := 10
const RUTA_HALL_OF_FAME := "user://hall_of_fame.json"

# Credits shown in-game. The original-game attribution is separate from this project's authorship.
const AUTOR_NOMBRE := "Carlos Omar Barreto Peña"
const AUTOR_GITHUB := "github.com/Carlosobp"
const CREDITOS_BLOCKOUT := "Alexander Ustaszewski, Mirek Zabłocki, Maciej Markuszewski, Dorota Błaszczak\n(P. Z. K. Co. Development Group)"

const IDIOMAS := ["EN", "SP", "FR", "DE", "IT"]
# Display names for the language selector; translation keys are shared across languages.
const NOMBRES_IDIOMA := {
	"EN": "English",
	"SP": "Español",
	"FR": "Français",
	"DE": "Deutsch",
	"IT": "Italiano"
}

# All visible UI strings live here so the same screens can be localized consistently.
const TRADUCCIONES := {
	"EN": {
		"level": "LEVEL",
		"score": "SCORE",
		"cubes_played": "CUBES PLAYED",
		"high_score": "HIGH SCORE",
		"pit": "PIT",
		"game_over": "GAME\nOVER",
		"paused": "PAUSED\n(P)",
		"press_enter": "PRESS ENTER",
		"hof_title": "✦  H A L L   O F   F A M E  ✦",
		"hof_pit": "Pit: %s",
		"hof_name_prompt": "Name (A-Z, 0-9, max 10) + ENTER",
		"menu_start": "Start Game",
		"menu_setup": "Setup",
		"menu_help": "Help",
		"menu_quit": "Quit Game",
		"setup_title": "SETUP",
		"setup_start_level": "Starting Level",
		"setup_width": "Width",
		"setup_length": "Length",
		"setup_depth": "Depth",
		"setup_language": "Language",
		"setup_credits": "Credits",
		"setup_open_action": "View",
		"setup_music_hint": "Music toggles on and off with the O key",
		"setup_nav_hint": "▲/▼ Field  •  ◀/▶ Value  •  ENTER Confirm",
		"help_rot_ccw": "rotate counter-clockwise",
		"help_rot_cw": "rotate clockwise",
		"help_main_menu": "Main Menu",
		"help_space": "SPACE BAR",
		"help_space_desc": "drop block",
		"help_cursor": "Cursor keys",
		"help_cursor_desc": "move block",
		"help_p": "P",
		"help_p_desc": "pause/resume game",
		"help_o": "O",
		"help_o_desc": "sound off/on",
		"help_esc": "ESC",
		"help_esc_desc": "abort game",
		"credits_title": "CREDITS",
		"credits_based_on": "Based on the game BlockOut developed by:",
		"credits_developed_by": "Developed by:",
		"credits_back_hint": "ENTER or ESC to return to Setup"
	},
	"SP": {
		"level": "NIVEL",
		"score": "PUNTOS",
		"cubes_played": "PIEZAS JUGADAS",
		"high_score": "RÉCORD",
		"pit": "POZO",
		"game_over": "FIN DEL\nJUEGO",
		"paused": "PAUSA\n(P)",
		"press_enter": "PULSA ENTER",
		"hof_title": "✦  S A L Ó N   D E   L A   F A M A  ✦",
		"hof_pit": "Pozo: %s",
		"hof_name_prompt": "Nombre (A-Z, 0-9, máx. 10) + ENTER",
		"menu_start": "Iniciar juego",
		"menu_setup": "Configuración",
		"menu_help": "Ayuda",
		"menu_quit": "Salir del juego",
		"setup_title": "CONFIGURACIÓN",
		"setup_start_level": "Nivel inicial",
		"setup_width": "Ancho",
		"setup_length": "Largo",
		"setup_depth": "Profundidad",
		"setup_language": "Idioma",
		"setup_credits": "Créditos",
		"setup_open_action": "Ver",
		"setup_music_hint": "La música se activa o apaga con la tecla O",
		"setup_nav_hint": "▲/▼ Campo  •  ◀/▶ Valor  •  ENTER Confirmar",
		"help_rot_ccw": "rotar antihorario",
		"help_rot_cw": "rotar horario",
		"help_main_menu": "Menú Principal",
		"help_space": "SPACE BAR",
		"help_space_desc": "caída rápida",
		"help_cursor": "Teclas cursor",
		"help_cursor_desc": "mover pieza",
		"help_p": "P",
		"help_p_desc": "pausar/continuar",
		"help_o": "O",
		"help_o_desc": "sonido on/off",
		"help_esc": "ESC",
		"help_esc_desc": "abortar partida",
		"credits_title": "CRÉDITOS",
		"credits_based_on": "Basado en el juego BlockOut desarrollado por:",
		"credits_developed_by": "Desarrollado por:",
		"credits_back_hint": "ENTER o ESC para volver a Configuración"
	},
	"FR": {
		"level": "NIVEAU",
		"score": "SCORE",
		"cubes_played": "PIÈCES JOUÉES",
		"high_score": "MEILLEUR SCORE",
		"pit": "PUITS",
		"game_over": "FIN DE\nPARTIE",
		"paused": "PAUSE\n(P)",
		"press_enter": "APPUYER SUR ENTRÉE",
		"hof_title": "✦  T A B L E A U   D ' H O N N E U R  ✦",
		"hof_pit": "Puits : %s",
		"hof_name_prompt": "Nom (A-Z, 0-9, max 10) + ENTRÉE",
		"menu_start": "Démarrer la partie",
		"menu_setup": "Configuration",
		"menu_help": "Aide",
		"menu_quit": "Quitter le jeu",
		"setup_title": "CONFIGURATION",
		"setup_start_level": "Niveau initial",
		"setup_width": "Largeur",
		"setup_length": "Longueur",
		"setup_depth": "Profondeur",
		"setup_language": "Langue",
		"setup_credits": "Crédits",
		"setup_open_action": "Voir",
		"setup_music_hint": "La musique s'active/coupe avec la touche O",
		"setup_nav_hint": "▲/▼ Champ  •  ◀/▶ Valeur  •  ENTRÉE Valider",
		"help_rot_ccw": "rotation antihoraire",
		"help_rot_cw": "rotation horaire",
		"help_main_menu": "Menu Principal",
		"help_space": "SPACE BAR",
		"help_space_desc": "chute rapide",
		"help_cursor": "Touches fléchées",
		"help_cursor_desc": "déplacer pièce",
		"help_p": "P",
		"help_p_desc": "pause/reprendre",
		"help_o": "O",
		"help_o_desc": "son on/off",
		"help_esc": "ESC",
		"help_esc_desc": "annuler partie",
		"credits_title": "CRÉDITS",
		"credits_based_on": "Basé sur le jeu BlockOut développé par :",
		"credits_developed_by": "Développé par :",
		"credits_back_hint": "ENTRÉE ou ÉCHAP pour revenir à Configuration"
	},
	"DE": {
		"level": "STUFE",
		"score": "PUNKTE",
		"cubes_played": "STEINE GESPIELT",
		"high_score": "REKORD",
		"pit": "SCHACHT",
		"game_over": "SPIEL\nVORBEI",
		"paused": "PAUSE\n(P)",
		"press_enter": "ENTER DRÜCKEN",
		"hof_title": "✦  R U H M E S H A L L E  ✦",
		"hof_pit": "Schacht: %s",
		"hof_name_prompt": "Name (A-Z, 0-9, max. 10) + ENTER",
		"menu_start": "Spiel starten",
		"menu_setup": "Einstellungen",
		"menu_help": "Hilfe",
		"menu_quit": "Spiel beenden",
		"setup_title": "EINSTELLUNGEN",
		"setup_start_level": "Startstufe",
		"setup_width": "Breite",
		"setup_length": "Länge",
		"setup_depth": "Tiefe",
		"setup_language": "Sprache",
		"setup_credits": "Credits",
		"setup_open_action": "Anzeigen",
		"setup_music_hint": "Musik ein/aus mit Taste O",
		"setup_nav_hint": "▲/▼ Feld  •  ◀/▶ Wert  •  ENTER Bestätigen",
		"help_rot_ccw": "gegen Uhrzeigersinn drehen",
		"help_rot_cw": "im Uhrzeigersinn drehen",
		"help_main_menu": "Hauptmenü",
		"help_space": "SPACE BAR",
		"help_space_desc": "Block fallen lassen",
		"help_cursor": "Pfeiltasten",
		"help_cursor_desc": "Block bewegen",
		"help_p": "P",
		"help_p_desc": "Spiel pause/fortsetzen",
		"help_o": "O",
		"help_o_desc": "Ton ein/aus",
		"help_esc": "ESC",
		"help_esc_desc": "Spiel abbrechen",
		"credits_title": "CREDITS",
		"credits_based_on": "Basierend auf dem Spiel BlockOut, entwickelt von:",
		"credits_developed_by": "Entwickelt von:",
		"credits_back_hint": "ENTER oder ESC für zurück zu Einstellungen"
	},
	"IT": {
		"level": "LIVELLO",
		"score": "PUNTI",
		"cubes_played": "PEZZI GIOCATI",
		"high_score": "RECORD",
		"pit": "POZZO",
		"game_over": "FINE\nPARTITA",
		"paused": "PAUSA\n(P)",
		"press_enter": "PREMI INVIO",
		"hof_title": "✦  A L B O   D ' O R O  ✦",
		"hof_pit": "Pozzo: %s",
		"hof_name_prompt": "Nome (A-Z, 0-9, max 10) + INVIO",
		"menu_start": "Inizia partita",
		"menu_setup": "Impostazioni",
		"menu_help": "Aiuto",
		"menu_quit": "Esci dal gioco",
		"setup_title": "IMPOSTAZIONI",
		"setup_start_level": "Livello iniziale",
		"setup_width": "Larghezza",
		"setup_length": "Lunghezza",
		"setup_depth": "Profondità",
		"setup_language": "Lingua",
		"setup_credits": "Crediti",
		"setup_open_action": "Vedi",
		"setup_music_hint": "Musica attiva/disattiva con tasto O",
		"setup_nav_hint": "▲/▼ Campo  •  ◀/▶ Valore  •  INVIO Conferma",
		"help_rot_ccw": "ruota antiorario",
		"help_rot_cw": "ruota orario",
		"help_main_menu": "Menu Principale",
		"help_space": "SPACE BAR",
		"help_space_desc": "rilascia blocco",
		"help_cursor": "Tasti cursore",
		"help_cursor_desc": "muovi blocco",
		"help_p": "P",
		"help_p_desc": "pausa/riprendi",
		"help_o": "O",
		"help_o_desc": "audio on/off",
		"help_esc": "ESC",
		"help_esc_desc": "interrompi partita",
		"credits_title": "CREDITI",
		"credits_based_on": "Basato sul gioco BlockOut sviluppato da:",
		"credits_developed_by": "Sviluppato da:",
		"credits_back_hint": "INVIO o ESC per tornare a Impostazioni"
	}
}

# Modal/game states are used to route input and control which interface is visible.
enum EstadoJuego { JUGANDO, PAUSADO, GAME_OVER, HALL_OF_FAME_NOMBRE, HALL_OF_FAME_MENU, SETUP_MODAL, HELP_MODAL, CREDITS_MODAL }

# Setup and Help menu navigation settings.
const TOTAL_FILAS_SETUP := 6
const TECLAS_ROTACION := ["Q", "W", "E", "A", "S", "D"]
const INDICE_PIEZA_J_AYUDA := 4
const FILAS_HELP_INTERACTIVAS := 3 # 0: Q W E, 1: A S D, 2: Main Menu

# Runtime game state: the pit grid, locked cubes, active piece, and its wireframe meshes.
var bloque_escena := preload("res://bloq.tscn")
var pozo := []
var bloques_fijos_nodos: Array[Node] = []
var malla_pieza_activa: MeshInstance3D = null
var malla_reticula_pozo: MeshInstance3D = null

var reproductor_musica: AudioStreamPlayer = null
var musica_activa: bool = true

var indice_idioma: int = 0

var fuente_unicode: SystemFont = null
var fuente_monospace: SystemFont = null

var estado_actual: int = EstadoJuego.JUGANDO
var nivel_inicial_setup: int = 0
var ancho_setup: int = 4
var largo_setup: int = 4
var alto_setup: int = 10
var fila_setup_sel: int = 0
var fila_help_sel: int = 0

var nivel: int = 0
var puntaje: int = 0
var high_score: int = 0
var fichas_jugadas: int = 0
var temporizador_caida: float = 0.0

var pieza_actual_tipo: int = 0
var pieza_actual_pos: Vector3i = Vector3i(1, 0, 1)
var pieza_actual_offsets: Array[Vector3i] = []

# Help-screen preview state. The demo viewport is created only while Help is open.
var angulo_demo_help: float = 0.0
var malla_demo_help: MeshInstance3D = null
var fondo_ayuda_negro: ColorRect = null
var contenedor_demo_help: SubViewportContainer = null
var viewport_demo_help: SubViewport = null
var mundo_demo_help: Node3D = null

# Touch gesture tracking: swipes move the active piece and a double tap drops it.
var toque_activo_idx: int = -1
var acumulador_swipe: Vector2 = Vector2.ZERO
var hubo_arrastre_toque: bool = false
var ultimo_tap_tiempo_seg: float = -10.0
var ultima_tap_pos: Vector2 = Vector2.ZERO

# High scores are grouped by pit dimensions so different board sizes have separate records.
var hall_of_fame_por_pit: Dictionary = {}
var clave_pit_actual: String = "4x4x10"
var indice_nuevo_record: int = -1
var nombre_ingresado: String = ""
var opcion_menu_seleccionada: int = 0

# References to dynamically-created HUD controls; stored here for later updates.
var panel_izq: PanelContainer
var vbox_der_ext: VBoxContainer
var logo_rect: TextureRect
var panel_der: PanelContainer
var lbl_nivel_titulo: Label
var lbl_nivel_valor: Label
var marco_barra_19: PanelContainer
var vbox_barra_19: VBoxContainer
var celdas_barra_19: Array[PanelContainer] = []
var rellenos_barra_19: Array[ColorRect] = []
var t_score: Label
var t_cubes: Label
var t_high: Label
var t_pit: Label
var etiquetas_der_titulo: Array[Label] = []
var cajas_dato_der: Array[PanelContainer] = []
var lbl_score_valor: Label
var lbl_cubes_valor: Label
var panel_game_over: PanelContainer
var lbl_game_over_texto: Label
var panel_press_enter: PanelContainer
var lbl_press_enter_texto: Label
var lbl_high_score_valor: Label
var lbl_pit_valor: Label

# Touch-only controls. Keyboard input continues through the normal input handlers.
var barra_botones_rotacion: HBoxContainer
var botones_rotacion: Array[Button] = []
var btn_bocina_movil: Button = null

# Menu, setup, Help, and credits nodes share a canvas layer and are toggled by game state.
var capa_hof: Control
var lbl_hof_titulo: Label
var lbl_hof_pit_titulo: Label
var filas_hof_labels: Array[Dictionary] = []
var lbl_instruccion_hof: Label
var caja_menu_hof: VBoxContainer
var botones_menu_hof: Array[Label] = []
var panel_setup: PanelContainer
var lbl_setup_titulo: Label
var setup_filas_ui: Array[Dictionary] = []
var lbl_setup_musica: Label
var lbl_setup_nav: Label

var panel_help: Control
var lbl_help_q: Label
var lbl_help_w: Label
var lbl_help_e: Label
var lbl_help_a: Label
var lbl_help_s: Label
var lbl_help_d: Label
var lbl_help_rot_ccw: Label
var lbl_help_rot_cw: Label
var lbl_help_main_menu: Label
var lbl_help_space_k: Label
var lbl_help_space_d: Label
var lbl_help_cursor_k: Label
var lbl_help_cursor_d: Label
var lbl_help_p_k: Label
var lbl_help_p_d: Label
var lbl_help_o_k: Label
var lbl_help_o_d: Label
var lbl_help_esc_k: Label
var lbl_help_esc_d: Label

var panel_credits: PanelContainer
var lbl_credits_titulo: Label
var lbl_credits_based_on: Label
var lbl_credits_original_devs: Label
var lbl_credits_dev_by: Label
var lbl_credits_author: Label
var lbl_credits_github: Label
var lbl_credits_hint: Label

# Each piece is a list of four cell offsets in pit coordinates (x, y, z).
# y is the falling axis; x and z span the horizontal floor of the 3D pit.
const PIEZAS_CLASICAS := [
	[Vector3i(-1, 0, 0), Vector3i(0, 0, 0), Vector3i(1, 0, 0), Vector3i(2, 0, 0)],
	[Vector3i(0, 0, 0), Vector3i(1, 0, 0), Vector3i(0, 0, 1), Vector3i(1, 0, 1)],
	[Vector3i(-1, 0, 0), Vector3i(0, 0, 0), Vector3i(1, 0, 0), Vector3i(0, 0, 1)],
	[Vector3i(-1, 0, 0), Vector3i(0, 0, 0), Vector3i(1, 0, 0), Vector3i(1, 0, 1)],
	[Vector3i(-1, 0, 0), Vector3i(0, 0, 0), Vector3i(1, 0, 0), Vector3i(-1, 0, 1)],
	[Vector3i(0, 0, 0), Vector3i(1, 0, 0), Vector3i(-1, 0, 1), Vector3i(0, 0, 1)],
	[Vector3i(-1, 0, 0), Vector3i(0, 0, 0), Vector3i(0, 0, 1), Vector3i(1, 0, 1)]
]

# Locked cubes use a repeating color palette based on the level where they landed.
const COLORES_POR_NIVEL := [
	Color(0.0, 0.9, 0.95), Color(0.1, 0.85, 0.2), Color(0.95, 0.85, 0.0),
	Color(0.95, 0.5, 0.0), Color(0.9, 0.1, 0.15), Color(0.65, 0.15, 0.95),
	Color(0.1, 0.35, 0.95), Color(0.95, 0.2, 0.65), Color(0.2, 0.95, 0.65),
	Color(0.75, 0.75, 0.75)
]

# 7x9 bitmap glyphs used to draw the small BLOCK IN logo without an external image.
const FUENTE_PIXEL_7X9 := {
	"B": ["1111110", "1111111", "1100011", "1111110", "1111111", "1100011", "1100011", "1111111", "1111110"],
	"L": ["1110000", "1110000", "1110000", "1110000", "1110000", "1110000", "1110000", "1111111", "1111111"],
	"O": ["0111110", "1111111", "1100011", "1100011", "1100011", "1100011", "1100011", "1111111", "0111110"],
	"C": ["0111111", "1111111", "1110000", "1110000", "1110000", "1110000", "1110000", "1111111", "0111111"],
	"K": ["1110111", "1110110", "1111100", "1111000", "1111100", "1110110", "1110111", "1110011", "1110011"],
	"I": ["1111111", "1111111", "0011100", "0011100", "0011100", "0011100", "0011100", "1111111", "1111111"],
	"N": ["1110011", "1111011", "1111111", "1101111", "1100111", "1100011", "1100011", "1100011", "1100011"]
}

# Initialize persistent data and interface nodes before starting the first round.
func _ready() -> void:
	randomize()
	configurar_fuentes()
	configurar_musica()
	cargar_hall_of_fame()
	construir_interfaz_hud()
	aplicar_idioma()
	iniciar_partida()

# Touch controls are enabled on mobile devices or on systems with a touch display.
func es_entorno_movil_o_tactil() -> bool:
	return (OS.get_name() in ["Android", "iOS"]) or DisplayServer.is_touchscreen_available()

# Resolve a UI translation key, falling back to English and then to the key itself.
func t_str(clave: String) -> String:
	var cod_idioma: String = IDIOMAS[clampi(indice_idioma, 0, IDIOMAS.size() - 1)]
	var dict_idioma: Dictionary = TRADUCCIONES.get(cod_idioma, TRADUCCIONES["EN"])
	if dict_idioma.has(clave):
		return str(dict_idioma[clave])
	return str(TRADUCCIONES["EN"].get(clave, clave))

func obtener_claves_menu() -> Array[String]:
	return [t_str("menu_start"), t_str("menu_setup"), t_str("menu_help"), t_str("menu_quit")]

# Refresh all existing labels after the language setting changes.
func aplicar_idioma() -> void:
	if lbl_nivel_titulo != null:
		lbl_nivel_titulo.text = t_str("level")
	if t_score != null:
		t_score.text = t_str("score")
	if t_cubes != null:
		t_cubes.text = t_str("cubes_played")
	if t_high != null:
		t_high.text = t_str("high_score")
	if t_pit != null:
		t_pit.text = t_str("pit")
	if lbl_game_over_texto != null:
		lbl_game_over_texto.text = t_str("paused") if estado_actual == EstadoJuego.PAUSADO else t_str("game_over")
	if lbl_press_enter_texto != null:
		lbl_press_enter_texto.text = t_str("press_enter")
	if lbl_hof_titulo != null:
		lbl_hof_titulo.text = t_str("hof_title")
	if lbl_hof_pit_titulo != null:
		lbl_hof_pit_titulo.text = t_str("hof_pit") % clave_pit_actual
	if lbl_instruccion_hof != null:
		lbl_instruccion_hof.text = t_str("hof_name_prompt")
	if lbl_setup_titulo != null:
		lbl_setup_titulo.text = t_str("setup_title")
	if lbl_setup_musica != null:
		lbl_setup_musica.text = t_str("setup_music_hint")
	if lbl_setup_nav != null:
		lbl_setup_nav.text = t_str("setup_nav_hint")

	if lbl_help_rot_ccw != null:
		lbl_help_rot_ccw.text = t_str("help_rot_ccw")
	if lbl_help_rot_cw != null:
		lbl_help_rot_cw.text = t_str("help_rot_cw")
	if lbl_help_space_k != null:
		lbl_help_space_k.text = t_str("help_space")
	if lbl_help_space_d != null:
		lbl_help_space_d.text = t_str("help_space_desc")
	if lbl_help_cursor_k != null:
		lbl_help_cursor_k.text = t_str("help_cursor")
	if lbl_help_cursor_d != null:
		lbl_help_cursor_d.text = t_str("help_cursor_desc")
	if lbl_help_p_k != null:
		lbl_help_p_k.text = t_str("help_p")
	if lbl_help_p_d != null:
		lbl_help_p_d.text = t_str("help_p_desc")
	if lbl_help_o_k != null:
		lbl_help_o_k.text = t_str("help_o")
	if lbl_help_o_d != null:
		lbl_help_o_d.text = t_str("help_o_desc")
	if lbl_help_esc_k != null:
		lbl_help_esc_k.text = t_str("help_esc")
	if lbl_help_esc_d != null:
		lbl_help_esc_d.text = t_str("help_esc_desc")

	if lbl_credits_titulo != null:
		lbl_credits_titulo.text = t_str("credits_title")
	if lbl_credits_based_on != null:
		lbl_credits_based_on.text = t_str("credits_based_on")
	if lbl_credits_original_devs != null:
		lbl_credits_original_devs.text = CREDITOS_BLOCKOUT
	if lbl_credits_dev_by != null:
		lbl_credits_dev_by.text = t_str("credits_developed_by")
	if lbl_credits_author != null:
		lbl_credits_author.text = AUTOR_NOMBRE
	if lbl_credits_github != null:
		lbl_credits_github.text = AUTOR_GITHUB
	if lbl_credits_hint != null:
		lbl_credits_hint.text = t_str("credits_back_hint")

	actualizar_visual_menu_hof()
	actualizar_visual_setup()
	actualizar_visual_help()

# Use installed monospace fonts so the retro interface remains readable across platforms.
func configurar_fuentes() -> void:
	fuente_unicode = SystemFont.new()
	fuente_unicode.font_names = PackedStringArray(["Consolas", "DejaVu Sans Mono", "Courier New", "Monospace"])
	fuente_unicode.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	fuente_unicode.multichannel_signed_distance_field = false

	fuente_monospace = SystemFont.new()
	fuente_monospace.font_names = PackedStringArray(["Consolas", "DejaVu Sans Mono", "Liberation Mono", "Courier New", "Monospace"])
	fuente_monospace.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	fuente_monospace.multichannel_signed_distance_field = false

# Load optional background music; the rest of the game works if the resource is absent.
func configurar_musica() -> void:
	reproductor_musica = AudioStreamPlayer.new()
	reproductor_musica.name = "MusicaFondo"
	add_child(reproductor_musica)
	if ResourceLoader.exists(RUTA_MUSICA):
		var stream := load(RUTA_MUSICA) as AudioStream
		if stream != null:
			if stream is AudioStreamOggVorbis:
				(stream as AudioStreamOggVorbis).loop = true
			reproductor_musica.stream = stream

func actualizar_icono_bocina_movil() -> void:
	if btn_bocina_movil != null:
		btn_bocina_movil.text = "🔊" if musica_activa else "🔇"

# Toggle playback and keep the mobile speaker icon synchronized with the audio state.
func alternar_musica() -> void:
	musica_activa = not musica_activa
	actualizar_icono_bocina_movil()
	if reproductor_musica == null or reproductor_musica.stream == null:
		return
	if musica_activa:
		if not reproductor_musica.playing:
			reproductor_musica.play()
	else:
		reproductor_musica.stop()

# Board dimensions form the key used to keep separate high-score tables per pit size.
func obtener_clave_pit(w: int = ancho_pozo, l: int = largo_pozo, h: int = alto_pozo) -> String:
	return "%dx%dx%d" % [w, l, h]

func obtener_lista_hof(clave: String) -> Array:
	if not hall_of_fame_por_pit.has(clave) or not (hall_of_fame_por_pit[clave] is Array):
		hall_of_fame_por_pit[clave] = []
	return hall_of_fame_por_pit[clave]

func actualizar_high_score_actual() -> void:
	var lista: Array = obtener_lista_hof(clave_pit_actual)
	if lista.size() > 0 and lista[0] is Dictionary:
		high_score = int(lista[0].get("puntaje", 0))
	else:
		high_score = 0

# Reset round state, rebuild the pit, and create the first falling piece.
func iniciar_partida() -> void:
	ancho_pozo = ancho_setup
	largo_pozo = largo_setup
	alto_pozo = alto_setup
	clave_pit_actual = obtener_clave_pit(ancho_pozo, largo_pozo, alto_pozo)
	actualizar_high_score_actual()
	estado_actual = EstadoJuego.JUGANDO
	nivel = nivel_inicial_setup
	puntaje = 0
	fichas_jugadas = 0
	temporizador_caida = 0.0
	indice_nuevo_record = -1
	nombre_ingresado = ""
	toque_activo_idx = -1
	acumulador_swipe = Vector2.ZERO
	hubo_arrastre_toque = false
	if capa_hof != null:
		capa_hof.visible = false
	if panel_setup != null:
		panel_setup.visible = false
	if panel_help != null:
		panel_help.visible = false
	if fondo_ayuda_negro != null:
		fondo_ayuda_negro.visible = false
	if panel_credits != null:
		panel_credits.visible = false
	destruir_demo_help()
	actualizar_visibilidad_controles_tactiles()
	if musica_activa and reproductor_musica != null and reproductor_musica.stream != null:
		reproductor_musica.play(0.0)
	crear_reticula_pozo()
	crear_pozo_vacio()
	reconstruir_mallas_pozo()
	actualizar_hud()
	alinear_columnas_a_rejilla()
	generar_nueva_pieza_arriba()

func alternar_pausa() -> void:
	if estado_actual == EstadoJuego.JUGANDO:
		estado_actual = EstadoJuego.PAUSADO
		actualizar_visibilidad_controles_tactiles()
		actualizar_hud()
	elif estado_actual == EstadoJuego.PAUSADO:
		estado_actual = EstadoJuego.JUGANDO
		actualizar_visibilidad_controles_tactiles()
		actualizar_hud()

func abortar_partida_a_hof() -> void:
	if estado_actual == EstadoJuego.JUGANDO or estado_actual == EstadoJuego.PAUSADO:
		estado_actual = EstadoJuego.GAME_OVER
		actualizar_visibilidad_controles_tactiles()
		if malla_pieza_activa != null and is_instance_valid(malla_pieza_activa):
			malla_pieza_activa.queue_free()
			malla_pieza_activa = null
		abrir_hall_of_fame()

func actualizar_visibilidad_controles_tactiles() -> void:
	var es_movil := es_entorno_movil_o_tactil()
	if barra_botones_rotacion != null:
		barra_botones_rotacion.visible = (estado_actual == EstadoJuego.JUGANDO and es_movil)
	if btn_bocina_movil != null:
		btn_bocina_movil.visible = es_movil
		actualizar_icono_bocina_movil()

# Convert the current level into the delay between automatic downward moves.
func obtener_intervalo_caida() -> float:
	if nivel <= 2:
		return 2.2 - float(nivel) * 0.1
	elif nivel <= 20:
		var t: float = float(nivel - 2) / float(20 - 2)
		return lerpf(2.0, 0.1, t)
	else:
		return maxf(0.02, 0.1 - float(nivel - 20) * 0.005)

# Main frame loop: update layout and Help animation, then advance gameplay when active.
func _process(delta: float) -> void:
	sincronizar_visibilidad_ayuda()
	alinear_columnas_a_rejilla()
	actualizar_visibilidad_controles_tactiles()

	if estado_actual == EstadoJuego.HELP_MODAL:
		# Keep the phase unwrapped so it does not jump backward when a full turn completes.
		angulo_demo_help += delta * 1.15
		actualizar_malla_demo_help()
		return

	if estado_actual != EstadoJuego.JUGANDO:
		return

	temporizador_caida += delta
	if temporizador_caida >= obtener_intervalo_caida():
		temporizador_caida = 0.0
		intentar_descender_un_nivel()

# Fit HUD columns to the same viewport proportions used by the central play field.
func alinear_columnas_a_rejilla() -> void:
	if panel_izq == null or vbox_der_ext == null:
		return
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	if vp_size.x <= 1.0 or vp_size.y <= 1.0:
		return

	var top_px: float = vp_size.y * GRID_TOP_PCT
	var bottom_px: float = vp_size.y * GRID_BOTTOM_PCT
	var alto_grid_px: float = maxf(120.0, bottom_px - top_px)

	var lado_grid_px: float = minf(alto_grid_px, vp_size.x * 0.56)
	top_px = (vp_size.y - lado_grid_px) * 0.5
	bottom_px = top_px + lado_grid_px

	var left_grid_px: float = (vp_size.x - lado_grid_px) * 0.5
	var right_grid_px: float = left_grid_px + lado_grid_px

	var escala_h: float = clampf(vp_size.y / 1080.0, 0.65, 1.0)
	var escala_w: float = clampf(vp_size.x / 1920.0, 0.65, 1.0)
	var escala: float = minf(escala_h, escala_w)

	var ancho_izq: float = clampf(60.0 * escala_w, 40.0, maxf(40.0, left_grid_px - 4.0))
	var ancho_logo_obj: float = clampf(154.0 * escala_w, 96.0, maxf(96.0, vp_size.x - right_grid_px - 4.0))
	var ancho_der: float = ancho_logo_obj
	var hueco_px: float = 0.0

	panel_izq.anchor_left = 0.0
	panel_izq.anchor_right = 0.0
	panel_izq.anchor_top = 0.0
	panel_izq.anchor_bottom = 0.0
	panel_izq.offset_left = maxf(2.0, left_grid_px - hueco_px - ancho_izq)
	panel_izq.offset_right = panel_izq.offset_left + ancho_izq
	panel_izq.offset_top = top_px
	panel_izq.offset_bottom = bottom_px

	vbox_der_ext.anchor_left = 0.0
	vbox_der_ext.anchor_right = 0.0
	vbox_der_ext.anchor_top = 0.0
	vbox_der_ext.anchor_bottom = 0.0
	vbox_der_ext.offset_left = minf(vp_size.x - ancho_der - 2.0, right_grid_px + hueco_px)
	vbox_der_ext.offset_right = vbox_der_ext.offset_left + ancho_der
	vbox_der_ext.offset_top = top_px
	vbox_der_ext.offset_bottom = bottom_px

	if logo_rect != null:
		logo_rect.custom_minimum_size = Vector2(ancho_logo_obj, clampf(lado_grid_px * 0.11, 32.0, 66.0))

	var fs_titulo: int = maxi(14, int(round(20.0 * escala)))
	var fs_valor_destacado: int = maxi(19, int(round(28.0 * escala)))
	var fs_valor: int = maxi(17, int(round(26.0 * escala)))
	var fs_sub: int = maxi(13, int(round(17.0 * escala)))

	if lbl_nivel_titulo != null:
		lbl_nivel_titulo.add_theme_font_size_override("font_size", fs_titulo)
	if lbl_nivel_valor != null:
		lbl_nivel_valor.add_theme_font_size_override("font_size", fs_valor_destacado)
	for lbl_t in etiquetas_der_titulo:
		if is_instance_valid(lbl_t):
			lbl_t.add_theme_font_size_override("font_size", fs_sub)
	if lbl_score_valor != null:
		lbl_score_valor.add_theme_font_size_override("font_size", fs_valor_destacado)
	for lbl_v in [lbl_cubes_valor, lbl_high_score_valor, lbl_pit_valor]:
		if lbl_v != null:
			lbl_v.add_theme_font_size_override("font_size", fs_valor)
	if lbl_game_over_texto != null:
		lbl_game_over_texto.add_theme_font_size_override("font_size", maxi(16, int(round(22.0 * escala))))

	var ancho_util_der: float = maxf(54.0, ancho_der - 8.0)
	var ancho_caja_dato: float = maxf(48.0, ancho_util_der * RATIO_ANCHO_CAJAS_DATO)
	for caja in cajas_dato_der:
		if is_instance_valid(caja):
			if caja == panel_game_over:
				caja.custom_minimum_size = Vector2(maxf(68.0, ancho_util_der * 0.96), maxf(54.0, 64.0 * escala))
			else:
				caja.custom_minimum_size = Vector2(ancho_caja_dato, maxf(34.0, 40.0 * escala))

# Route keyboard and touch events according to the active game/menu state.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		manejar_screen_touch(event as InputEventScreenTouch)
		return
	if event is InputEventScreenDrag:
		manejar_screen_drag(event as InputEventScreenDrag)
		return

	if event.is_action_pressed("ui_cancel"):
		if estado_actual in [EstadoJuego.JUGANDO, EstadoJuego.PAUSADO]:
			abortar_partida_a_hof()
			return
		elif estado_actual == EstadoJuego.HELP_MODAL:
			cerrar_pantalla_ayuda_a_hof()
			return

	if not (event is InputEventKey and event.pressed and not event.echo):
		return

	if event.keycode == KEY_O:
		alternar_musica()
		return

	if event.keycode == KEY_P and estado_actual in [EstadoJuego.JUGANDO, EstadoJuego.PAUSADO]:
		alternar_pausa()
		return

	if event.keycode == KEY_ESCAPE and estado_actual in [EstadoJuego.JUGANDO, EstadoJuego.PAUSADO]:
		abortar_partida_a_hof()
		return

	match estado_actual:
		EstadoJuego.JUGANDO:
			manejar_input_jugando(event)
		EstadoJuego.PAUSADO:
			pass
		EstadoJuego.GAME_OVER:
			if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
				abrir_hall_of_fame()
		EstadoJuego.HALL_OF_FAME_NOMBRE:
			manejar_input_nombre_hof(event)
		EstadoJuego.HALL_OF_FAME_MENU:
			manejar_input_menu_hof(event)
		EstadoJuego.SETUP_MODAL:
			manejar_input_setup(event)
		EstadoJuego.HELP_MODAL:
			manejar_input_help(event)
		EstadoJuego.CREDITS_MODAL:
			manejar_input_credits(event)

# Record touch-down and interpret a tap on release; two quick taps trigger a hard drop.
func manejar_screen_touch(ev: InputEventScreenTouch) -> void:
	if estado_actual != EstadoJuego.JUGANDO:
		return
	if ev.pressed:
		if toque_activo_idx == -1:
			toque_activo_idx = ev.index
			acumulador_swipe = Vector2.ZERO
			hubo_arrastre_toque = false
	else:
		if ev.index == toque_activo_idx:
			var ahora_seg: float = float(Time.get_ticks_msec()) * 0.001
			if not hubo_arrastre_toque:
				var dt: float = ahora_seg - ultimo_tap_tiempo_seg
				var dist: float = ev.position.distance_to(ultima_tap_pos)
				if dt > 0.0 and dt <= VENTANA_DOBLE_TAP_SEG and dist <= DISTANCIA_MAX_DOBLE_TAP_PX:
					caer_hasta_el_fondo()
					temporizador_caida = 0.0
					ultimo_tap_tiempo_seg = -10.0
				else:
					ultimo_tap_tiempo_seg = ahora_seg
					ultima_tap_pos = ev.position
			toque_activo_idx = -1
			acumulador_swipe = Vector2.ZERO
			hubo_arrastre_toque = false

# Convert accumulated drag distance into one or more cell-by-cell pit movements.
func manejar_screen_drag(ev: InputEventScreenDrag) -> void:
	if estado_actual != EstadoJuego.JUGANDO:
		return
	if ev.index != toque_activo_idx:
		return
	acumulador_swipe += ev.relative
	if acumulador_swipe.length() >= UMBRAL_SWIPE_PX:
		hubo_arrastre_toque = true
	while absf(acumulador_swipe.x) >= UMBRAL_SWIPE_PX:
		if acumulador_swipe.x > 0.0:
			intentar_mover(Vector3i(1, 0, 0))
			acumulador_swipe.x -= UMBRAL_SWIPE_PX
		else:
			intentar_mover(Vector3i(-1, 0, 0))
			acumulador_swipe.x += UMBRAL_SWIPE_PX
	while absf(acumulador_swipe.y) >= UMBRAL_SWIPE_PX:
		if acumulador_swipe.y > 0.0:
			intentar_mover(Vector3i(0, 0, 1))
			acumulador_swipe.y -= UMBRAL_SWIPE_PX
		else:
			intentar_mover(Vector3i(0, 0, -1))
			acumulador_swipe.y += UMBRAL_SWIPE_PX

# Keyboard controls for lateral movement, hard drop, pause, sound, and 3D rotation.
func manejar_input_jugando(event: InputEventKey) -> void:
	match event.keycode:
		KEY_LEFT: intentar_mover(Vector3i(-1, 0, 0))
		KEY_RIGHT: intentar_mover(Vector3i(1, 0, 0))
		KEY_UP: intentar_mover(Vector3i(0, 0, -1))
		KEY_DOWN: intentar_mover(Vector3i(0, 0, 1))
		KEY_SPACE:
			caer_hasta_el_fondo()
			temporizador_caida = 0.0
		KEY_Q: intentar_rotar("Q")
		KEY_A: intentar_rotar("A")
		KEY_W: intentar_rotar("W")
		KEY_S: intentar_rotar("S")
		KEY_E: intentar_rotar("E")
		KEY_D: intentar_rotar("D")

# Move the active piece down until blocked, then lock it and continue the round.
func caer_hasta_el_fondo() -> void:
	while posicion_valida(pieza_actual_pos + Vector3i(0, 1, 0), pieza_actual_offsets):
		pieza_actual_pos += Vector3i(0, 1, 0)
	actualizar_malla_pieza_activa()
	fijar_pieza_actual()
	limpiar_niveles_completos()
	reconstruir_mallas_pozo()
	actualizar_hud()
	generar_nueva_pieza_arriba()

# Select a piece shape and center its starting footprint within the current pit.
func generar_nueva_pieza_arriba() -> void:
	pieza_actual_tipo = randi() % PIEZAS_CLASICAS.size()
	pieza_actual_offsets.clear()
	for item in PIEZAS_CLASICAS[pieza_actual_tipo]:
		var v: Vector3i = item
		pieza_actual_offsets.append(v)

	var min_x := 0
	var max_x := 0
	var min_z := 0
	var max_z := 0
	for off in pieza_actual_offsets:
		min_x = mini(min_x, off.x)
		max_x = maxi(max_x, off.x)
		min_z = mini(min_z, off.z)
		max_z = maxi(max_z, off.z)

	var mitad_x: int = int(float(ancho_pozo) * 0.5)
	var mitad_z: int = int(float(largo_pozo) * 0.5)
	var base_x: int = clampi(mitad_x, -min_x, maxi(-min_x, ancho_pozo - 1 - max_x))
	var base_z: int = clampi(mitad_z, -min_z, maxi(-min_z, largo_pozo - 1 - max_z))
	pieza_actual_pos = Vector3i(base_x, 0, base_z)

	if not posicion_valida(pieza_actual_pos, pieza_actual_offsets):
		estado_actual = EstadoJuego.GAME_OVER
		actualizar_visibilidad_controles_tactiles()
		if malla_pieza_activa != null and is_instance_valid(malla_pieza_activa):
			malla_pieza_activa.queue_free()
			malla_pieza_activa = null
		actualizar_hud()
		return
	fichas_jugadas += 1
	actualizar_hud()
	actualizar_malla_pieza_activa()

# Apply a movement only if every cell of the piece remains inside the pit and unoccupied.
func intentar_mover(delta_pos: Vector3i) -> void:
	var nueva_pos: Vector3i = pieza_actual_pos + delta_pos
	if posicion_valida(nueva_pos, pieza_actual_offsets):
		pieza_actual_pos = nueva_pos
		actualizar_malla_pieza_activa()

# Advance the piece one vertical cell or lock it when the next cell is blocked.
func intentar_descender_un_nivel() -> void:
	var nueva_pos: Vector3i = pieza_actual_pos + Vector3i(0, 1, 0)
	if posicion_valida(nueva_pos, pieza_actual_offsets):
		pieza_actual_pos = nueva_pos
		actualizar_malla_pieza_activa()
	else:
		fijar_pieza_actual()
		limpiar_niveles_completos()
		reconstruir_mallas_pozo()
		actualizar_hud()
		generar_nueva_pieza_arriba()

# Commit each active-piece cell to the pit grid and award support points where applicable.
func fijar_pieza_actual() -> void:
	var celdas_apoyadas: int = 0
	for off in pieza_actual_offsets:
		var cx: int = pieza_actual_pos.x + off.x
		var cy: int = pieza_actual_pos.y + off.y
		var cz: int = pieza_actual_pos.z + off.z
		if cx >= 0 and cx < ancho_pozo and cz >= 0 and cz < largo_pozo and cy >= 0 and cy < alto_pozo:
			var toca_fondo: bool = (cy == alto_pozo - 1)
			var toca_bloque_debajo: bool = (cy + 1 < alto_pozo and pozo[cy + 1][cz][cx] != 0)
			if toca_fondo or toca_bloque_debajo:
				celdas_apoyadas += 1
	for off in pieza_actual_offsets:
		var cx: int = pieza_actual_pos.x + off.x
		var cy: int = pieza_actual_pos.y + off.y
		var cz: int = pieza_actual_pos.z + off.z
		if cx >= 0 and cx < ancho_pozo and cz >= 0 and cz < largo_pozo and cy >= 0 and cy < alto_pozo:
			pozo[cy][cz][cx] = 1
	sumar_puntaje(celdas_apoyadas * PUNTOS_POR_CELDA_APOYADA)

# Update the score and refresh the HUD after a scoring event.
func sumar_puntaje(cantidad: int) -> void:
	puntaje += cantidad
	if puntaje > high_score:
		high_score = puntaje

# Find complete horizontal layers, remove them, lower the remaining stack, and score them.
func limpiar_niveles_completos() -> void:
	var y: int = alto_pozo - 1
	var niveles_limpiados: int = 0
	while y >= 0:
		if nivel_esta_completo(y):
			eliminar_nivel_y_bajar_superiores(y)
			niveles_limpiados += 1
		else:
			y -= 1
	if niveles_limpiados > 0:
		sumar_puntaje(niveles_limpiados * PUNTOS_POR_NIVEL_COMPLETO)

func nivel_esta_completo(gy: int) -> bool:
	for z in range(largo_pozo):
		for x in range(ancho_pozo):
			if pozo[gy][z][x] == 0:
				return false
	return true

func nivel_tiene_fichas(gy: int) -> bool:
	if gy < 0 or gy >= alto_pozo or gy >= pozo.size():
		return false
	for z in range(largo_pozo):
		for x in range(ancho_pozo):
			if pozo[gy][z][x] != 0:
				return true
	return false

# Remove one filled layer from the 3D array and shift all higher layers down by one.
func eliminar_nivel_y_bajar_superiores(nivel_eliminado: int) -> void:
	for y in range(nivel_eliminado, 0, -1):
		for z in range(largo_pozo):
			for x in range(ancho_pozo):
				pozo[y][z][x] = pozo[y - 1][z][x]
	for z in range(largo_pozo):
		for x in range(ancho_pozo):
			pozo[0][z][x] = 0

func reconstruir_mallas_pozo() -> void:
	for nodo in bloques_fijos_nodos:
		if is_instance_valid(nodo):
			nodo.queue_free()
	bloques_fijos_nodos.clear()
	for y in range(alto_pozo):
		var color_nivel: Color = obtener_color_nivel(y)
		for z in range(largo_pozo):
			for x in range(ancho_pozo):
				if pozo[y][z][x] != 0:
					crear_bloque_solido(x, y, z, color_nivel)

func obtener_color_nivel(gy: int) -> Color:
	return COLORES_POR_NIVEL[posmod(gy, COLORES_POR_NIVEL.size())]

func obtener_escala_pozo() -> float:
	var sx: float = 4.0 / float(maxi(1, ancho_pozo))
	var sz: float = 4.0 / float(maxi(1, largo_pozo))
	var sy: float = 10.0 / float(maxi(1, alto_pozo))
	return minf(sx, minf(sz, sy))

func crear_bloque_solido(gx: int, gy: int, gz: int, color_solido: Color) -> void:
	var inst: Node = bloque_escena.instantiate()
	add_child(inst)
	bloques_fijos_nodos.append(inst)
	var s: float = obtener_escala_pozo()
	if inst is Node3D:
		var n3d := inst as Node3D
		n3d.position = celda_a_mundo(gx, gy, gz)
		n3d.scale = Vector3(s, s, s)
	var mesh_inst: MeshInstance3D = inst if inst is MeshInstance3D else null
	if mesh_inst == null:
		for hijo in inst.get_children():
			if hijo is MeshInstance3D:
				mesh_inst = hijo
				break
	if mesh_inst != null:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color_solido
		mesh_inst.material_override = mat

# Map each key to a signed quarter-turn around one pit axis; this is the gameplay rotation rule.
func rotar_offset_por_tecla(off: Vector3i, tecla: String) -> Vector3i:
	match tecla:
		"Q": return Vector3i(off.x, off.z, -off.y)
		"A": return Vector3i(off.x, -off.z, off.y)
		"W": return Vector3i(-off.y, off.x, off.z)
		"S": return Vector3i(off.y, -off.x, off.z)
		"E": return Vector3i(off.z, off.y, -off.x)
		"D": return Vector3i(-off.z, off.y, off.x)
	return off

# Rotate all piece offsets together, accepting the turn only if the new shape is valid.
func intentar_rotar(tecla: String) -> void:
	var rotados: Array[Vector3i] = []
	for off in pieza_actual_offsets:
		rotados.append(rotar_offset_por_tecla(off, tecla))
	if posicion_valida(pieza_actual_pos, rotados):
		pieza_actual_offsets = rotados
		actualizar_malla_pieza_activa()

# Shared collision/bounds check used by movement, rotation, and gravity.
func posicion_valida(pos_base: Vector3i, offsets: Array[Vector3i]) -> bool:
	for off in offsets:
		var cx: int = pos_base.x + off.x
		var cy: int = pos_base.y + off.y
		var cz: int = pos_base.z + off.z
		if cx < 0 or cx >= ancho_pozo or cz < 0 or cz >= largo_pozo or cy < 0 or cy >= alto_pozo:
			return false
		if pozo[cy][cz][cx] != 0:
			return false
	return true

# Allocate a fresh [y][z][x] occupancy grid for the selected pit dimensions.
func crear_pozo_vacio() -> void:
	pozo.clear()
	for y in range(alto_pozo):
		var capa := []
		for z in range(largo_pozo):
			var fila := []
			for x in range(ancho_pozo):
				fila.append(0)
			capa.append(fila)
		pozo.append(capa)

# Convert integer pit coordinates into world-space positions for drawing cubes.
func celda_a_mundo(gx: int, gy: int, gz: int) -> Vector3:
	var s: float = obtener_escala_pozo()
	var px: float = (float(gx) - (ancho_pozo - 1) * 0.5) * s
	var py: float = (-0.5 - float(gy)) * s
	var pz: float = (float(gz) - (largo_pozo - 1) * 0.5) * s
	return Vector3(px, py, pz)

# Rebuild the active piece's white wireframe from its current cell offsets.
func actualizar_malla_pieza_activa() -> void:
	if malla_pieza_activa != null and is_instance_valid(malla_pieza_activa):
		malla_pieza_activa.queue_free()
	var mesh_inst := MeshInstance3D.new()
	var imm := ImmediateMesh.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 1.0, 1.0)
	var tam_celda: float = 1.0 * obtener_escala_pozo()
	imm.surface_begin(Mesh.PRIMITIVE_LINES, mat)
	for off in pieza_actual_offsets:
		agregar_aristas_cubo(imm, celda_a_mundo(pieza_actual_pos.x + off.x, pieza_actual_pos.y + off.y, pieza_actual_pos.z + off.z), tam_celda)
	imm.surface_end()
	mesh_inst.mesh = imm
	add_child(mesh_inst)
	malla_pieza_activa = mesh_inst

# Append the twelve line segments that outline one cube to an ImmediateMesh surface.
func agregar_aristas_cubo(imm: ImmediateMesh, centro: Vector3, tamano: float) -> void:
	var h: float = tamano * 0.5
	var x0: float = centro.x - h
	var x1: float = centro.x + h
	var y0: float = centro.y - h
	var y1: float = centro.y + h
	var z0: float = centro.z - h
	var z1: float = centro.z + h
	_linea(imm, Vector3(x0, y0, z0), Vector3(x1, y0, z0))
	_linea(imm, Vector3(x1, y0, z0), Vector3(x1, y0, z1))
	_linea(imm, Vector3(x1, y0, z1), Vector3(x0, y0, z1))
	_linea(imm, Vector3(x0, y0, z1), Vector3(x0, y0, z0))
	_linea(imm, Vector3(x0, y1, z0), Vector3(x1, y1, z0))
	_linea(imm, Vector3(x1, y1, z0), Vector3(x1, y1, z1))
	_linea(imm, Vector3(x1, y1, z1), Vector3(x0, y1, z1))
	_linea(imm, Vector3(x0, y1, z1), Vector3(x0, y1, z0))
	_linea(imm, Vector3(x0, y0, z0), Vector3(x0, y1, z0))
	_linea(imm, Vector3(x1, y0, z0), Vector3(x1, y1, z0))
	_linea(imm, Vector3(x1, y0, z1), Vector3(x1, y1, z1))
	_linea(imm, Vector3(x0, y0, z1), Vector3(x0, y1, z1))

func _linea(imm: ImmediateMesh, a: Vector3, b: Vector3) -> void:
	imm.surface_add_vertex(a)
	imm.surface_add_vertex(b)

# Draw the green 3D pit grid used during gameplay; Help has its own black background.
func crear_reticula_pozo() -> void:
	if malla_reticula_pozo != null and is_instance_valid(malla_reticula_pozo):
		malla_reticula_pozo.queue_free()
	var mesh_inst := MeshInstance3D.new()
	var imm := ImmediateMesh.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.0, 1.0, 0.25)

	var s: float = obtener_escala_pozo()
	var mx: float = float(ancho_pozo) * 0.5 * s
	var mz: float = float(largo_pozo) * 0.5 * s
	var fy: float = -float(alto_pozo) * s

	imm.surface_begin(Mesh.PRIMITIVE_LINES, mat)
	for y in range(alto_pozo + 1):
		var py: float = -float(y) * s
		_linea(imm, Vector3(-mx, py, -mz), Vector3(mx, py, -mz))
		_linea(imm, Vector3(-mx, py, mz), Vector3(mx, py, mz))
		_linea(imm, Vector3(-mx, py, -mz), Vector3(-mx, py, mz))
		_linea(imm, Vector3(mx, py, -mz), Vector3(mx, py, mz))
	for x in range(1, ancho_pozo):
		var px: float = -mx + float(x) * s
		_linea(imm, Vector3(px, 0.0, -mz), Vector3(px, fy, -mz))
		_linea(imm, Vector3(px, 0.0, mz), Vector3(px, fy, mz))
		_linea(imm, Vector3(px, fy, -mz), Vector3(px, fy, mz))
	for z in range(1, largo_pozo):
		var pz: float = -mz + float(z) * s
		_linea(imm, Vector3(-mx, 0.0, pz), Vector3(-mx, fy, pz))
		_linea(imm, Vector3(mx, 0.0, pz), Vector3(mx, fy, pz))
		_linea(imm, Vector3(-mx, fy, pz), Vector3(mx, fy, pz))
	for x in [-mx, mx]:
		for z in [-mz, mz]:
			_linea(imm, Vector3(x, 0.0, z), Vector3(x, fy, z))
	imm.surface_end()
	mesh_inst.mesh = imm
	add_child(mesh_inst)
	malla_reticula_pozo = mesh_inst

# --- Isolated Help-screen 3D preview ---
# Keeping this preview in its own SubViewport prevents its meshes from entering the game world.
func crear_demo_help_viewport() -> void:
	if contenedor_demo_help != null:
		return
	contenedor_demo_help = SubViewportContainer.new()
	contenedor_demo_help.anchor_left = 0.06
	contenedor_demo_help.anchor_right = 0.94
	contenedor_demo_help.anchor_top = 0.035
	contenedor_demo_help.anchor_bottom = 0.415
	contenedor_demo_help.stretch = true
	contenedor_demo_help.mouse_filter = Control.MOUSE_FILTER_IGNORE
	contenedor_demo_help.visible = false
	panel_help.add_child(contenedor_demo_help)

	viewport_demo_help = SubViewport.new()
	viewport_demo_help.size = Vector2i(1280, 420)
	viewport_demo_help.transparent_bg = true
	viewport_demo_help.render_target_update_mode = SubViewport.UPDATE_DISABLED
	contenedor_demo_help.add_child(viewport_demo_help)
	mundo_demo_help = Node3D.new()
	viewport_demo_help.add_child(mundo_demo_help)

	var cam_demo := Camera3D.new()
	cam_demo.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam_demo.size = 3.2
	cam_demo.position = Vector3(0.0, 4.0, 8.0)
	mundo_demo_help.add_child(cam_demo)
	cam_demo.look_at(Vector3.ZERO, Vector3.UP)
	cam_demo.current = true

	malla_demo_help = MeshInstance3D.new()
	malla_demo_help.mesh = ImmediateMesh.new()
	mundo_demo_help.add_child(malla_demo_help)

# The Help panel, black background, and viewport are visible only in the Help state.
func sincronizar_visibilidad_ayuda() -> void:
	var ayuda_activa := estado_actual == EstadoJuego.HELP_MODAL
	if panel_help != null and is_instance_valid(panel_help):
		panel_help.visible = ayuda_activa
	if fondo_ayuda_negro != null and is_instance_valid(fondo_ayuda_negro):
		fondo_ayuda_negro.visible = ayuda_activa
	if contenedor_demo_help != null and is_instance_valid(contenedor_demo_help):
		contenedor_demo_help.visible = ayuda_activa
	if viewport_demo_help != null and is_instance_valid(viewport_demo_help):
		viewport_demo_help.render_target_update_mode = SubViewport.UPDATE_ALWAYS if ayuda_activa else SubViewport.UPDATE_DISABLED

# Quantized point/edge keys let the Help renderer identify shared voxel edges reliably.
func clave_punto_demo(p: Vector3) -> String:
	return "%d,%d,%d" % [roundi(p.x * 2.0), roundi(p.y * 2.0), roundi(p.z * 2.0)]

func clave_arista_demo(a: Vector3, b: Vector3) -> String:
	var ka := clave_punto_demo(a)
	var kb := clave_punto_demo(b)
	if ka < kb:
		return ka + "|" + kb
	return kb + "|" + ka

# Stop rendering immediately when leaving Help, without destroying the reusable viewport.
func ocultar_demo_help() -> void:
	if contenedor_demo_help != null and is_instance_valid(contenedor_demo_help):
		contenedor_demo_help.visible = false
	if viewport_demo_help != null and is_instance_valid(viewport_demo_help):
		viewport_demo_help.render_target_update_mode = SubViewport.UPDATE_DISABLED

# Free Help-only nodes on exit so they cannot affect gameplay or accumulate after reopening.
func destruir_demo_help() -> void:
	ocultar_demo_help()
	if contenedor_demo_help != null and is_instance_valid(contenedor_demo_help):
		contenedor_demo_help.queue_free()
	contenedor_demo_help = null
	viewport_demo_help = null
	mundo_demo_help = null
	malla_demo_help = null

# Build three copies of the J piece and rotate each with the same axes and directions as gameplay.
# Internal shared-face edges are omitted, and every vertex uses one transform so each piece stays rigid.
func actualizar_malla_demo_help() -> void:
	if mundo_demo_help == null or not is_instance_valid(mundo_demo_help):
		return
	if malla_demo_help == null or not is_instance_valid(malla_demo_help):
		return
	var d_imm := malla_demo_help.mesh as ImmediateMesh
	if d_imm == null:
		return
	d_imm.clear_surfaces()

	var teclas_fila: Array[String] = ["Q", "W", "E"]
	if fila_help_sel != 0:
		teclas_fila = ["A", "S", "D"]
	var centros_x: Array[float] = [-2.0, 0.0, 2.0]
	var tam_cubo := 0.38
	# 48 steps per revolution give 12 visible positions during each 90-degree turn.
	var tam_paso_giro: float = TAU / 48.0
	var angulo_en_pasos: float = floor(angulo_demo_help / tam_paso_giro) * tam_paso_giro
	var d_mat := StandardMaterial3D.new()
	d_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	d_mat.albedo_color = Color(1.0, 1.0, 1.0)
	d_imm.surface_begin(Mesh.PRIMITIVE_LINES, d_mat)
	var pares_aristas: Array = [[0, 4], [1, 5], [2, 6], [3, 7], [0, 2], [1, 3], [4, 6], [5, 7], [0, 1], [2, 3], [4, 5], [6, 7]]
	var direcciones_cara: Array[Vector3i] = [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]
	for idx in range(3):
		var tecla: String = teclas_fila[idx]
		var pieza_idx := INDICE_PIEZA_J_AYUDA
		var piezas_j: Array = PIEZAS_CLASICAS[pieza_idx]
		var celdas: Array[Vector3i] = []
		var celdas_ocupadas: Dictionary = {}
		# Gameplay rotates every offset around the origin (0, 0, 0), so the preview uses that pivot too.
		var pivote: Vector3 = Vector3.ZERO
		for item in piezas_j:
			var offset: Vector3i = item
			var celda := Vector3i(offset.x, -offset.y, offset.z)
			celdas.append(celda)
			celdas_ocupadas[str(celda)] = true
		var eje_giro := Vector3.RIGHT
		var sentido_giro := 1.0
		match tecla:
			"Q":
				eje_giro = Vector3.RIGHT
			"A":
				eje_giro = Vector3.RIGHT
				sentido_giro = -1.0
			"W":
				eje_giro = Vector3.BACK
				sentido_giro = -1.0
			"S":
				eje_giro = Vector3.BACK
			"E":
				eje_giro = Vector3.UP
			"D":
				eje_giro = Vector3.UP
				sentido_giro = -1.0
		var angulo_giro: float = angulo_en_pasos * sentido_giro
		var base_giro := Basis(eje_giro, angulo_giro)
		var centro_demo := Vector3(centros_x[idx], 0.05, 0.0)

		# Mark edges belonging to faces shared by neighboring cubes; these are hidden seams.
		var aristas_internas: Dictionary = {}
		for celda in celdas:
			for direccion in direcciones_cara:
				if not celdas_ocupadas.has(str(celda + direccion)):
					continue
				var normal := Vector3(direccion)
				var u := Vector3.RIGHT
				var v := Vector3.UP
				if direccion.x != 0:
					u = Vector3.UP
					v = Vector3.BACK
				elif direccion.y != 0:
					u = Vector3.RIGHT
					v = Vector3.BACK
				var centro_cara := Vector3(celda) + normal * 0.5
				var esquinas_cara: Array[Vector3] = [
					centro_cara + u * 0.5 + v * 0.5,
					centro_cara + u * 0.5 - v * 0.5,
					centro_cara - u * 0.5 - v * 0.5,
					centro_cara - u * 0.5 + v * 0.5
				]
				for lado in range(4):
					aristas_internas[clave_arista_demo(esquinas_cara[lado], esquinas_cara[(lado + 1) % 4])] = true

		# Transform every corner with the same basis so the J turns as one rigid mesh.
		var aristas_exteriores: Dictionary = {}
		for celda in celdas:
			var esquinas: Array[Vector3] = []
			for sx in [-1, 1]:
				for sy in [-1, 1]:
					for sz in [-1, 1]:
						esquinas.append(Vector3(celda) + Vector3(float(sx), float(sy), float(sz)) * 0.5)
			for par in pares_aristas:
				var a: Vector3 = esquinas[par[0]]
				var b: Vector3 = esquinas[par[1]]
				var clave := clave_arista_demo(a, b)
				if aristas_internas.has(clave):
					continue
				if not aristas_exteriores.has(clave):
					var a_rotado := base_giro * ((a - pivote) * tam_cubo) + centro_demo
					var b_rotado := base_giro * ((b - pivote) * tam_cubo) + centro_demo
					aristas_exteriores[clave] = [a_rotado, b_rotado]
		for datos_arista in aristas_exteriores.values():
			var punto_a: Vector3 = datos_arista[0]
			var punto_b: Vector3 = datos_arista[1]
			_linea(d_imm, punto_a, punto_b)
	d_imm.surface_end()

# Draw the BLOCK IN logo into an image at runtime to avoid requiring a separate texture file.
func crear_textura_logo_block_in() -> ImageTexture:
	var w := 184
	var h := 62
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var rojo := Color(0.76, 0.03, 0.03, 1.0)
	var azul := Color(0.04, 0.14, 0.80, 1.0)
	var cian := Color(0.05, 0.82, 0.88, 1.0)

	var p1 := "BLOCK"
	var esc1 := 3
	var sep1 := 3
	var ancho_p1: int = p1.length() * (7 * esc1) + (p1.length() - 1) * sep1
	var x_ini1: int = int((float(w) - float(ancho_p1)) * 0.5)
	var y_ini1 := 3
	for idx in range(p1.length()):
		var ox: int = x_ini1 + idx * (7 * esc1 + sep1)
		dibujar_glifo_grueso(img, p1[idx], ox, y_ini1, esc1, rojo, 2)
		dibujar_glifo_grueso(img, p1[idx], ox, y_ini1 + 2, esc1, cian, 0)
		dibujar_glifo_grueso(img, p1[idx], ox, y_ini1, esc1, azul, 0)

	var bw := 66
	var bh := 25
	var bx0: int = int((float(w) - float(bw)) * 0.5)
	var by0 := 33
	for py in range(by0 - 2, by0 + bh + 2):
		for px in range(bx0 - 2, bx0 + bw + 2):
			if px >= 0 and px < w and py >= 0 and py < h:
				img.set_pixel(px, py, rojo)
	for py in range(by0, by0 + bh):
		for px in range(bx0, bx0 + bw):
			img.set_pixel(px, py, azul)

	var p2 := "IN"
	var esc2 := 2
	var sep2 := 4
	var ancho_p2: int = p2.length() * (7 * esc2) + (p2.length() - 1) * sep2
	var x_ini2: int = bx0 + int((float(bw) - float(ancho_p2)) * 0.5)
	var y_ini2 := by0 + 4
	for idx in range(p2.length()):
		var ox: int = x_ini2 + idx * (7 * esc2 + sep2)
		dibujar_glifo_grueso(img, p2[idx], ox + 1, y_ini2 + 2, esc2, cian, 0)
		dibujar_glifo_grueso(img, p2[idx], ox, y_ini2, esc2, rojo, 0)

	return ImageTexture.create_from_image(img)

# Rasterize one 7x9 bitmap glyph, optionally expanding its pixels to create an outline.
func dibujar_glifo_grueso(img: Image, letra: String, ox: int, oy: int, escala: int, col: Color, expandir: int) -> void:
	if not FUENTE_PIXEL_7X9.has(letra):
		return
	var mapa: Array = FUENTE_PIXEL_7X9[letra]
	var w := img.get_width()
	var h := img.get_height()
	for r in range(mapa.size()):
		var fila: String = mapa[r]
		for c in range(fila.length()):
			if fila[c] == "1":
				for py in range(oy + r * escala - expandir, oy + (r + 1) * escala + expandir):
					for px in range(ox + c * escala - expandir, ox + (c + 1) * escala + expandir):
						if px >= 0 and px < w and py >= 0 and py < h:
							img.set_pixel(px, py, col)

# Create the in-game HUD and menu layer at runtime so the script owns their full lifecycle.
func construir_interfaz_hud() -> void:
	etiquetas_der_titulo.clear()
	cajas_dato_der.clear()

	var canvas := CanvasLayer.new()
	add_child(canvas)
	var root_ui := Control.new()
	root_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(root_ui)

	panel_izq = crear_panel_borde(Color(0.05, 0.15, 0.85), Color(0.0, 0.0, 0.0), 3)
	root_ui.add_child(panel_izq)

	var vbox_izq := VBoxContainer.new()
	vbox_izq.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox_izq.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox_izq.add_theme_constant_override("separation", 3)
	panel_izq.add_child(vbox_izq)

	lbl_nivel_titulo = crear_etiqueta(t_str("level"), 20, Color(0.1, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	vbox_izq.add_child(lbl_nivel_titulo)

	var caja_nivel := crear_panel_borde(Color(0.05, 0.15, 0.85), Color(0.0, 0.0, 0.0), 2)
	caja_nivel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox_izq.add_child(caja_nivel)
	lbl_nivel_valor = crear_etiqueta(str(nivel), 28, Color(0.95, 0.55, 0.05), HORIZONTAL_ALIGNMENT_CENTER)
	caja_nivel.add_child(lbl_nivel_valor)

	marco_barra_19 = crear_panel_borde(Color(0.05, 0.15, 0.85), Color(0.0, 0.0, 0.0), 2)
	marco_barra_19.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	marco_barra_19.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox_izq.add_child(marco_barra_19)

	vbox_barra_19 = VBoxContainer.new()
	vbox_barra_19.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox_barra_19.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox_barra_19.add_theme_constant_override("separation", 1)
	marco_barra_19.add_child(vbox_barra_19)
	reconstruir_barra_19_posiciones()

	vbox_der_ext = VBoxContainer.new()
	vbox_der_ext.add_theme_constant_override("separation", 3)
	root_ui.add_child(vbox_der_ext)

	var cont_logo := CenterContainer.new()
	cont_logo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox_der_ext.add_child(cont_logo)

	logo_rect = TextureRect.new()
	logo_rect.texture = crear_textura_logo_block_in()
	logo_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	logo_rect.custom_minimum_size = Vector2(154, 56)
	cont_logo.add_child(logo_rect)

	panel_der = crear_panel_borde(Color(0.05, 0.15, 0.85), Color(0.0, 0.0, 0.0), 3)
	panel_der.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel_der.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox_der_ext.add_child(panel_der)

	var vbox_der := VBoxContainer.new()
	vbox_der.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox_der.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox_der.add_theme_constant_override("separation", 6)
	panel_der.add_child(vbox_der)

	t_score = crear_etiqueta(t_str("score"), 18, Color(0.1, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	etiquetas_der_titulo.append(t_score)
	vbox_der.add_child(t_score)
	lbl_score_valor = crear_caja_dato(vbox_der, "0", 28, Color(0.1, 0.95, 0.25), HORIZONTAL_ALIGNMENT_RIGHT)

	t_cubes = crear_etiqueta(t_str("cubes_played"), 16, Color(0.1, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	etiquetas_der_titulo.append(t_cubes)
	vbox_der.add_child(t_cubes)
	lbl_cubes_valor = crear_caja_dato(vbox_der, "0", 26, Color(0.1, 0.95, 0.25), HORIZONTAL_ALIGNMENT_RIGHT)

	var esp_go := Control.new()
	esp_go.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox_der.add_child(esp_go)

	var cont_go := CenterContainer.new()
	cont_go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox_der.add_child(cont_go)
	panel_game_over = crear_panel_borde_amplio(Color(0.9, 0.1, 0.1), Color(0.0, 0.0, 0.0), 3, 6, 8)
	panel_game_over.visible = false
	cont_go.add_child(panel_game_over)
	cajas_dato_der.append(panel_game_over)
	lbl_game_over_texto = crear_etiqueta(t_str("game_over"), 22, Color(0.1, 0.95, 0.25), HORIZONTAL_ALIGNMENT_CENTER)
	lbl_game_over_texto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_game_over_texto.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel_game_over.add_child(lbl_game_over_texto)

	var esp_go2 := Control.new()
	esp_go2.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox_der.add_child(esp_go2)

	t_high = crear_etiqueta(t_str("high_score"), 16, Color(0.1, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	etiquetas_der_titulo.append(t_high)
	vbox_der.add_child(t_high)
	lbl_high_score_valor = crear_caja_dato(vbox_der, str(high_score), 26, Color(0.1, 0.95, 0.25), HORIZONTAL_ALIGNMENT_RIGHT)

	t_pit = crear_etiqueta(t_str("pit"), 16, Color(0.1, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	etiquetas_der_titulo.append(t_pit)
	vbox_der.add_child(t_pit)
	lbl_pit_valor = crear_caja_dato(vbox_der, "%d x %d x %d" % [ancho_pozo, largo_pozo, alto_pozo], 22, Color(0.95, 0.55, 0.05), HORIZONTAL_ALIGNMENT_CENTER)

	var esp_pit_inf := Control.new()
	esp_pit_inf.custom_minimum_size = Vector2(0, 14)
	vbox_der.add_child(esp_pit_inf)

	construir_controles_tactiles(root_ui)

	panel_press_enter = crear_panel_borde(Color(0.9, 0.1, 0.1), Color(0.0, 0.0, 0.0), 3)
	panel_press_enter.anchor_left = 0.36
	panel_press_enter.anchor_right = 0.64
	panel_press_enter.anchor_top = 0.885
	panel_press_enter.anchor_bottom = 0.95
	panel_press_enter.visible = false
	root_ui.add_child(panel_press_enter)
	lbl_press_enter_texto = crear_etiqueta(t_str("press_enter"), 22, Color(0.1, 0.95, 0.25), HORIZONTAL_ALIGNMENT_CENTER)
	panel_press_enter.add_child(lbl_press_enter_texto)

	construir_pantalla_hall_of_fame(root_ui)

func _al_pulsar_boton_rotacion(tecla: String) -> void:
	if estado_actual == EstadoJuego.JUGANDO:
		intentar_rotar(tecla)

func _al_pulsar_bocina_movil() -> void:
	alternar_musica()

# Add on-screen rotation and sound buttons for touch devices.
func construir_controles_tactiles(root_ui: Control) -> void:
	botones_rotacion.clear()
	barra_botones_rotacion = HBoxContainer.new()
	barra_botones_rotacion.anchor_left = 0.25
	barra_botones_rotacion.anchor_right = 0.75
	barra_botones_rotacion.anchor_top = 0.895
	barra_botones_rotacion.anchor_bottom = 0.985
	barra_botones_rotacion.alignment = BoxContainer.ALIGNMENT_CENTER
	barra_botones_rotacion.add_theme_constant_override("separation", 8)
	root_ui.add_child(barra_botones_rotacion)

	for tecla in TECLAS_ROTACION:
		var btn := Button.new()
		btn.text = tecla
		btn.custom_minimum_size = Vector2(44, 34)
		btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
		btn.focus_mode = Control.FOCUS_NONE
		if fuente_monospace != null:
			btn.add_theme_font_override("font", fuente_monospace)
		btn.add_theme_font_size_override("font_size", 18)
		btn.add_theme_color_override("font_color", Color(0.1, 0.95, 0.25))
		btn.add_theme_color_override("font_hover_color", Color(0.96, 0.93, 0.2))
		btn.add_theme_color_override("font_pressed_color", Color(0.0, 0.0, 0.0))

		var sb_norm := StyleBoxFlat.new()
		sb_norm.bg_color = Color(0.02, 0.05, 0.22, 0.78)
		sb_norm.border_color = Color(0.05, 0.15, 0.85, 0.95)
		sb_norm.set_border_width_all(2)
		sb_norm.set_corner_radius_all(4)
		btn.add_theme_stylebox_override("normal", sb_norm)

		var sb_press := StyleBoxFlat.new()
		sb_press.bg_color = Color(0.1, 0.95, 0.25, 0.9)
		sb_press.border_color = Color(0.96, 0.93, 0.2, 1.0)
		sb_press.set_border_width_all(2)
		sb_press.set_corner_radius_all(4)
		btn.add_theme_stylebox_override("pressed", sb_press)
		btn.add_theme_stylebox_override("hover", sb_norm)

		btn.pressed.connect(_al_pulsar_boton_rotacion.bind(tecla))
		barra_botones_rotacion.add_child(btn)
		botones_rotacion.append(btn)

	btn_bocina_movil = Button.new()
	btn_bocina_movil.text = "🔊"
	btn_bocina_movil.anchor_left = 1.0
	btn_bocina_movil.anchor_right = 1.0
	btn_bocina_movil.anchor_top = 0.0
	btn_bocina_movil.anchor_bottom = 0.0
	btn_bocina_movil.offset_left = -64.0
	btn_bocina_movil.offset_right = -12.0
	btn_bocina_movil.offset_top = 12.0
	btn_bocina_movil.offset_bottom = 60.0
	btn_bocina_movil.focus_mode = Control.FOCUS_NONE
	if fuente_unicode != null:
		btn_bocina_movil.add_theme_font_override("font", fuente_unicode)
	btn_bocina_movil.add_theme_font_size_override("font_size", 22)
	var sb_bocina := StyleBoxFlat.new()
	sb_bocina.bg_color = Color(0.05, 0.10, 0.28, 0.85)
	sb_bocina.border_color = Color(0.95, 0.92, 0.15, 0.95)
	sb_bocina.set_border_width_all(2)
	sb_bocina.set_corner_radius_all(6)
	btn_bocina_movil.add_theme_stylebox_override("normal", sb_bocina)
	btn_bocina_movil.add_theme_stylebox_override("pressed", sb_bocina)
	btn_bocina_movil.add_theme_stylebox_override("hover", sb_bocina)
	btn_bocina_movil.pressed.connect(_al_pulsar_bocina_movil)
	btn_bocina_movil.visible = es_entorno_movil_o_tactil()
	root_ui.add_child(btn_bocina_movil)

# Rebuild the fixed-height level bar used by the original-style HUD layout.
func reconstruir_barra_19_posiciones() -> void:
	if vbox_barra_19 == null:
		return
	for hijo in vbox_barra_19.get_children():
		hijo.queue_free()
	celdas_barra_19.clear()
	rellenos_barra_19.clear()

	for _idx in range(TOTAL_POSICIONES_BARRA):
		var celda := PanelContainer.new()
		celda.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		celda.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.0, 0.0, 0.0, 0.0)
		sb.border_color = Color(0.0, 0.0, 0.0, 0.0)
		sb.set_border_width_all(0)
		sb.content_margin_left = 1
		sb.content_margin_right = 1
		sb.content_margin_top = 0
		sb.content_margin_bottom = 0
		celda.add_theme_stylebox_override("panel", sb)

		var relleno := ColorRect.new()
		relleno.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		relleno.size_flags_vertical = Control.SIZE_EXPAND_FILL
		relleno.color = Color(0.0, 0.0, 0.0, 0.0)
		celda.add_child(relleno)

		vbox_barra_19.add_child(celda)
		celdas_barra_19.append(celda)
		rellenos_barra_19.append(relleno)

# Construct the score table and menu; records are filtered by the current pit dimensions.
func construir_pantalla_hall_of_fame(root_ui: Control) -> void:
	capa_hof = Control.new()
	capa_hof.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	capa_hof.visible = false
	root_ui.add_child(capa_hof)

	var fondo_negro := ColorRect.new()
	fondo_negro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo_negro.color = Color(0.0, 0.0, 0.0, 1.0)
	capa_hof.add_child(fondo_negro)

	var marco_ext := crear_panel_borde(Color(0.95, 0.92, 0.15), Color(0.58, 0.28, 0.0), 6)
	marco_ext.anchor_left = 0.025
	marco_ext.anchor_right = 0.975
	marco_ext.anchor_top = 0.025
	marco_ext.anchor_bottom = 0.975
	capa_hof.add_child(marco_ext)

	var marco_int := crear_panel_borde(Color(0.95, 0.92, 0.15), Color(0.58, 0.28, 0.0), 3)
	marco_ext.add_child(marco_int)

	var vbox_hof := VBoxContainer.new()
	vbox_hof.add_theme_constant_override("separation", 3)
	marco_int.add_child(vbox_hof)

	var amarillo_hof := Color(0.96, 0.93, 0.2)
	lbl_hof_titulo = crear_etiqueta_mono(t_str("hof_title"), 24, amarillo_hof, HORIZONTAL_ALIGNMENT_CENTER)
	vbox_hof.add_child(lbl_hof_titulo)
	lbl_hof_pit_titulo = crear_etiqueta_mono(t_str("hof_pit") % clave_pit_actual, 18, amarillo_hof, HORIZONTAL_ALIGNMENT_CENTER)
	vbox_hof.add_child(lbl_hof_pit_titulo)

	var linea_sep := ColorRect.new()
	linea_sep.custom_minimum_size = Vector2(0, 2)
	linea_sep.color = amarillo_hof
	vbox_hof.add_child(linea_sep)

	filas_hof_labels.clear()
	for i in range(MAX_TOP_SCORES):
		var hbox_fila := HBoxContainer.new()
		hbox_fila.alignment = BoxContainer.ALIGNMENT_CENTER
		hbox_fila.add_theme_constant_override("separation", 24)
		vbox_hof.add_child(hbox_fila)

		var lbl_pos := crear_etiqueta_mono("%2d." % (i + 1), 18, amarillo_hof, HORIZONTAL_ALIGNMENT_RIGHT)
		lbl_pos.custom_minimum_size = Vector2(45, 0)
		hbox_fila.add_child(lbl_pos)
		var lbl_nom := crear_etiqueta_mono("..........", 18, amarillo_hof, HORIZONTAL_ALIGNMENT_LEFT)
		lbl_nom.custom_minimum_size = Vector2(180, 0)
		hbox_fila.add_child(lbl_nom)
		var lbl_pts := crear_etiqueta_mono("......", 18, amarillo_hof, HORIZONTAL_ALIGNMENT_RIGHT)
		lbl_pts.custom_minimum_size = Vector2(110, 0)
		hbox_fila.add_child(lbl_pts)
		var lbl_fec := crear_etiqueta_mono("(..........)", 18, amarillo_hof, HORIZONTAL_ALIGNMENT_LEFT)
		lbl_fec.custom_minimum_size = Vector2(180, 0)
		hbox_fila.add_child(lbl_fec)
		filas_hof_labels.append({"pos": lbl_pos, "nom": lbl_nom, "pts": lbl_pts, "fec": lbl_fec})

	var zona_inferior := Control.new()
	zona_inferior.custom_minimum_size = Vector2(0, 124)
	zona_inferior.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox_hof.add_child(zona_inferior)

	lbl_instruccion_hof = crear_etiqueta_mono(t_str("hof_name_prompt"), 17, Color(0.2, 1.0, 0.35), HORIZONTAL_ALIGNMENT_CENTER)
	lbl_instruccion_hof.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	zona_inferior.add_child(lbl_instruccion_hof)

	caja_menu_hof = VBoxContainer.new()
	caja_menu_hof.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	caja_menu_hof.alignment = BoxContainer.ALIGNMENT_CENTER
	caja_menu_hof.add_theme_constant_override("separation", 2)
	caja_menu_hof.visible = false
	zona_inferior.add_child(caja_menu_hof)

	var opciones_menu := obtener_claves_menu()
	botones_menu_hof.clear()
	for idx in range(opciones_menu.size()):
		var lbl_op := crear_etiqueta_mono(opciones_menu[idx], 19, amarillo_hof, HORIZONTAL_ALIGNMENT_CENTER)
		lbl_op.custom_minimum_size = Vector2(300, 25)
		caja_menu_hof.add_child(lbl_op)
		botones_menu_hof.append(lbl_op)

	fondo_ayuda_negro = ColorRect.new()
	fondo_ayuda_negro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo_ayuda_negro.color = Color(0.0, 0.0, 0.0, 1.0)
	fondo_ayuda_negro.visible = false
	capa_hof.add_child(fondo_ayuda_negro)

	construir_pantalla_setup(capa_hof, amarillo_hof)
	construir_pantalla_ayuda(capa_hof, amarillo_hof)
	construir_pantalla_creditos(capa_hof, amarillo_hof)

# Build the setup menu for level, pit dimensions, language, and credits.
func construir_pantalla_setup(padre: Control, amarillo_hof: Color) -> void:
	panel_setup = crear_panel_borde(Color(0.95, 0.92, 0.15), Color(0.14, 0.06, 0.0), 4)
	panel_setup.anchor_left = 0.18
	panel_setup.anchor_right = 0.82
	panel_setup.anchor_top = 0.16
	panel_setup.anchor_bottom = 0.84
	panel_setup.visible = false
	padre.add_child(panel_setup)

	var vbox_set := VBoxContainer.new()
	vbox_set.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox_set.add_theme_constant_override("separation", 5)
	panel_setup.add_child(vbox_set)
	lbl_setup_titulo = crear_etiqueta_mono(t_str("setup_title"), 24, Color(0.1, 0.95, 0.25), HORIZONTAL_ALIGNMENT_CENTER)
	vbox_set.add_child(lbl_setup_titulo)

	setup_filas_ui.clear()
	for _k in range(TOTAL_FILAS_SETUP):
		var hbox_s := HBoxContainer.new()
		hbox_s.alignment = BoxContainer.ALIGNMENT_CENTER
		hbox_s.add_theme_constant_override("separation", 8)
		vbox_set.add_child(hbox_s)

		var lbl_fl_izq := crear_etiqueta_mono(" ", 18, amarillo_hof, HORIZONTAL_ALIGNMENT_RIGHT)
		lbl_fl_izq.custom_minimum_size = Vector2(24, 0)
		hbox_s.add_child(lbl_fl_izq)

		var lbl_campo := crear_etiqueta_mono("", 18, amarillo_hof, HORIZONTAL_ALIGNMENT_LEFT)
		lbl_campo.custom_minimum_size = Vector2(190, 0)
		hbox_s.add_child(lbl_campo)

		var lbl_val := crear_etiqueta_mono("", 18, amarillo_hof, HORIZONTAL_ALIGNMENT_RIGHT)
		lbl_val.custom_minimum_size = Vector2(72, 0)
		hbox_s.add_child(lbl_val)

		var lbl_rango := crear_etiqueta_mono("", 18, amarillo_hof, HORIZONTAL_ALIGNMENT_CENTER)
		lbl_rango.custom_minimum_size = Vector2(130, 0)
		hbox_s.add_child(lbl_rango)

		var lbl_fl_der := crear_etiqueta_mono(" ", 18, amarillo_hof, HORIZONTAL_ALIGNMENT_LEFT)
		lbl_fl_der.custom_minimum_size = Vector2(24, 0)
		hbox_s.add_child(lbl_fl_der)

		setup_filas_ui.append({
			"fl_izq": lbl_fl_izq,
			"campo": lbl_campo,
			"valor": lbl_val,
			"rango": lbl_rango,
			"fl_der": lbl_fl_der
		})

	lbl_setup_musica = crear_etiqueta_mono(t_str("setup_music_hint"), 15, Color(0.95, 0.85, 0.2), HORIZONTAL_ALIGNMENT_CENTER)
	vbox_set.add_child(lbl_setup_musica)
	lbl_setup_nav = crear_etiqueta_mono(t_str("setup_nav_hint"), 14, Color(0.1, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	vbox_set.add_child(lbl_setup_nav)

# Build Help labels and controls; the 3D preview itself is created lazily on entry.
func construir_pantalla_ayuda(padre: Control, _amarillo_hof: Color) -> void:
	panel_help = Control.new()
	panel_help.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel_help.visible = false
	padre.add_child(panel_help)

	lbl_help_q = crear_etiqueta_mono("Q", 18, Color(0.85, 0.2, 0.85), HORIZONTAL_ALIGNMENT_CENTER)
	lbl_help_q.anchor_left = 0.22
	lbl_help_q.anchor_right = 0.27
	lbl_help_q.anchor_top = 0.43
	lbl_help_q.anchor_bottom = 0.48
	panel_help.add_child(lbl_help_q)

	lbl_help_w = crear_etiqueta_mono("W", 18, Color(0.85, 0.2, 0.85), HORIZONTAL_ALIGNMENT_CENTER)
	lbl_help_w.anchor_left = 0.475
	lbl_help_w.anchor_right = 0.525
	lbl_help_w.anchor_top = 0.43
	lbl_help_w.anchor_bottom = 0.48
	panel_help.add_child(lbl_help_w)

	lbl_help_e = crear_etiqueta_mono("E", 18, Color(0.85, 0.2, 0.85), HORIZONTAL_ALIGNMENT_CENTER)
	lbl_help_e.anchor_left = 0.73
	lbl_help_e.anchor_right = 0.78
	lbl_help_e.anchor_top = 0.43
	lbl_help_e.anchor_bottom = 0.48
	panel_help.add_child(lbl_help_e)

	lbl_help_a = crear_etiqueta_mono("A", 18, Color(0.15, 0.85, 0.2), HORIZONTAL_ALIGNMENT_CENTER)
	lbl_help_a.anchor_left = 0.22
	lbl_help_a.anchor_right = 0.27
	lbl_help_a.anchor_top = 0.43
	lbl_help_a.anchor_bottom = 0.48
	lbl_help_a.visible = false
	panel_help.add_child(lbl_help_a)

	lbl_help_s = crear_etiqueta_mono("S", 18, Color(0.15, 0.85, 0.2), HORIZONTAL_ALIGNMENT_CENTER)
	lbl_help_s.anchor_left = 0.475
	lbl_help_s.anchor_right = 0.525
	lbl_help_s.anchor_top = 0.43
	lbl_help_s.anchor_bottom = 0.48
	lbl_help_s.visible = false
	panel_help.add_child(lbl_help_s)

	lbl_help_d = crear_etiqueta_mono("D", 18, Color(0.15, 0.85, 0.2), HORIZONTAL_ALIGNMENT_CENTER)
	lbl_help_d.anchor_left = 0.73
	lbl_help_d.anchor_right = 0.78
	lbl_help_d.anchor_top = 0.43
	lbl_help_d.anchor_bottom = 0.48
	lbl_help_d.visible = false
	panel_help.add_child(lbl_help_d)

	var caja_help := crear_panel_borde_amplio(Color(0.75, 0.75, 0.75), Color(0.04, 0.04, 0.04, 0.95), 3, 14, 10)
	caja_help.anchor_left = 0.20
	caja_help.anchor_right = 0.80
	caja_help.anchor_top = 0.56
	caja_help.anchor_bottom = 0.96
	panel_help.add_child(caja_help)

	var vbox_h := VBoxContainer.new()
	vbox_h.add_theme_constant_override("separation", 3)
	caja_help.add_child(vbox_h)

	var h0 := HBoxContainer.new()
	vbox_h.add_child(h0)
	lbl_help_rot_ccw = crear_etiqueta_mono(t_str("help_rot_ccw"), 17, Color(0.85, 0.85, 0.85), HORIZONTAL_ALIGNMENT_LEFT)
	lbl_help_rot_ccw.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var c0_izq := HBoxContainer.new()
	c0_izq.custom_minimum_size = Vector2(180, 0)
	c0_izq.add_theme_constant_override("separation", 18)
	var fq := crear_etiqueta_mono("Q", 17, Color(0.85, 0.2, 0.85), HORIZONTAL_ALIGNMENT_LEFT)
	var fw := crear_etiqueta_mono("W", 17, Color(0.85, 0.2, 0.85), HORIZONTAL_ALIGNMENT_LEFT)
	var fe := crear_etiqueta_mono("E", 17, Color(0.85, 0.2, 0.85), HORIZONTAL_ALIGNMENT_LEFT)
	c0_izq.add_child(fq)
	c0_izq.add_child(fw)
	c0_izq.add_child(fe)
	h0.add_child(c0_izq)
	h0.add_child(lbl_help_rot_ccw)

	var h1 := HBoxContainer.new()
	vbox_h.add_child(h1)
	lbl_help_rot_cw = crear_etiqueta_mono(t_str("help_rot_cw"), 17, Color(0.85, 0.85, 0.85), HORIZONTAL_ALIGNMENT_LEFT)
	lbl_help_rot_cw.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var c1_izq := HBoxContainer.new()
	c1_izq.custom_minimum_size = Vector2(180, 0)
	c1_izq.add_theme_constant_override("separation", 18)
	var fa := crear_etiqueta_mono("A", 17, Color(0.15, 0.85, 0.2), HORIZONTAL_ALIGNMENT_LEFT)
	var fs := crear_etiqueta_mono("S", 17, Color(0.15, 0.85, 0.2), HORIZONTAL_ALIGNMENT_LEFT)
	var fd := crear_etiqueta_mono("D", 17, Color(0.15, 0.85, 0.2), HORIZONTAL_ALIGNMENT_LEFT)
	c1_izq.add_child(fa)
	c1_izq.add_child(fs)
	c1_izq.add_child(fd)
	h1.add_child(c1_izq)
	h1.add_child(lbl_help_rot_cw)

	var h2 := HBoxContainer.new()
	vbox_h.add_child(h2)
	lbl_help_main_menu = crear_etiqueta_mono("Main Menu", 17, Color(0.15, 0.85, 0.2), HORIZONTAL_ALIGNMENT_LEFT)
	h2.add_child(lbl_help_main_menu)

	var sep_h := ColorRect.new()
	sep_h.custom_minimum_size = Vector2(0, 2)
	sep_h.color = Color(0.6, 0.6, 0.6)
	vbox_h.add_child(sep_h)

	var filas_fijas := [
		["help_space", "help_space_desc"],
		["help_cursor", "help_cursor_desc"],
		["help_p", "help_p_desc"],
		["help_o", "help_o_desc"],
		["help_esc", "help_esc_desc"]
	]
	var refs_k := []
	var refs_d := []
	for par in filas_fijas:
		var hf := HBoxContainer.new()
		vbox_h.add_child(hf)
		var lk := crear_etiqueta_mono(t_str(par[0]), 16, Color(0.85, 0.85, 0.85), HORIZONTAL_ALIGNMENT_LEFT)
		lk.custom_minimum_size = Vector2(180, 0)
		var ld := crear_etiqueta_mono(t_str(par[1]), 16, Color(0.85, 0.85, 0.85), HORIZONTAL_ALIGNMENT_LEFT)
		ld.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hf.add_child(lk)
		hf.add_child(ld)
		refs_k.append(lk)
		refs_d.append(ld)

	lbl_help_space_k = refs_k[0]
	lbl_help_space_d = refs_d[0]
	lbl_help_cursor_k = refs_k[1]
	lbl_help_cursor_d = refs_d[1]
	lbl_help_p_k = refs_k[2]
	lbl_help_p_d = refs_d[2]
	lbl_help_o_k = refs_k[3]
	lbl_help_o_d = refs_d[3]
	lbl_help_esc_k = refs_k[4]
	lbl_help_esc_d = refs_d[4]

	lbl_help_rot_ccw.set_meta("q_lbl", fq)
	lbl_help_rot_ccw.set_meta("w_lbl", fw)
	lbl_help_rot_ccw.set_meta("e_lbl", fe)
	lbl_help_rot_cw.set_meta("a_lbl", fa)
	lbl_help_rot_cw.set_meta("s_lbl", fs)
	lbl_help_rot_cw.set_meta("d_lbl", fd)

# Highlight the selected rotation row and refresh translated Help text.
func actualizar_visual_help() -> void:
	if lbl_help_rot_ccw == null:
		return
	var fq: Label = lbl_help_rot_ccw.get_meta("q_lbl")
	var fw: Label = lbl_help_rot_ccw.get_meta("w_lbl")
	var fe: Label = lbl_help_rot_ccw.get_meta("e_lbl")
	var fa: Label = lbl_help_rot_cw.get_meta("a_lbl")
	var fs: Label = lbl_help_rot_cw.get_meta("s_lbl")
	var fd: Label = lbl_help_rot_cw.get_meta("d_lbl")

	var es_qwe := (fila_help_sel == 0)
	var es_asd := (fila_help_sel == 1)
	var es_menu := (fila_help_sel == 2)

	for l_qwe in [lbl_help_q, lbl_help_w, lbl_help_e]:
		if l_qwe != null:
			l_qwe.visible = es_qwe
	for l_asd in [lbl_help_a, lbl_help_s, lbl_help_d]:
		if l_asd != null:
			l_asd.visible = es_asd

	for l in [fq, fw, fe]:
		l.add_theme_color_override("font_color", Color(0.85, 0.2, 0.85) if es_qwe else Color(0.15, 0.85, 0.2))
	for l in [fa, fs, fd]:
		l.add_theme_color_override("font_color", Color(0.85, 0.2, 0.85) if es_asd else Color(0.15, 0.85, 0.2))

	lbl_help_rot_ccw.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0) if es_qwe else Color(0.75, 0.75, 0.75))
	lbl_help_rot_cw.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0) if es_asd else Color(0.75, 0.75, 0.75))
	lbl_help_main_menu.text = ("▶ " + t_str("help_main_menu")) if es_menu else (" " + t_str("help_main_menu"))
	lbl_help_main_menu.add_theme_color_override("font_color", Color(0.2, 1.0, 0.35) if es_menu else Color(0.15, 0.85, 0.2))

	if estado_actual == EstadoJuego.HELP_MODAL:
		actualizar_malla_demo_help()

# Show separate credits for the original game and this independent implementation.
func construir_pantalla_creditos(padre: Control, amarillo_hof: Color) -> void:
	panel_credits = crear_panel_borde(Color(0.95, 0.92, 0.15), Color(0.10, 0.04, 0.0), 4)
	panel_credits.anchor_left = 0.15
	panel_credits.anchor_right = 0.85
	panel_credits.anchor_top = 0.16
	panel_credits.anchor_bottom = 0.84
	panel_credits.visible = false
	padre.add_child(panel_credits)

	var vbox_cred := VBoxContainer.new()
	vbox_cred.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox_cred.add_theme_constant_override("separation", 8)
	panel_credits.add_child(vbox_cred)

	lbl_credits_titulo = crear_etiqueta_mono(t_str("credits_title"), 24, Color(0.1, 0.95, 0.25), HORIZONTAL_ALIGNMENT_CENTER)
	vbox_cred.add_child(lbl_credits_titulo)

	lbl_credits_based_on = crear_etiqueta_mono(t_str("credits_based_on"), 17, amarillo_hof, HORIZONTAL_ALIGNMENT_CENTER)
	vbox_cred.add_child(lbl_credits_based_on)

	lbl_credits_original_devs = crear_etiqueta_mono(CREDITOS_BLOCKOUT, 16, Color(0.1, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	lbl_credits_original_devs.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox_cred.add_child(lbl_credits_original_devs)

	var sep_cred := ColorRect.new()
	sep_cred.custom_minimum_size = Vector2(0, 2)
	sep_cred.color = amarillo_hof
	vbox_cred.add_child(sep_cred)

	lbl_credits_dev_by = crear_etiqueta_mono(t_str("credits_developed_by"), 17, amarillo_hof, HORIZONTAL_ALIGNMENT_CENTER)
	vbox_cred.add_child(lbl_credits_dev_by)

	lbl_credits_author = crear_etiqueta_mono(AUTOR_NOMBRE, 20, Color(0.2, 1.0, 0.35), HORIZONTAL_ALIGNMENT_CENTER)
	vbox_cred.add_child(lbl_credits_author)

	lbl_credits_github = crear_etiqueta_mono(AUTOR_GITHUB, 17, Color(0.1, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	vbox_cred.add_child(lbl_credits_github)

	lbl_credits_hint = crear_etiqueta_mono(t_str("credits_back_hint"), 14, Color(0.95, 0.85, 0.2), HORIZONTAL_ALIGNMENT_CENTER)
	vbox_cred.add_child(lbl_credits_hint)

# Insert a qualifying score in descending order and choose name entry or the main menu.
func abrir_hall_of_fame() -> void:
	ocultar_demo_help()
	if fondo_ayuda_negro != null:
		fondo_ayuda_negro.visible = false
	if malla_reticula_pozo != null and is_instance_valid(malla_reticula_pozo):
		malla_reticula_pozo.visible = true
	for nodo in bloques_fijos_nodos:
		if is_instance_valid(nodo) and nodo is Node3D:
			(nodo as Node3D).visible = true

	clave_pit_actual = obtener_clave_pit(ancho_pozo, largo_pozo, alto_pozo)
	if lbl_hof_pit_titulo != null:
		lbl_hof_pit_titulo.text = t_str("hof_pit") % clave_pit_actual
	var lista_pit: Array = obtener_lista_hof(clave_pit_actual)
	var fecha_hoy := obtener_fecha_actual_str()
	indice_nuevo_record = -1
	nombre_ingresado = ""
	if puntaje > 0 or lista_pit.size() < MAX_TOP_SCORES:
		var nuevo_registro := {"nombre": "", "puntaje": puntaje, "fecha": fecha_hoy}
		var insertado := false
		for i in range(lista_pit.size()):
			if puntaje > int(lista_pit[i]["puntaje"]):
				lista_pit.insert(i, nuevo_registro)
				indice_nuevo_record = i
				insertado = true
				break
		if not insertado and lista_pit.size() < MAX_TOP_SCORES:
			lista_pit.append(nuevo_registro)
			indice_nuevo_record = lista_pit.size() - 1
		if lista_pit.size() > MAX_TOP_SCORES:
			lista_pit.resize(MAX_TOP_SCORES)
			if indice_nuevo_record >= MAX_TOP_SCORES:
				indice_nuevo_record = -1
	actualizar_high_score_actual()
	capa_hof.visible = true
	if indice_nuevo_record != -1:
		estado_actual = EstadoJuego.HALL_OF_FAME_NOMBRE
		lbl_instruccion_hof.visible = true
		caja_menu_hof.visible = false
	else:
		mostrar_menu_hall_of_fame()
	refrescar_tabla_hall_of_fame()

# Restrict record names to letters/digits and persist them when Enter is pressed.
func manejar_input_nombre_hof(event: InputEventKey) -> void:
	if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
		var lista_pit: Array = obtener_lista_hof(clave_pit_actual)
		if indice_nuevo_record >= 0 and indice_nuevo_record < lista_pit.size():
			lista_pit[indice_nuevo_record]["nombre"] = nombre_ingresado
		guardar_hall_of_fame()
		indice_nuevo_record = -1
		mostrar_menu_hall_of_fame()
		refrescar_tabla_hall_of_fame()
		return
	if event.keycode == KEY_BACKSPACE and nombre_ingresado.length() > 0:
		nombre_ingresado = nombre_ingresado.substr(0, nombre_ingresado.length() - 1)
		refrescar_tabla_hall_of_fame()
		return
	var u: int = event.unicode
	var es_valido := (u >= 48 and u <= 57) or (u >= 65 and u <= 90) or (u >= 97 and u <= 122)
	if es_valido and nombre_ingresado.length() < MAX_NOMBRE_LEN:
		nombre_ingresado += char(u)
		refrescar_tabla_hall_of_fame()

# Switch from record-name entry to the selectable main menu.
func mostrar_menu_hall_of_fame() -> void:
	estado_actual = EstadoJuego.HALL_OF_FAME_MENU
	opcion_menu_seleccionada = 0
	lbl_instruccion_hof.visible = false
	caja_menu_hof.visible = true
	actualizar_visual_menu_hof()

func manejar_input_menu_hof(event: InputEventKey) -> void:
	var total_ops := obtener_claves_menu().size()
	match event.keycode:
		KEY_UP:
			opcion_menu_seleccionada = posmod(opcion_menu_seleccionada - 1, total_ops)
			actualizar_visual_menu_hof()
		KEY_DOWN:
			opcion_menu_seleccionada = posmod(opcion_menu_seleccionada + 1, total_ops)
			actualizar_visual_menu_hof()
		KEY_ENTER, KEY_KP_ENTER:
			ejecutar_opcion_menu_hof()

# Update menu labels and color the currently selected option.
func actualizar_visual_menu_hof() -> void:
	var opciones := obtener_claves_menu()
	for i in range(botones_menu_hof.size()):
		var lbl := botones_menu_hof[i]
		if i == opcion_menu_seleccionada:
			lbl.text = "▶ " + opciones[i] + " ◀"
			lbl.add_theme_color_override("font_color", Color(0.2, 1.0, 0.35))
		else:
			lbl.text = opciones[i]
			lbl.add_theme_color_override("font_color", Color(0.96, 0.93, 0.2))

# Dispatch the selected main-menu option.
func ejecutar_opcion_menu_hof() -> void:
	match opcion_menu_seleccionada:
		0: iniciar_partida()
		1:
			estado_actual = EstadoJuego.SETUP_MODAL
			fila_setup_sel = 0
			actualizar_visual_setup()
			panel_setup.visible = true
			if panel_help != null:
				panel_help.visible = false
			if fondo_ayuda_negro != null:
				fondo_ayuda_negro.visible = false
			if panel_credits != null:
				panel_credits.visible = false
		2:
			abrir_pantalla_ayuda()
		3:
			get_tree().quit()

# Enter Help, hide gameplay meshes, create its isolated viewport, and start the demo.
func abrir_pantalla_ayuda() -> void:
	estado_actual = EstadoJuego.HELP_MODAL
	crear_demo_help_viewport()
	fila_help_sel = 0
	angulo_demo_help = 0.0

	if malla_reticula_pozo != null and is_instance_valid(malla_reticula_pozo):
		malla_reticula_pozo.visible = false
	for nodo in bloques_fijos_nodos:
		if is_instance_valid(nodo) and nodo is Node3D:
			(nodo as Node3D).visible = false

	if panel_setup != null:
		panel_setup.visible = false
	if panel_credits != null:
		panel_credits.visible = false
	if fondo_ayuda_negro != null:
		fondo_ayuda_negro.visible = true
	if panel_help != null:
		panel_help.visible = true
	if contenedor_demo_help != null:
		contenedor_demo_help.visible = true

	actualizar_visual_help()
	actualizar_malla_demo_help()

# Return from Help to the score/menu layer and restore the gameplay pit visuals.
func cerrar_pantalla_ayuda_a_hof() -> void:
	destruir_demo_help()
	if panel_help != null:
		panel_help.visible = false
	if fondo_ayuda_negro != null:
		fondo_ayuda_negro.visible = false

	if malla_reticula_pozo != null and is_instance_valid(malla_reticula_pozo):
		malla_reticula_pozo.visible = true
	for nodo in bloques_fijos_nodos:
		if is_instance_valid(nodo) and nodo is Node3D:
			(nodo as Node3D).visible = true

	estado_actual = EstadoJuego.HALL_OF_FAME_MENU
	actualizar_visual_menu_hof()

# Select the Q/W/E, A/S/D, or Main Menu Help row; Enter activates Main Menu.
func manejar_input_help(event: InputEventKey) -> void:
	match event.keycode:
		KEY_UP:
			fila_help_sel = posmod(fila_help_sel - 1, FILAS_HELP_INTERACTIVAS)
			angulo_demo_help = 0.0
			actualizar_visual_help()
		KEY_DOWN:
			fila_help_sel = posmod(fila_help_sel + 1, FILAS_HELP_INTERACTIVAS)
			angulo_demo_help = 0.0
			actualizar_visual_help()
		KEY_Q, KEY_W, KEY_E:
			fila_help_sel = 0
			angulo_demo_help = 0.0
			actualizar_visual_help()
		KEY_A, KEY_S, KEY_D:
			fila_help_sel = 1
			angulo_demo_help = 0.0
			actualizar_visual_help()
		KEY_ENTER, KEY_KP_ENTER:
			if fila_help_sel == 2:
				cerrar_pantalla_ayuda_a_hof()
		KEY_ESCAPE:
			cerrar_pantalla_ayuda_a_hof()

# Open the credits panel from setup.
func abrir_pantalla_creditos() -> void:
	estado_actual = EstadoJuego.CREDITS_MODAL
	if panel_setup != null:
		panel_setup.visible = false
	if panel_credits != null:
		panel_credits.visible = true

# Navigate setup rows and commit the selected values.
func manejar_input_setup(event: InputEventKey) -> void:
	match event.keycode:
		KEY_UP:
			fila_setup_sel = posmod(fila_setup_sel - 1, TOTAL_FILAS_SETUP)
			actualizar_visual_setup()
		KEY_DOWN:
			fila_setup_sel = posmod(fila_setup_sel + 1, TOTAL_FILAS_SETUP)
			actualizar_visual_setup()
		KEY_LEFT: ajustar_valor_setup(-1)
		KEY_RIGHT: ajustar_valor_setup(1)
		KEY_ENTER, KEY_KP_ENTER:
			if fila_setup_sel == TOTAL_FILAS_SETUP - 1:
				abrir_pantalla_creditos()
			else:
				panel_setup.visible = false
				estado_actual = EstadoJuego.HALL_OF_FAME_MENU
		KEY_ESCAPE:
			panel_setup.visible = false
			estado_actual = EstadoJuego.HALL_OF_FAME_MENU

# Close credits and return to setup.
func manejar_input_credits(event: InputEventKey) -> void:
	match event.keycode:
		KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE:
			if panel_credits != null:
				panel_credits.visible = false
			if panel_setup != null:
				panel_setup.visible = true
			estado_actual = EstadoJuego.SETUP_MODAL
			actualizar_visual_setup()

# Apply a bounded change to the selected setup field.
func ajustar_valor_setup(delta_val: int) -> void:
	match fila_setup_sel:
		0: nivel_inicial_setup = clampi(nivel_inicial_setup + delta_val, 0, 20)
		1: ancho_setup = clampi(ancho_setup + delta_val, MIN_XY, MAX_XY)
		2: largo_setup = clampi(largo_setup + delta_val, MIN_XY, MAX_XY)
		3: alto_setup = clampi(alto_setup + delta_val, MIN_ALTO, MAX_ALTO)
		4:
			indice_idioma = posmod(indice_idioma + delta_val, IDIOMAS.size())
			aplicar_idioma()
		5:
			abrir_pantalla_creditos()
	actualizar_visual_setup()

# Rebuild setup row text and selection colors from the current settings.
func actualizar_visual_setup() -> void:
	var cod_lang: String = IDIOMAS[clampi(indice_idioma, 0, IDIOMAS.size() - 1)]
	var nom_lang: String = str(NOMBRES_IDIOMA.get(cod_lang, cod_lang))
	var filas_datos := [
		{"campo": t_str("setup_start_level") + ":", "valor": str(nivel_inicial_setup), "rango": "(0 - 20)"},
		{"campo": t_str("setup_width") + ":", "valor": str(ancho_setup), "rango": "(%d - %d)" % [MIN_XY, MAX_XY]},
		{"campo": t_str("setup_length") + ":", "valor": str(largo_setup), "rango": "(%d - %d)" % [MIN_XY, MAX_XY]},
		{"campo": t_str("setup_depth") + ":", "valor": str(alto_setup), "rango": "(%d - %d)" % [MIN_ALTO, MAX_ALTO]},
		{"campo": t_str("setup_language") + ":", "valor": cod_lang, "rango": "(%s)" % nom_lang},
		{"campo": t_str("setup_credits") + ":", "valor": t_str("setup_open_action"), "rango": "ENTER"}
	]
	var verde_sel := Color(0.2, 1.0, 0.35)
	var amarillo_norm := Color(0.96, 0.93, 0.2)
	for i in range(setup_filas_ui.size()):
		var fila: Dictionary = setup_filas_ui[i]
		var dato: Dictionary = filas_datos[i]
		var seleccionado := (i == fila_setup_sel)
		var col := verde_sel if seleccionado else amarillo_norm

		var lbl_fl_izq: Label = fila["fl_izq"]
		var lbl_campo: Label = fila["campo"]
		var lbl_valor: Label = fila["valor"]
		var lbl_rango: Label = fila["rango"]
		var lbl_fl_der: Label = fila["fl_der"]

		lbl_fl_izq.text = "▶" if seleccionado else " "
		lbl_campo.text = str(dato["campo"])
		lbl_valor.text = str(dato["valor"])
		lbl_rango.text = str(dato["rango"])
		lbl_fl_der.text = "◀" if seleccionado else " "

		for l in [lbl_fl_izq, lbl_campo, lbl_valor, lbl_rango, lbl_fl_der]:
			l.add_theme_color_override("font_color", col)

# Refresh the visible top-ten entries for the currently selected pit size.
func refrescar_tabla_hall_of_fame() -> void:
	var lista_pit: Array = obtener_lista_hof(clave_pit_actual)
	var amarillo_hof := Color(0.96, 0.93, 0.2)
	var verde_activo := Color(0.2, 1.0, 0.35)
	for i in range(MAX_TOP_SCORES):
		var fila_ui: Dictionary = filas_hof_labels[i]
		var lbl_pos: Label = fila_ui["pos"]
		var lbl_nom: Label = fila_ui["nom"]
		var lbl_pts: Label = fila_ui["pts"]
		var lbl_fec: Label = fila_ui["fec"]
		if i < lista_pit.size():
			var reg: Dictionary = lista_pit[i]
			var nom_str: String = str(reg["nombre"])
			var activo := (i == indice_nuevo_record and estado_actual == EstadoJuego.HALL_OF_FAME_NOMBRE)
			if activo:
				lbl_nom.text = nombre_ingresado + ".".repeat(MAX_NOMBRE_LEN - nombre_ingresado.length())
			else:
				lbl_nom.text = ".........." if nom_str.is_empty() else nom_str.rpad(MAX_NOMBRE_LEN, ".")
			var col := verde_activo if activo else amarillo_hof
			lbl_pos.add_theme_color_override("font_color", col)
			lbl_nom.add_theme_color_override("font_color", col)
			lbl_pts.add_theme_color_override("font_color", col)
			lbl_fec.add_theme_color_override("font_color", col)
			lbl_pts.text = str(int(reg["puntaje"]))
			lbl_fec.text = "(%s)" % str(reg["fecha"])
		else:
			lbl_nom.text = ".........."
			lbl_pts.text = "......"
			lbl_fec.text = "(..........)"
			for l in [lbl_pos, lbl_nom, lbl_pts, lbl_fec]:
				l.add_theme_color_override("font_color", amarillo_hof)

# Format the local date stored beside a new high-score entry.
func obtener_fecha_actual_str() -> String:
	var d := Time.get_date_dict_from_system()
	return "%02d-%02d-%04d" % [int(d["month"]), int(d["day"]), int(d["year"])]

# Serialize all pit-specific records to the user data directory.
func guardar_hall_of_fame() -> void:
	var file := FileAccess.open(RUTA_HALL_OF_FAME, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(hall_of_fame_por_pit))

# Load saved records and tolerate missing, invalid, or legacy array-form data.
func cargar_hall_of_fame() -> void:
	hall_of_fame_por_pit.clear()
	if FileAccess.file_exists(RUTA_HALL_OF_FAME):
		var file := FileAccess.open(RUTA_HALL_OF_FAME, FileAccess.READ)
		if file != null:
			var parsed = JSON.parse_string(file.get_as_text())
			if parsed is Dictionary:
				for k in parsed.keys():
					if parsed[k] is Array:
						hall_of_fame_por_pit[str(k)] = parsed[k]
			elif parsed is Array:
				hall_of_fame_por_pit[clave_pit_actual] = parsed
	actualizar_high_score_actual()

# Convenience wrapper for the common bordered panel style.
func crear_panel_borde(color_borde: Color, color_fondo: Color, grosor: int) -> PanelContainer:
	return crear_panel_borde_amplio(color_borde, color_fondo, grosor, 6, 4)

# Create a reusable panel with configurable border and content margins.
func crear_panel_borde_amplio(color_borde: Color, color_fondo: Color, grosor: int, margen_h: int, margen_v: int) -> PanelContainer:
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = color_fondo
	sb.border_color = color_borde
	sb.set_border_width_all(grosor)
	sb.content_margin_left = margen_h
	sb.content_margin_right = margen_h
	sb.content_margin_top = margen_v
	sb.content_margin_bottom = margen_v
	panel.add_theme_stylebox_override("panel", sb)
	return panel

# Create a label using the shared monospace font and requested visual style.
func crear_etiqueta(texto: String, tamano: int, color_texto: Color, alineacion: HorizontalAlignment) -> Label:
	var lbl := Label.new()
	lbl.text = texto
	lbl.horizontal_alignment = alineacion
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if fuente_monospace != null:
		lbl.add_theme_font_override("font", fuente_monospace)
	lbl.add_theme_font_size_override("font_size", tamano)
	lbl.add_theme_color_override("font_color", color_texto)
	return lbl

# Monospace-label helper retained for call sites that explicitly request the retro font.
func crear_etiqueta_mono(texto: String, tamano: int, color_texto: Color, alineacion: HorizontalAlignment) -> Label:
	var lbl := Label.new()
	lbl.text = texto
	lbl.horizontal_alignment = alineacion
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if fuente_monospace != null:
		lbl.add_theme_font_override("font", fuente_monospace)
	lbl.add_theme_font_size_override("font_size", tamano)
	lbl.add_theme_color_override("font_color", color_texto)
	return lbl

# Add a centered bordered data box to a HUD column and return its value label.
func crear_caja_dato(padre: VBoxContainer, texto_inicial: String, tamano: int, color_texto: Color, alineacion: HorizontalAlignment) -> Label:
	var cont := CenterContainer.new()
	cont.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	padre.add_child(cont)

	var caja := crear_panel_borde_amplio(Color(0.05, 0.15, 0.85), Color(0.0, 0.0, 0.0), 2, 7, 5)
	cont.add_child(caja)
	cajas_dato_der.append(caja)

	var lbl := crear_etiqueta(texto_inicial, tamano, color_texto, alineacion)
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	caja.add_child(lbl)
	return lbl

# Synchronize score labels, game-over panels, level bar, and pit-size display.
func actualizar_hud() -> void:
	if lbl_nivel_valor != null:
		lbl_nivel_valor.text = str(nivel)
	if lbl_score_valor != null:
		lbl_score_valor.text = str(puntaje)
	if lbl_cubes_valor != null:
		lbl_cubes_valor.text = str(fichas_jugadas)
	if lbl_high_score_valor != null:
		lbl_high_score_valor.text = str(high_score)
	if lbl_pit_valor != null:
		lbl_pit_valor.text = "%d x %d x %d" % [ancho_pozo, largo_pozo, alto_pozo]
	if lbl_game_over_texto != null:
		lbl_game_over_texto.text = t_str("paused") if estado_actual == EstadoJuego.PAUSADO else t_str("game_over")
	if panel_game_over != null:
		panel_game_over.visible = (estado_actual in [EstadoJuego.GAME_OVER, EstadoJuego.PAUSADO])
	if panel_press_enter != null:
		panel_press_enter.visible = (estado_actual == EstadoJuego.GAME_OVER)

	var altura_activa: int = clampi(alto_pozo, MIN_ALTO, MAX_ALTO)
	var verde_borde := Color(0.0, 0.85, 0.2)
	var transparente := Color(0.0, 0.0, 0.0, 0.0)

	var colores_por_pos_abajo: Dictionary = {}
	for y_pozo in range(alto_pozo):
		var pos_desde_fondo: int = (alto_pozo - 1) - y_pozo
		if pos_desde_fondo < altura_activa and nivel_tiene_fichas(y_pozo):
			colores_por_pos_abajo[pos_desde_fondo] = obtener_color_nivel(y_pozo)

	for pos_abajo in range(TOTAL_POSICIONES_BARRA):
		var idx_visual: int = (TOTAL_POSICIONES_BARRA - 1) - pos_abajo
		if idx_visual < 0 or idx_visual >= celdas_barra_19.size():
			continue

		var celda: PanelContainer = celdas_barra_19[idx_visual]
		var relleno: ColorRect = rellenos_barra_19[idx_visual]
		var sb := celda.get_theme_stylebox("panel") as StyleBoxFlat

		var dentro_rect_verde: bool = (pos_abajo < altura_activa)
		if sb != null:
			if dentro_rect_verde:
				sb.border_color = verde_borde
				sb.border_width_left = 2
				sb.border_width_right = 2
				sb.border_width_top = 1 if pos_abajo == altura_activa - 1 else 0
				sb.border_width_bottom = 1 if pos_abajo == 0 else 0
			else:
				sb.border_color = transparente
				sb.set_border_width_all(0)

		if dentro_rect_verde and colores_por_pos_abajo.has(pos_abajo):
			relleno.color = colores_por_pos_abajo[pos_abajo]
		else:
			relleno.color = transparente
