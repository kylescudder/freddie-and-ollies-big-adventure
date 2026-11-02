class_name HouseTextures
extends RefCounted
## Small procedural textures for the house: boards, carpet, tiles, brick and the tartan duvet.
## Materials use world-space triplanar mapping, so neighbouring boxes line up seamlessly.

static var cache: Dictionary = {}

static func surface(key: String, image: Image, tile: float, roughness: float = 0.85) -> StandardMaterial3D:
	if cache.has(key):
		return cache[key]
	image.generate_mipmaps()
	var result := StandardMaterial3D.new()
	result.albedo_texture = ImageTexture.create_from_image(image)
	result.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	result.uv1_triplanar = true
	result.uv1_world_triplanar = true
	result.uv1_scale = Vector3.ONE/tile
	result.roughness = roughness
	cache[key] = result
	return result

## Boards run front-to-back. `tile` is the game-metre width covered by eight boards.
static func boards(hex: String, tile: float = 2.0) -> StandardMaterial3D:
	var key := "boards"+hex
	if cache.has(key):
		return cache[key]
	var base := Color(hex)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(hex)
	var image := Image.create(256,256,false,Image.FORMAT_RGB8)
	for column in range(8):
		var x := column*32
		var v := rng.randi_range(0,255)
		var covered := 0
		while covered<256:
			var length := mini(rng.randi_range(90,200),256-covered)
			var tone := base.lightened(rng.randf_range(-0.04,0.1)) if rng.randf()>0.5 else base.darkened(rng.randf_range(0.0,0.12))
			fill_wrapped(image,Rect2i(x,v+covered,32,length),tone)
			fill_wrapped(image,Rect2i(x,v+covered,32,1),base.darkened(0.35))
			for grain in range(3):
				fill_wrapped(image,Rect2i(x+rng.randi_range(4,28),v+covered+rng.randi_range(4,30),1,rng.randi_range(30,length)),tone.darkened(0.07))
			covered += length
		image.fill_rect(Rect2i(x,0,1,256),base.darkened(0.4))
	return surface(key,image,tile,0.62)

static func fill_wrapped(image: Image, rect: Rect2i, color: Color) -> void:
	var y := posmod(rect.position.y,256)
	var first := mini(rect.size.y,256-y)
	image.fill_rect(Rect2i(rect.position.x,y,rect.size.x,first),color)
	if first<rect.size.y:
		image.fill_rect(Rect2i(rect.position.x,0,rect.size.x,rect.size.y-first),color)

## Speckled pile, like the grey shag carpet upstairs and on the stairs.
static func carpet(hex: String, speckle: float = 0.08) -> StandardMaterial3D:
	var key := "carpet"+hex
	if cache.has(key):
		return cache[key]
	var base := Color(hex)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(key)
	var image := Image.create(128,128,false,Image.FORMAT_RGB8)
	for y in range(128):
		for x in range(128):
			var shade := rng.randf_range(-speckle,speckle)+sin(x*0.09+y*0.05)*0.02
			image.set_pixel(x,y,base.lightened(shade) if shade>0 else base.darkened(-shade))
	return surface(key,image,1.1,1.0)

## Tiles with grout. `bond` offsets alternate rows, as in metro tiles and brick.
static func tiles(hex: String, grout: String, width: int, height: int, tile: float, bond: bool, roughness: float = 0.3, variation: float = 0.03) -> StandardMaterial3D:
	var key := "tiles%s%s%d%d%s" % [hex,grout,width,height,bond]
	if cache.has(key):
		return cache[key]
	var base := Color(hex)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(key)
	var image := Image.create(256,256,false,Image.FORMAT_RGB8)
	image.fill(Color(grout))
	for row in range(256/height):
		var offset := width/2 if bond and row%2==1 else 0
		for column in range(-1,256/width+1):
			var x := column*width+offset
			var tone := base.lightened(rng.randf_range(-variation,variation))
			var rect := Rect2i(x+2,row*height+2,width-4,height-4).intersection(Rect2i(0,0,256,256))
			if rect.size.x>0:
				image.fill_rect(rect,tone)
				image.fill_rect(Rect2i(rect.position.x,rect.position.y,rect.size.x,2),tone.lightened(0.12))
	return surface(key,image,tile,roughness)

## Red-and-cream tartan, as on the bedroom duvet.
static func tartan() -> StandardMaterial3D:
	if cache.has("tartan"):
		return cache["tartan"]
	var cream := Color("efe8dc")
	var red := Color("bf3b36")
	var image := Image.create(128,128,false,Image.FORMAT_RGB8)
	for y in range(128):
		for x in range(128):
			var band_x := (x%64)<22
			var band_y := (y%64)<22
			var line := (x%64)==40 or (y%64)==40
			var color := cream
			if band_x and band_y:
				color = red.darkened(0.25)
			elif band_x or band_y:
				color = red
			if line:
				color = color.darkened(0.35)
			image.set_pixel(x,y,color)
	return surface("tartan",image,1.0,0.95)
