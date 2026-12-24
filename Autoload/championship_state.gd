extends Node

var active_cup: String = ""
var active_event: int = -1   # which of the cup's races is being run (see ClubCups.EVENTS)
var championship_mode: bool = false
func reset():
	active_cup = ""
	active_event = -1
	championship_mode = false
