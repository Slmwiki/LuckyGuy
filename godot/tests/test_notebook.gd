extends SceneTree
# Run in a disposable user directory; never modifies the bundled files.
const PIN := "16264777732E8C94"
const TEMPLATE_SHA := "8b727731a555e34fc26320289fbea925ae0987650d9af9a7b2990904abe596b3"
const SHERPA_SHA := "bf6e7bc448e801eaad05516688ec2ee0d151d9b1f96a0d90e931a3c418f8a9de"
var failures := 0

func check(condition: bool, label: String) -> void:
	if condition:
		print("PASS ", label)
	else:
		push_error("FAIL " + label)
		failures += 1

func read_data(path: String) -> Dictionary:
	var html := FileAccess.get_file_as_string(path)
	var i := html.find("/*DATA_START*/")
	var k := html.find("/*DATA_END*/", i)
	return NotebookPatcher._extract_data(html.substr(i, k - i))

func _initialize() -> void:
	check(FileAccess.get_sha256("res://data/template.html") == TEMPLATE_SHA, "exact empty template")
	check(FileAccess.get_sha256("res://data/sherpa1.7e3.html") == SHERPA_SHA, "exact Sherpa v1.7e3")
	var mgr := NotebookManager.new()
	mgr.workspace_dir = ProjectSettings.globalize_path("user://regression-" + str(Time.get_ticks_usec()))
	DirAccess.make_dir_recursive_absolute(mgr.workspace_dir)
	var created := mgr.create_notebook("Regression")
	check(created.get("ok", false), "new notebook from template")
	if not created.get("ok", false):
		quit(1)
		return
	var path: String = created["path"]
	var original := FileAccess.get_file_as_string(path)
	var base := read_data(path)
	check(base.get("ok", false) and base.get("pin") == PIN, "original core verifies")
	var note := "Unicode: Ж; \"quotes\" </script> /*DATA_END*/ 🧪"
	var first := NotebookPatcher.append_voice_note(path, note, "", "AL")
	check(first.get("ok", false), "first voice note")
	if not first.get("ok", false):
		quit(1)
		return
	check(FileAccess.get_file_as_string(first["archive"]) == original, "archive exact original")
	var after_first := FileAccess.get_file_as_string(path)
	var second := NotebookPatcher.append_voice_note(path, "Second; line\nwith Unicode", "", "AL")
	check(second.get("ok", false), "second append")
	if second.get("ok", false):
		check(FileAccess.get_file_as_string(second["archive"]) == after_first, "archive exact previous")
	var private := NotebookPatcher.append_voice_note(path, "Private; note", "♡", "AL")
	check(private.get("ok", false), "private note")
	var result := read_data(path)
	check(result.get("ok", false), "round-trip pinned core")
	if result.get("ok", false):
		var rec: Dictionary = result["tiddlers"].get(first["id"], {})
		check(rec.get("parsed", {}).get("content", "").contains(note), "semicolon, quote, Unicode preserved")
		check(rec.get("parsed", {}).get("content", "").contains("Second; line"), "both entries preserved")
		check(SlmCore.verify_chk(rec) == "matches", "native T.chk verifies")
		check(result["log"].size() == base["log"].size() + 3, "original event log plus 3 events")
		if private.get("ok", false):
			var pr: Dictionary = result["tiddlers"].get(private["id"], {})
			check(pr.get("parsed", {}).get("tail", {}).get("public", true) == false, "private marker remains non-public")
			check(pr.get("parsed", {}).get("tail", {}).get("fmt") == 2, "private fmt:2")
	var corrupt := mgr.workspace_dir + "/bad.html"
	var bad := original.replace(PIN, "0000000000000000")
	var f := FileAccess.open(corrupt, FileAccess.WRITE)
	f.store_string(bad)
	f.close()
	check(not NotebookPatcher.append_voice_note(corrupt, "Must fail", "", "AL").get("ok", false), "incorrect pin rejected")
	check(FileAccess.get_file_as_string(corrupt) == bad, "invalid notebook left intact")
	for name in ["sherpa1.7e3.html", "empty-notebook.html", "leaf.html"]:
		var tech := FileAccess.open(mgr.workspace_dir + "/" + name, FileAccess.WRITE)
		tech.store_string("technical file")
		tech.close()
	check(mgr.scan_notebooks().size() == 2, "technical HTML excluded from notebook picker")
	print("TEST_NOTEBOOK=" + path)
	quit(0 if failures == 0 else 1)
