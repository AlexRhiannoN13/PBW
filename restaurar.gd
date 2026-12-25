extends SceneTree
func _initialize():call_deferred("test")
func guard():
 await create_timer(24).timeout
 quit(1)
func test():
 guard()
 if not OS.get_cmdline_user_args().has("--perfil-vacio") or FileAccess.file_exists("user://mora2.json") or FileAccess.file_exists("user://mora2.json.old") or FileAccess.file_exists("user://arte.png") or FileAccess.file_exists("user://Aurora.zip"):
  quit(2)
  return
 root.size=Vector2i(1560,720)
 root.content_scale_size=Vector2i(1280,720)
 var scene=load("res://principal.tscn")
 var g=scene.instantiate()
 root.add_child(g)
 await process_frame
 g.act("Inicio")
 g.act("Lluvia")
 g.act("Ropa")
 g.act("Moño")
 g.act("Alfombra")
 g.move_prop("Mesa",Vector3(2,0,2))
 g.hold("Osito")
 g.act("Pintar")
 g.paint_point(Vector2(100,100))
 g.paint_point(Vector2(200,150))
 g.finish_art()
 var f=FileAccess.open("user://Aurora.zip",FileAccess.WRITE)
 f.store_buffer(FileAccess.get_file_as_bytes("res://Aurora.zip"))
 f.close()
 g.act("Importar")
 assert(g.active)
 var before=g.cam.position
 g.press(1,Vector2(820,520),true)
 g.press(2,Vector2(960,520),true)
 g.drag(2,Vector2(1110,520))
 g.camera(1.)
 assert(g.cam.position.distance_to(before)>1)
 g.save()
 g.save()
 for i in 2:
  g.set_process(false)
  g.sound.music.stop()
  g.sound.fx.stop()
  g.sound.weather.stop()
  await create_timer(.5).timeout
  g.queue_free()
  await process_frame
  if i==1:
   var bad=FileAccess.open("user://mora2.json",FileAccess.WRITE)
   bad.store_string("{bad")
   bad.close()
  g=scene.instantiate()
  root.add_child(g)
  await process_frame
  assert(g.held=="Osito" and g.rain and g.dress==1 and g.bow and g.active)
  assert(g.home.items.Mesa.position.x==2)
  assert(g.canvas.get_pixel(100,100).r<.8)
  print("Restauración OK ",i)
  print("PBW guardado ",i)
 g.sound.music.stop()
 g.sound.weather.stop()
 await create_timer(.5).timeout
 quit()
