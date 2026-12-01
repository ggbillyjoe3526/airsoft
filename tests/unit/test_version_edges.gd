extends GutTest
## Version edge cases (QA): game/core/version.gd must agree with tools/version.sh, which the release runs.


func test_two_digit_minor_and_build_numbers() -> void:
	assert_eq(Version.tag_for("0.10 Beta 12"), "0.10-beta.12")
	assert_eq(Version.name_for("0.10-beta.12"), "0.10 Beta 12")
	assert_eq(Version.name_for("1.0.0"), "1.0")


func test_leading_zeros_and_stray_spaces_are_refused() -> void:
	for bad: String in ["0.1 Dev 01", "00.1", "0.1.01", " 0.1 Dev 1", "0.1 Dev 1 ", "0.1  Dev 1", "0.1 Dev 10000"]:
		assert_eq(Version.tag_for(bad), "", bad)
	for bad: String in ["0.1-dev.01", "0.1-beta.0", "0.1.10000", "0.1-Dev.1", " 0.1.0", "0.1.0 "]:
		assert_eq(Version.name_for(bad), "", bad)


func test_a_trailing_newline_is_refused_like_tools_version_sh() -> void:
	# PCRE's $ also matches before a final newline; the patterns end in \z so these are refused like tools/version.sh.
	assert_eq(Version.tag_for("0.1 Dev 1\n"), "", "name with a trailing newline")
	assert_eq(Version.name_for("0.1-dev.1\n"), "", "tag with a trailing newline")


func test_rc_forms_agree_with_tools_version_sh() -> void:
	var script := ProjectSettings.globalize_path("res://tools/version.sh")
	if not FileAccess.file_exists("res://tools/version.sh") or OS.get_name() == "Windows":
		pending("tools/version.sh needs bash")
		return
	for form: String in ["1.0 RC 1", "0.10 RC 12", "0.1 Beta 3", "0.1 Dev 1", "0.1", "0.1.1", "1.0 rc 1", "1.0 Rc 1",
			"1.0 RC 0", "1.0 RC 01", "1.0-rc.1", "0.10-rc.12", "1.0-RC.1", "1.0-rc.0", "1.0-rc.01", "1.0-rc.1.1", "v1.0-rc.1"]:
		var out: Array = []
		var code := OS.execute("bash", [script, form], out, true)
		var accepted := code == 0
		var sh_name := ""
		var sh_tag := ""
		if accepted:
			for line: String in str(out[0]).split("\n"):
				if line.begins_with("name="):
					sh_name = line.trim_prefix("name=")
				elif line.begins_with("tag="):
					sh_tag = line.trim_prefix("tag=")
		var gd_tag := Version.tag_for(form)
		var gd_name := Version.name_for(form)
		assert_eq(accepted, gd_tag != "" or gd_name != "", "both accept or both refuse '%s'" % form)
		if accepted:
			assert_eq(gd_name if gd_name != "" else form, sh_name, "name of '%s'" % form)
			assert_eq(gd_tag if gd_tag != "" else form, sh_tag, "tag of '%s'" % form)


func test_windows_number_stage_rises_from_dev_to_release() -> void:
	if OS.get_name() == "Windows":
		pending("tools/version.sh needs bash")
		return
	var script := ProjectSettings.globalize_path("res://tools/version.sh")
	var names: Array[String] = ["1.0 Dev 9", "1.0 Beta 9", "1.0 RC 1", "1.0 RC 2", "1.0"]
	var last := PackedInt32Array([-1, -1])
	for n: String in names:
		var out: Array = []
		OS.execute("bash", [script, n], out, true)
		var number := ""
		for line: String in str(out[0]).split("\n"):
			if line.begins_with("number="):
				number = line.trim_prefix("number=")
		var parts := number.split(".")
		assert_eq(parts.size(), 4, n)
		var key := PackedInt32Array([parts[2].to_int(), parts[3].to_int()])
		assert_true(key[0] > last[0] or (key[0] == last[0] and key[1] > last[1]), "%s's number %s rises" % [n, number])
		last = key
