extends RefCounted
# Quest items are unique and derived from chapter progress. Ordinary pickups
# can stack, and are stored in the existing save slot.
const Story=preload("res://scripts/story_data.gd")
const Step=Story.Step
const MEDICINE := {"fever":25,"wrap":20,"rehydrate":15}
const ITEMS := {
 "fever":["fever","Gamot sa lagnat","Tinatanggal ang lagnat. Magpalit kung basa pa ang damit."],
 "wrap":["wrap","Benda","Inaalis ang pilay para makalakad nang maayos."],
 "rehydrate":["rehydrate","Elektrolit","Tubig +45. Tinatanggal ang hilo sa init."],
 "bread":["bread","Mainit na pandesal","Lakas +28"],
 "meal":["meal","Kanin at ulam","Lakas +75, takot −10"],
 "tea":["coffee","Salabat","Lakas +12, takot −35"],
 "cell":["cell","Baterya","Tatlong karga ng kagamitan."],
 "map":["map","Mapa ng San Isidro","Nakatiklop na mapa ng mga bahay at kanto. Makikita rito ang lokasyon mo at ang susunod na pupuntahan."],
 "notes":["notes","Kuwaderno","Dito nakatala ang mga pahiwatig at ebidensiya."],
 "mail":["envelope","Itim na sobre","May kaluluwang hindi makaalis sa court. Alamin kung bakit siya nananatili. Huwag mo siyang sasaktan. Pakinggan mo siya."],
 "id":["id","ID ni Elena",Story.SCENES.nena[6][1]],
 "page":["page","Basang papel",Story.SCENES.paper[0][1]],
 "receipt":["receipt","Resibo ng kahon",Story.SCENES.cabinet[0][1]],
 "school":["school","Litrato ng paaralan",Story.SCENES.carton[0][1]],
 "key":["key","Susi blg. 12",Story.SCENES.table[0][1]],
 "file":["file","Talaan ng paglikas",Story.SCENES.folder[2][1]],
 "letter":["letter","Sulat ng mga bata",Story.SCENES.folder[1][1]],
 "secret":["secret","Lihim na litrato",Story.SCENES.photo[1][1]],
 "paid":["envelope","Mensahe mula kay S.","Magaling. Pinili mong makinig sa halip na matakot. Isa na ang nakapagpahinga. Marami pa silang naghihintay."],
 "books":["notes","Mga aklat ni Mila","Dalhin sa aklatan sa silid 201. Hanapin si Gng. Belen."],
 "tape":["tape","Lumang cassette","Dalhin kay DJ Amihan sa silid 505 ng paaralan."],
 "coffee":["coffee","Kape","Mainit na kape para sa mahabang gabi."]
}
const STACKABLE := ["coffee","books","tape","bread","meal","tea","cell","fever","wrap","rehydrate"]
var items := {}
var extra := {}

func restore(data) -> void:
 extra.clear()
 items.clear()
 if data is Dictionary:
  for id in data:
   if id in STACKABLE and int(data[id])>0: extra[id]=int(data[id])

func save_state() -> Dictionary:
 return items.duplicate()

func sync(step: int, mask: int) -> void:
 # Reconcile old saves and pickups in any order from the actual case state.
 items.clear()
 add_pickup("map")
 add_pickup("notes")
 if step>=Step.STORE: add_pickup("mail")
 if step>=Step.FIRST: add_pickup("id")
 if step>=Step.EDDIE: add_pickup("page")
 if mask & 1: add_pickup("receipt")
 if mask & 2: add_pickup("school")
 if mask & 4: add_pickup("key")
 if step>=Step.ELENA:
  add_pickup("file")
  add_pickup("letter")
 if step>=Step.REPORT: add_pickup("secret")
 if step>=Step.DONE: add_pickup("paid")
 items.merge(extra)

func add_pickup(id: String, amount:=1) -> bool:
 if not ITEMS.has(id) or amount<=0: return false
 if id in STACKABLE:
  extra[id]=int(extra.get(id,0))+amount
  items[id]=extra[id]
 elif items.has(id):
  return false
 else:
  items[id]=1
 return true
