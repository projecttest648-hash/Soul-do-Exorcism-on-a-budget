extends RefCounted
## The street is continuous. Stations are ordered west to east.
const ROUTE := ["apartment_map","hub","bayan","palengke","campus","avenida","central","rosario","bridge","estates","harbor","plaza","works","hills","salina","silong"]
const EXTENDED=["estates","harbor","plaza","works","hills"]
const SUBURB={"subdi":"estates","mansion":"estates","pier":"harbor","warehouse":"harbor","mall":"plaza","motel":"plaza","plant":"works","drain":"works","woods":"hills","village":"hills"}
const NEW={"salina":["Baybay ng Salina","Salina Coast","",""],"silong":["Bagong Silong","New Silong","",""],"subdi":["Subdivision ng Acacia","Acacia Subdivision","May liham pa rin sa bawat bakanteng bahay. Walang gustong magbukas.","Every empty house still gets letters. Nobody dares open them."],"mansion":["Mansiyon ng mga Vergara","Vergara Mansion","Huwag mong itatapon ang mga lumang susi. May silbi pa ang mga iyan.","Keep those old keys. They still have a use."],"pier":["Daungan ng Isda","Fish Port","Dalawang beses tumutunog ang busina kapag may bangkang nawawala.","Two horn blasts mean a boat has gone missing."],"warehouse":["Bodega ng Asukal","Sugar Warehouse","Kapag basa ang sahig, lumilitaw ang mga bakas ng paa.","When the floor gets wet, footprints appear."],"mall":["Liwasan Mall","Liwasan Mall","May patahian at gupitan dito. Puwede ka ring magpalit ng damit.","There's a tailor and a barber here. You can change your outfit too."],"motel":["Pahingahan sa Kanto","Corner Motel","May naiwan na talaan sa ilalim ng kampanilya.","There's a register under the desk bell."],"plant":["Pabrika ng Tela","Textile Mill","Tumigil ang makina noong baha. Pero tuwing gabi, naririnig ko pa rin.","The mill stopped during the flood. Yet I still hear it every night."],"drain":["Lagusan sa Ilalim","Storm Drain","May marka sa pader para sa bawat pagtaas ng tubig.","Every rise in the water left a mark on the wall."],"woods":["Gubat ng Balete","Balete Forest","Dito, kapag may tumawag sa iyo, huwag ka munang lilingon.","Out here, if someone calls your name, don't turn around right away."],"village":["Barrio Maligaya","Maligaya Hamlet","Iniluto ko na ang hapunan. Lagi kaming may isang ekstrang plato.","Supper is ready. We always set an extra place."],"estates":["Nayon ng Sampaguita","Sampaguita Village"],"harbor":["Pantalan ng Santa Ana","Santa Ana Harbor"],"plaza":["Plaza Rizal","Rizal Plaza"],"works":["Daang Bakal","Foundry Road"],"hills":["Sierra Verde","Sierra Verde"]}
const SITES:={"terminal":"avenida","cinema":"avenida","net":"avenida","hospital":"central","police":"central","tower":"central","church":"rosario","cemetery":"rosario","old":"bridge","bank":"bridge"}
# Public rides at Avenida and Distrito Central. The two jeepneys serve
# opposite halves of ROUTE, ordered from the nearest stop outwards.
const AVENIDA_JEEPS := {"jeep_west":Vector2(129,305),"jeep_east":Vector2(552,305)}
const BAYS := ["avenida","central"]
const STOPS := {"central":Vector2(344,303),"hub":Vector2(47,281),"bayan":Vector2(98,286),"palengke":Vector2(92,288),"campus":Vector2(103,286),"avenida":Vector2(344,303)}
const DRIVERS := {"central":"Mang Isko","hub":"Kuya Oca","bayan":"Mang Nestor","palengke":"Ate Vangie","campus":"Kuya Bal","avenida":"Ate Cora"}
const DRIVER_LOOK := {"central":3,"hub":4,"bayan":3,"palengke":5,"campus":6,"avenida":0}

const NAMES := {"wing_terminal":"Garahe","wing_cinema":"Silid ng proyektor","wing_net":"Silid ng server","wing_hospital":"Botika ng ospital","wing_police":"Mga tala","wing_tower":"Pagawaan","wing_church":"Koro","wing_cemetery":"Hardin","wing_old":"Tore ng kampana","wing_bank":"Bantayan","avenida":"Avenida","terminal":"Terminal ng jeep","cinema":"Sine Ligaya","net":"Internet café","central":"Distrito Central","hospital":"Ospital","police":"Presinto","tower":"Gusaling abandonado","rosario":"Sto. Rosario","church":"Simbahan","cemetery":"Sementeryo","bridge":"Tulay ng Ilog","old":"Lumang paaralan","bank":"Silong ng tulay","apartment_map":"Mga bahay","hub":"Kanto ni Aling Nena","bayan":"Bayan ng San Isidro","palengke":"Palengke","campus":"Mataas na Paaralan","gate":"Pasukan","fish":"Isdaan","fruit":"Prutasan","books":"Puwesto ng aklat","bakery":"Panaderya","rice":"Bigasan","flowers":"Bulaklakan"}
const NEW_STREETS=["salina","silong"]
const PORTS={"busport":"salina","depot":"salina","hotel90":"salina","convent":"salina","island":"salina","orphan":"silong","center7":"silong","fair":"silong","garage90":"silong","jail90":"silong"}
const DOORS := {
 "salina":{"busport":Vector2(111,158),"depot":Vector2(345,158),"hotel90":Vector2(573,158),"convent":Vector2(150,317),"island":Vector2(529,317)},
 "silong":{"orphan":Vector2(111,158),"center7":Vector2(345,158),"fair":Vector2(573,158),"garage90":Vector2(150,317),"jail90":Vector2(529,317)},
 "estates":{"subdi":Vector2(159,164),"mansion":Vector2(529,164)},
 "harbor":{"pier":Vector2(159,164),"warehouse":Vector2(529,164)},
 "plaza":{"mall":Vector2(159,164),"motel":Vector2(529,164)},
 "works":{"plant":Vector2(159,164),"drain":Vector2(529,164)},
 "hills":{"woods":Vector2(159,164),"village":Vector2(529,164)},
 "avenida":{"terminal":Vector2(113,164),"cinema":Vector2(344,164),"net":Vector2(575,164)},"central":{"hospital":Vector2(113,164),"police":Vector2(344,164),"tower":Vector2(575,164)},"rosario":{"church":Vector2(159,164),"cemetery":Vector2(529,164)},"bridge":{"old":Vector2(159,164),"bank":Vector2(529,164)},
 "bayan":{"botika":Vector2(118,160),"municipio":Vector2(344,159),"kapehan":Vector2(570,160)},
 "palengke":{"fish":Vector2(104,164),"fruit":Vector2(264,164),"books":Vector2(420,164),"bakery":Vector2(580,164),"rice":Vector2(263,313),"flowers":Vector2(489,313)},
 "campus":{"gate":Vector2(344,163)}
}
# Display name, furniture set, local resident, conversation.
const ROOMS := {

 "101":["Tanggapan","office","Gng. Cruz","Sa kaliwa ang hagdan pababa. Sa kanan ang paakyat. Nakapaskil sa pinto ang numero ng bawat silid."],
 "102":["Klinika","clinic","Nars Paz","Kung napagod ka sa lakad, maupo ka muna. May malinis na tubig sa dispenser."],
 "103":["Gabay at payo","lounge","Sir Joel","Dito kami nakikinig sa mga gustong magkuwento, kahit pagkatapos ng klase."],
 "104":["Silid ng guro","office","Ma’am Liza","Nasa ikalawang palapag ang mga aklat na ipapahiram sa mga bata."],
 "105":["Kantina","cafe","Ate Luz","Sa palengke galing ang mga prutas namin. Maaga pa lang, ubos na ang mangga."],
 "201":["Aklatan","books","Gng. Belen","May naghihintay na mga mambabasa para sa bagong mga aklat."],
 "202":["Filipino","class","G. Abad","Pakinggan mo ang mga kuwento sa bayan. Doon nagsisimula ang mga alamat."],
 "203":["Kasaysayan","history","Ma’am Cora","Magkaiba ang paaralang ito at ang luma sa litrato. Dati, ilog ang naghihiwalay sa kanila."],
 "204":["Matematika","class","Sir Noel","Kinukuwenta ng klase ang pamasahe mula sa kanto hanggang dito."],
 "205":["Silid-basahan","books","Ate Maris","Pinakagusto ko ang upuan sa tabi ng bintana. Tanaw mo ang buong plaza."],
 "301":["Agham","lab","Dr. Silva","Bawat bote ay may etiketa. Mga sampol ng tubig sa ilog ang mga iyan."],
 "302":["Kompyuter","pc","Sir Jun","Inaayos namin ang lumang talaan ng paaralan. Mahirap basahin ang mga pahinang nabasa."],
 "303":["Sining","art","Ma’am Ina","Iginuhit ng mga bata ang palengke. Pansinin mo ang mga kulay ng tolda."],
 "304":["Musika","music","Kuya Ben","Kapag may ensayo ang banda, naririnig kami hanggang sa kanto."],
 "305":["Halamanan","plants","Ma’am Flor","Mga punla ng kalamansi ang nasa bintana. Ililipat namin sa plaza pagdating ng ulan."],
 "401":["Pagluluto","kitchen","Chef Mila","May paligsahan ng kakanin bukas. Sinusubukan namin ang resipe ng suman ni Lola."],
 "402":["Pagkukumpuni","tools","Mang Enteng","Ako ang nag-aayos ng mga sirang upuan. Matibay pa ang mga kahoy nito."],
 "403":["Pananahi","fabric","Tita Cely","Kami ang nagtahi ng mga banderitas sa tapat ng munisipyo."],
 "404":["Negosyo","office","Sir Omar","Sa mga tindera ng palengke natuto ang klase kung paano magpresyo."],
 "405":["Palakasan","sport","Coach Ed","Dito nakatago ang mga bola ng koponan. May laro sa court tuwing umaga."],
 "501":["Pahayagan","pc","Pat","May balita tungkol sa huling biyahe. Hinihintay pa natin ang pahayag ng drayber."],
 "502":["Mga tala","archive","Gng. Reyes","Nakaayos ayon sa taon ang mga kahon. May mga pahinang nawawala pagkatapos ng baha."],
 "503":["Samahan","lounge","Ari","Dito pinagpaplanuhan ang pista sa plaza. Kasama sa programa ang mga tindera at drayber."],
 "504":["Pagmamasid","stars","Sir Luis","Kapag maaliwalas, kitang-kita dito ang mga bituin sa ibabaw ng bayan."],
 "505":["Radyo Isidro","radio","DJ Amihan","Dito ang himpilan ng Radyo Isidro. Kagagaling lang namin sa ere."],
 "municipio":["Munisipyo","civic","Aling Pilar","Nakatago rito ang mga tala ng bayan. Ang usapin sa court ay kay Dado sa barangay."],
 "botika":["Botika","pharmacy","Ate Tess","Nasa silid 102 ang klinika sa bagong paaralan. Dito nila kinukuha ang mga gamit nila."],
 "kapehan":["Kapehan","cafe","Mang Kiko","Bagong timpla ito. Mainit pa, sakto sa biyahe."],
 "terminal":["Terminal ng jeep","lounge","Mang Ely","Ang plaka ng huling jeep ay nasa likod ng tiket."],"cinema":["Sine Ligaya","history","Luz","Bago ang pelikula, may kuha kami ng paglikas."],"net":["Internet café","pc","Kit","Naisalba ko ang hard drive ng sinehan."],"hospital":["Ospital","clinic","Nars Lina","May batang nagising dito na walang pangalan sa talaan."],"police":["Presinto","office","Sgt. Ramos","Sinong nagpalit ng oras sa blotter?"],"tower":["Gusaling abandonado","tools","Mang Pilo","Sa ikatlong bintana tumutulo ang ulan kahit tag-araw."],"church":["Simbahan","music","Aling Paz","Dalawang beses naming pinatunog ang kampana noong baha."],"cemetery":["Sementeryo","plants","Ka Berto","Hindi puntod ang hanap mo. Ang pader ang basahin mo."],"old":["Lumang paaralan","class","Lolo Ben","Ang silid sa ilalim ang unang tinamaan ng baha."],"bank":["Silong ng tulay","tools","Teban","Sa ilalim ng tulay naiwan ang dyip."],
 "wing_terminal":["Garahe","tools","Mang Ely",""],
 "wing_cinema":["Silid ng proyektor","pc","Luz",""],
 "wing_net":["Silid ng server","lab","Kit",""],
 "wing_hospital":["Botika ng ospital","office","Nars Lina",""],
 "wing_police":["Mga tala","archive","Sgt. Ramos",""],
 "wing_tower":["Pagawaan","tools","Mang Pilo",""],
 "wing_church":["Koro","music","Aling Paz",""],
 "wing_cemetery":["Hardin","plants","Ka Berto",""],
 "wing_old":["Tore ng kampana","stars","Lolo Ben",""],
 "subdi":["Subdivision ng Acacia","lounge","Aling Linda","May liham pa rin sa bawat bakanteng bahay. Walang gustong magbukas."],
 "mansion":["Mansiyon ng mga Vergara","history","Mang Pio","Huwag mong itatapon ang mga lumang susi. May silbi pa ang mga iyan."],
 "pier":["Daungan ng Isda","tools","Ate Belen","Dalawang beses tumutunog ang busina kapag may bangkang nawawala."],
 "warehouse":["Bodega ng Asukal","archive","Tomas","Kapag basa ang sahig, lumilitaw ang mga bakas ng paa."],
 "mall":["Liwasan Mall","fabric","Nina","May patahian at gupitan dito. Puwede ka ring magpalit ng damit."],
 "motel":["Pahingahan sa Kanto","lounge","Ben","May naiwan na talaan sa ilalim ng kampanilya."],
 "plant":["Pabrika ng Tela","tools","Mang Pilo","Tumigil ang makina noong baha. Pero tuwing gabi, naririnig ko pa rin."],
 "drain":["Lagusan sa Ilalim","lab","Rosa","May marka sa pader para sa bawat pagtaas ng tubig."],
 "woods":["Gubat ng Balete","plants","Ka Berto","Dito, kapag may tumawag sa iyo, huwag ka munang lilingon."],
 "village":["Barrio Maligaya","cafe","Aling Paz","Iniluto ko na ang hapunan. Lagi kaming may isang ekstrang plato."],
 "wing_bank":["Bantayan","radio","Teban",""],
 "busport":["Terminal ng Probinsiya","cafe","Mang Selo","Tuwing huling biyahe, may basang barya sa upuan. Minsan sinuklian ko. Kamay ng bata ang kumuha."],
 "depot":["Lumang Estasyon","tools","Lina","Wala nang tren pagkatapos ng hatinggabi. Pero ala-una, bumubukas ang pinto para sa mga pangalan sa tiket."],
 "hotel90":["Hotel Marilag","office","Ate Cora","Salamin ang nakasabit sa halip na pinto. Kapag tumalikod ka, mababasa mo ang numero sa likod ng susi."],
 "convent":["Kumbento ng Santa Ines","archive","Padre Ambo","Ako ang nagbantay sa mga bata. Dalawang maikli at isang mahaba ang hudyat ng bangka. Bakit walang bumalik?"],
 "island":["Pulo ng Lambat","plants","Belen","Anim ang sagwan. Lima ang sapatos sa bangka. May isang batang bumalik para tulungan ang bunso."],
 "orphan":["Tahanan ng Pag-asa","books","Tiya Salve","Pinalitan ko ang mga apelyido nila para walang makasunod. Ang tunay na talaan, nasa ilalim ng pulang kama."],
 "center7":["Sentro ng Tawag • 7F","lab","Nica","Kapatid ko ang tumawag. Bata pa rin ang boses niya, pero kuwarenta na ako. Pakinggan mo ang kaliwang linya."],
 "fair":["Perya ng Liwanag","sport","Mang Pilo","Tatlong ilaw lang ang gumagana. Dati, sinisindihan ni Noel ang pula, asul, saka dilaw para sa bunso."],
 "garage90":["Paradahan sa Ilalim","tools","Oca","Sa ikalawang palapag sa ilalim ng lupa, paikot-ikot ang ambulansya. Sa guhit ng lumang daan ito sumusunod."],
 "jail90":["Piitan ng Barangay","archive","Noel","Hindi kami ang nagpapabalik sa iyo. Ikaw ang unang nagbayad. Ibinigay mo ang alaala mo para may makauwi."],
 "rivera":["Bahay Rivera","kitchen","Tiya Salve",""],
 "santos":["Bahay Santos","music","Aling Tess",""],
 "reyes":["Bahay Reyes","fabric","Mang Isko",""],
 "floor3a":["Luntian 3F","archive","Tess",""],
 "floor4a":["Luntian 4F","tools","Omar",""],
 "floor5a":["Luntian 5F","pc","Mang Pilo",""],
 "civil":["Rehistrong Sibil","department","Alma","Dito nakatala ang mga ipinanganak sa San Isidro. Tingnan mo ang apelyido sa likod ng lumang larawan."],
 "treasury":["Ingat-yaman","department","Mang Lando","May butas sa talaan ng mga resibo noong baha. May nagbayad para sa lahat ng sakay ng isang dyip."],
 "permits":["Mga Permit","department","Ate Gina","Dito ang mga permit ng mga puwesto. May nag-renew pa nga ng sa lumang sinehan."],
 "welfare":["Ayuda","department","Lia","Nasa kahon ang mga sulat ng mga pamilya. May mga naghahanap pa rin ng kamag-anak nila."],
 "engineering":["Inhinyeriya","department","Engr. Cruz","Pansinin mo ang lumang guhit ng tulay. May daanan sa ilalim na wala sa bagong mapa."],
 "mayor":["Opisina ng Alkalde","department","Sec. Rosa","Sa lobby mo kausapin si Aling Pilar. Siya ang nag-ingat ng mga lumang rekording ng bayan."],
 "ligaya_2f":["Sine Ligaya · 2F","foyer","",""],
 "ligaya_1":["Sine 1","theater","",""],
 "ligaya_2":["Sine 2","theater","",""],
 "ligaya_3":["Sine 3","theater","",""],
 "ligaya_4":["Sine 4","theater","",""],
 "campo_lane":["Campo Santo","passage","",""],
 "navarro":["Bahay Navarro","radio","Mang Dante",""],
 "flores":["Bahay Flores","fabric","Aling Minda",""],
 "agbay":["Bahay Agbay","keys","Mang Oca",""],
 "lim":["Bahay Lim","film","Aling Cely",""],
 "marin":["Bahay Marin","radio","Mang Selo",""],
 "dizon":["Bahay Dizon","kitchen","Aling Belen",""],
 "ward2":["2F","ward","Nars Mila",""],
 "ward3":["3F","ward","Nars Nena",""],
 "ward4":["4F","ward","Nars Pia",""],
 "patient201":["201","patient","Tomas",""],
 "patient202":["202","patient","Cora",""],
 "patient203":["203","patient","Belen",""],
 "patient204":["204","patient","Ipe",""],
 "patient301":["301","patient","Luning",""],
 "patient302":["302","patient","Dante",""],
 "patient303":["303","patient","Vina",""],
 "patient304":["304","patient","Mando",""],
 "patient401":["401","patient","Berto",""],
 "patient402":["402","patient","Pia",""],
 "patient403":["403","patient","Lito",""],
 "patient404":["404","patient","A. Reyes",""],
 "triage_er":["Emergency","clinic","Nars Rosa",""],
 "doctor_office":["Opisina ng doktor","clinic","Dra. Celia Flores","Kumusta ang pakiramdam mo?"],
 "med_rx":["Botika","medical","",""],
 "med_bill":["Kahera","medical","",""],
 "med_opd":["Klinika","medical","",""],
 "med_lab":["Laboratoryo","medical","",""],
 "med_xray":["X-ray","medical","",""],
 "med_or":["Silid-operahan","medical","",""],
 "med_icu":["Intensive care","medical","",""],
 "med_files":["Lihim na tala","medical","",""],
 "med_morgue":["Morgue","medical","",""],
 "med_supply":["Imbakan","medical","",""],
 "med_power":["Generator","medical","",""],
 "med_roof":["Bubong","medical","",""],
 "med_base":["Silong","medical","",""],
 "wc201":["CR 201","medical","",""],
 "wc202":["CR 202","medical","",""],
 "wc203":["CR 203","medical","",""],
 "wc204":["CR 204","medical","",""],
 "wc301":["CR 301","medical","",""],
 "wc302":["CR 302","medical","",""],
 "wc303":["CR 303","medical","",""],
 "wc304":["CR 304","medical","",""],
 "wc401":["CR 401","medical","",""],
 "wc402":["CR 402","medical","",""],
 "wc403":["CR 403","medical","",""],
 "wc404":["CR 404","medical","",""],
 "precinct":["Silid ng imbestigasyon","office","Sgt. Dizon",""]
}
const UNITS={
 "med_rx":["Botika","Pharmacy",1],
 "med_bill":["Kahera","Billing",1],
 "med_opd":["Klinika","Outpatient clinic",1],
 "med_lab":["Laboratoryo","Laboratory",2],
 "med_xray":["X-ray","X-ray",2],
 "med_or":["Silid-operahan","Operating room",3],
 "med_icu":["Intensive care","Intensive care",3],
 "med_files":["Lihim na tala","Restricted files",4],
 "med_morgue":["Morgue","Morgue",0],
 "med_supply":["Imbakan","Storage",0],
 "med_power":["Generator","Generator",0],
 "med_roof":["Bubong","Rooftop",5],
 "med_base":["Silong","Basement",0]
}
const LEVELS=["med_base","hospital","ward2","ward3","ward4","med_roof"]
static func restroom(id:String) -> bool:
 return id.begins_with("wc") and id in ROOMS
static func hospital_floor(id:String) -> int:
 if id in UNITS:return UNITS[id][2]
 if patient(id) or restroom(id):return int(id.right(3).left(1))
 return maxi(1,LEVELS.find(id))
const SCREENS := ["ligaya_1","ligaya_2","ligaya_3","ligaya_4"]
const FILMS := [
 ["Sa Kabilang Pampang","The Far Bank"],
 ["Huling Tren","Last Train"],
 ["Ilaw sa Laot","The Light Offshore"],
 ["Huling Ikot","One Last Ride"]
]
const DEPARTMENTS := {"civil":Vector2(101,136),"treasury":Vector2(181,136),"permits":Vector2(506,136),"welfare":Vector2(427,136),"engineering":Vector2(586,136),"mayor":Vector2(261,136)}
const DAY_STALLS := ["fish","fruit","rice","flowers"]
const MARKET_SHED_X := 221
const VENDORS := {"fish":"Mang Bert","fruit":"Aling Rosa","books":"Aling Mila","bakery":"Ate Tin","rice":"Mang Domeng","flowers":"Ate Daisy"}
const FLOORS := ["","Serbisyo","Pag-aaral","Agham at sining","Kabuhayan","Komunikasyon"]
const HOSPITAL := ["hospital","ward2","ward3","ward4"]
static func hospital_interior(id:String) -> bool:
 return id in HOSPITAL or id in ["triage_er","doctor_office"] or patient(id) or id in UNITS or restroom(id)
static func patient(id:String) -> bool:
 return id.begins_with("patient") and ROOMS.has(id)
static func ward_door(id:String) -> Vector2:
 return Vector2(148+83*(int(id.right(1))-1),143)
static func look(id:String) -> int:
 return [1,0,5,3,0,2,5,7,4,0,6,5][(int(id.right(3).left(1))-2)*4+int(id.right(1))-1]
static func ward_line(id:String,english:bool) -> String:
 if not patient(id):return "The lift is on the right. Reception is on 1F." if english else "Nasa kanan ang elevator. Sa unang palapag ang resepsiyon."
 var lines=[
  ["Babalik na raw ako sa pantalan sa Lunes.","They say I can go back to the pier on Monday."],
  ["Amoy ko pa rin ang pandesal sa tapat ng bahay.","I can almost smell the bread across from home."],
  ["Galing sa apo ko ang mga bulaklak.","My grandchild brought me the flowers."],
  ["Pakiusap, hinaan mo ang boses mo. Masakit pa ang ulo ko.","Please speak softly. My head still hurts."],
  ["Kanina pa ako nakikinig sa ulan. Maaraw pala.","I keep hearing rain, but the sun is out."],
  ["Narinig mo ba ang radyo sa pasilyo?","Did you hear the radio in the hall?"],
  ["Hinahanap ako ng kapatid ko sa ibaba.","My sister is looking for me downstairs."],
  ["Tuwing madaling-araw, may umaawit sa tabi ng elevator.","Someone sings by the lift before dawn."],
  ["May nag-iwan ng tiket sa unan ko.","Someone left a ticket on my pillow."],
  ["Gising pa ba ang nasa 404?","Is the patient in 404 still awake?"],
  ["May batang dumaan. Dalawa ang pulseras niya.","A child walked past wearing two wristbands."],
  ["Puwede bang iwan mong bukas ang ilaw?","Could you leave the light on?"]]
 return lines[(int(id.right(3).left(1))-2)*4+int(id.right(1))-1][int(english)]

const LUNTIAN := ["tower","wing_tower","floor3a","floor4a","floor5a"]
const DOCTOR_DOOR := Vector2(240,132)
const LOBBY_LIFT := Vector2(555,132)
const LIFT_DOOR := Vector2(491,110)
const LIFT_STOP := LIFT_DOOR + Vector2(0,23)
const LIFT_LANDING := LIFT_DOOR + Vector2(0,44)
# Include the call buttons on the right, as well as both door panels.
const LIFT_ZONE := Rect2(LIFT_DOOR - Vector2(38,0),Vector2(88,55))

static func hall(id: String) -> bool:
 return id in ["floor1","floor2","floor3","floor4","floor5"]

static func school_room(id: String) -> bool:
 return ROOMS.has(id) and id.is_valid_int()

static func extra(id: String) -> bool:
 return DOORS.has(id) or hall(id) or ROOMS.has(id)

static func parent(id: String) -> String:
 if restroom(id):return "patient"+id.right(3)
 if id in UNITS:return "hospital" if id in LEVELS else LEVELS[hospital_floor(id)]
 if id=="triage_er":return "central"
 if id=="precinct":return "police"
 if id=="doctor_office":return "hospital"
 if patient(id):return "ward"+id.right(3).left(1)
 if id in HOSPITAL and id!="hospital":return "hospital"
 if id=="campo_lane":return "rosario"
 if id in SCREENS:return "ligaya_2f"
 if id=="ligaya_2f":return "cinema"
 if id in DEPARTMENTS:return "municipio"
 if id in ["rivera","santos","reyes","navarro","dizon","flores","marin","agbay","lim"]:return "apartment_map"
 if id in ["floor3a","floor4a","floor5a"]:return "tower"
 if id.begins_with("wing_"):return id.substr(5)
 if school_room(id): return "floor"+id.left(1)
 if hall(id): return "campus"
 if PORTS.has(id):return PORTS[id]
 if SUBURB.has(id): return SUBURB[id]
 if SITES.has(id): return SITES[id]
 if ROOMS.has(id): return "bayan"
 return id

static func district(id: String) -> String:
 if hospital_interior(id):return "central"
 if id in SCREENS:return "avenida"
 return parent(parent(id))

static func fee(origin: String, dest: String) -> int:
 if not STOPS.has(origin) or not STOPS.has(dest) or origin==dest: return 0
 return 5+5*absi(ROUTE.find(origin)-ROUTE.find(dest))

static func floor_door(number: int) -> Vector2:
 return Vector2(170+87*(number-1),162)
