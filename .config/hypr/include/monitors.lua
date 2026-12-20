hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "1" })

hl.exec_cmd("hyprctl output create headless Virtual")
hl.monitor({ output = "Virtual", mode = "3840x2160@120", position = "100000x100000", scale = "1", disabled = true })
