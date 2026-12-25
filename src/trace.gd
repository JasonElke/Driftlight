extends RefCounted
# Portable path when the optional macOS library is absent.
var position:Vector2
var velocity:Vector2
var ocean=preload("res://src/ocean.gd").new()
func trace(p,v,rocks,zones):
	position=p
	velocity=v
	ocean.zones=zones
	ocean.warped=false
	var path=PackedVector2Array([p])
	const DT=1./120
	for tick in 300:
		if velocity.length()<.001:break
		ocean.apply(self,DT)
		position+=velocity.normalized()*maxf(0.,velocity.length()*DT-260*DT*DT)
		var limit=position.clamp(Vector2(72,148),Vector2(1208,622))
		if limit.x!=position.x:velocity.x*=-1
		if limit.y!=position.y:velocity.y*=-1
		position=2*limit-position
		for a in rocks:
			var offset=position-Vector2(a[0],a[1])
			var depth=a[2]+16-offset.length()
			if depth>0:
				position+=offset.normalized()*2*depth
				if velocity.dot(offset)<0:velocity=velocity.bounce(offset.normalized())
		velocity=velocity.move_toward(Vector2.ZERO,520*DT)
		path.append(position)
	return path
