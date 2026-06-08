extends Node

var cone_scene = preload("res://assets/obstacle/cone.tscn")
var concrete_barrier_scene = preload("res://assets/obstacle/concrete_barrier.tscn")
var obstacle_types : = [cone_scene, concrete_barrier_scene]
var obstacles : Array

#game Variables
const JEEPNEY_START_POS:= Vector2i(-150,485)
const CAM_START_POS := Vector2(576, 324)
var difficulty
const MAX_DIFFICULTY : int = 2

var score : int
const SCORE_MODIFIER : int = 10
var high_score : int
var speed : float 
const START_SPEED : float = 10.0
const MAX_SPEED : int = 25
const SPEED_MODIFIER : int = 5000
var screen_size : Vector2i
var ground_height : int
var game_running : bool
var last_obs

func _ready() :
	$GameOverMusic.process_mode = Node.PROCESS_MODE_ALWAYS
	screen_size = get_window().size
	ground_height = $Ground.get_node("Sprite2D").texture.get_height()
	$GameOver.get_node("Button").pressed.connect(new_game)
	new_game()
	$Music.play()
	$GameOverMusic.stop()

func new_game():
	#reset variables
	score = 0
	show_score()
	game_running = false
	get_tree().paused = false
	difficulty = 0
	$Music.play()
	
	#reset the nodes
	screen_size = get_window().size
	$Jeepney.position = JEEPNEY_START_POS
	$Jeepney.velocity = Vector2i(0,0)
	$Camera2D.position = CAM_START_POS
	$Ground.position = Vector2i(0,0)
	
	
	#delete all obstacle
	for obs in obstacles:
		obs.queue_free()
	obstacles.clear()
	#reset hud and gameover screens
	$HUD.get_node("StartLabel").show()
	$GameOver.hide()
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	if game_running: 
		#speed up and adjust difficulty
		speed = START_SPEED + score / SPEED_MODIFIER
		if speed > MAX_SPEED:
			speed = MAX_SPEED
		adjust_difficulty()
			
		#generate obstacles
		generate_obs()
		#move jeepney and camera
		$Jeepney.position.x += speed
		$Camera2D.position.x += speed
		
		#update score
		score += speed
		show_score()
		
		#update ground position
		if $Camera2D.position.x - $Ground.position.x > screen_size.x * 1.35:
			$Ground.position.x += screen_size.x
			
		
	else: 
		if Input.is_action_pressed("ui_accept"):
			game_running = true
			$HUD.get_node("StartLabel").hide()
		
		
func generate_obs():
	#generate ground obstacles
	if obstacles.is_empty() or last_obs.position.x < score + randi_range(300, 500):
		var obs_type = obstacle_types[randi() % obstacle_types.size()]
		var obs
		var max_obs = difficulty + 1 
		for i in range(randi() % max_obs + 1):
			obs = obs_type.instantiate()
			var obs_height = obs.get_node("Sprite2D").texture.get_height()
			var obs_scale = obs.get_node("Sprite2D").scale
			var obs_x : int = screen_size.x + score + 100 + (i * 100)
			var obs_y : int = screen_size.y - ground_height - (obs_height * obs_scale.y / 2) + 850
			last_obs = obs
			obs.position = Vector2i(obs_x, obs_y)
			add_child(obs)
			obstacles.append(obs)
			add_obs(obs, obs_x, obs_y)
	
func add_obs(obs, x, y):
	obs.position = Vector2i(x, y)
	obs.body_entered.connect(hit_obs)
	add_child(obs)
	obstacles.append(obs)
	
func remove_obs(obs):
	obs.queue_free()
	obstacles.erase(obs)

func hit_obs(body):
	if body.name == "Jeepney":
		game_over()
		
func show_score():
	$HUD.get_node("ScoreLabel").text = "Score: " + str(score / SCORE_MODIFIER)
	
func check_high_score():
	if score > high_score:
		high_score = score 
		$HUD.get_node("HighscoreLabel").text = "HIGHSCORE: " + str(score / SCORE_MODIFIER)
func adjust_difficulty():
	difficulty = score / SPEED_MODIFIER
	if difficulty > MAX_DIFFICULTY:
		difficulty = MAX_DIFFICULTY
		
func game_over():
	$Music.stop()
	$GameOverMusic.play()
	check_high_score()
	get_tree().paused = true
	game_running = false
	$GameOver.show()
