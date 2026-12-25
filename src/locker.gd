extends RefCounted
const ITEMS=["Scout","Magnet","Guardian","Reserve","Chronos"]
const INFO=["Standard hull","Wide pearl pickup","One impact refund","One extra boost","Z to undo once"]
const COLORS=["ffffff","72ffe7","ff7ba6","bda2ff","6cd4ff"]
var profile
var active=0
var charge=false
var bonus=0
var radius=34

func inventory():
	return int(profile.get_value("locker","owned",1))

func credits():
	return int(profile.get_value("locker","credits",0))

func select(index):
	var owned=inventory()
	if not (owned & (1<<index)):
		if credits()<index:return false
		profile.set_value("locker","credits",credits()-index)
		profile.set_value("locker","owned",owned | (1<<index))
	profile.set_value("locker","selected",index)
	return true

func equip():
	active=clampi(profile.get_value("locker","selected",0),0,4)
	charge=active in [2,4]
	bonus=int(active==3)
	radius=54 if active==1 else 34

func reward(id):
	if not profile.has_section_key("salvage",id):
		profile.set_value("salvage",id,true)
		profile.set_value("locker","credits",credits()+2)
