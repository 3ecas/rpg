class_name Ledger
extends RefCounted
## Remembers what is gathered, killed or opened, also while its part of the
## world is not loaded. Counts only time spent playing.

var now := 0.0

var _back_at: Dictionary[Vector3i, float] = {}


func mark(key: Vector3i, seconds: float) -> void:
	_back_at[key] = now + seconds


## Zero when it is there again.
func seconds_left(key: Vector3i) -> float:
	var left: float = _back_at.get(key, 0.0) - now
	if left <= 0.0:
		_back_at.erase(key)
	return maxf(left, 0.0)
