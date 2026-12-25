extends SceneTree
# HTTP test for the packaged Sherpa and exact empty template in the local server.
var server := LocalWebDAVServer.new()

func _initialize() -> void:
	var root := ProjectSettings.globalize_path("user://sherpa-http-test-" + str(Time.get_ticks_usec()))
	DirAccess.make_dir_recursive_absolute(root)
	var f := FileAccess.open(root + "/probe.txt", FileAccess.WRITE)
	f.store_string("probe")
	f.close()
	var port := int(OS.get_environment("SHERPA_TEST_PORT"))
	var result := server.start_server(root, port, "127.0.0.1")
	if not result.get("ok", false):
		push_error(str(result))
		quit(1)
		return
	print("HTTP_TEST_READY")
	create_timer(20.0).timeout.connect(func(): server.stop_server(); quit())
