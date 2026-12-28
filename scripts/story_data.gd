extends RefCounted
## Chapter 01: mystery, evidence and a resolved promise; no combat required.
const OPENING := [["DI-KILALANG NUMERO","Pumunta sa Barangay Hall at kausapin si Dado tungkol sa itim na sobre. Sa iyo lang ang mensaheng ito."],["IKAW","Sino ’to? Paano niya nakuha ang number ko?"]]
const ORIGINS := {
 "Raketero": {
  "room":"apartment", "home":"Apartment sa paupahan", "name":"Dan", "door":Vector2(340,147),
  "note":"Renta ₱3,500 sa loob ng 3 araw",
  "ending":"Kulang pa rin sa renta, pero may isang pangakong natupad ngayong gabi.",
  "intro":[
   ["IKAW","₱120 ang natitira. Tatlong araw na lang bago ang rentang ₱3,500. Sa tabi ng kape, binuksan mo ang notebook para maghanap ng raket."],
   ["IKAW","May tatlong hindi nasagot na tawag ang may-ari ng apartment. Isang raket lang sana ngayong gabi."],
   ["IKAW","Isinubok mo ang DIY vacuum. Gumagana pa. Kinuha mo ang flashlight at isinara ang notebook."],
  ],
  "opening":OPENING,
 },
 "Albularyo": {
  "room":"albularyo_home", "home":"Bahay ni Lola", "name":"Sela", "door":Vector2(103,147),
  "note":"Alamin kung kanino naghihintay ang babae sa court.",
  "ending":"Pag-uwi mo, ibinalik mo ang kuwaderno sa dating puwesto. May panibagong kuwento sa huling pahina.",
  "intro":[
   ["SA BAHAY NI LOLA","Namana mo ang mesa ng lola mo at ang kuwaderno niyang puno ng pangalan. Lagi niyang inuuna ang tanong na ‘Sino ang hinihintay mo?’"],
   ["KAPITBAHAY • SA PINTO","‘Ate, may babaeng umiiyak sa court tuwing namamatay ang ilaw. Pati mga bata ayaw nang dumaan doon.’"],
   ["IKAW","Kinuha mo ang kuwaderno at inilagay sa bulsa ang kandila. Baka may pangalan sa mga pahina na makakatulong sa iyo."],
  ],
  "opening":OPENING,
 },
 "Drayber": {
  "room":"driver_home", "home":"Bahay na may garahe", "name":"Lito", "door":Vector2(559,328),
  "note":"Ibalik ang tiwala ng mga pasaherong umiiwas sa court.",
  "ending":"Bukas, may dahilan ka nang dumaan ulit sa court. May ilaw na at may ligtas na babaan.",
  "intro":[
   ["SA GARAHE","Kakatapos lang ng huling pasada. Habang inaayos mo ang gulong, napansin mong walang gustong bumaba sa court nitong mga nakaraang gabi."],
   ["MENSAHE NG DISPATCHER","‘May pasaherong humingi ng sakay kagabi. Paglingon ko, wala na. Sa court daw iyon. Naalala mo ba ang gabi ng baha?’"],
   ["IKAW","Ginamit ninyong mga drayber ang court na babaan noong baha. Kung may naiwang naghihintay, gusto mong malaman kung sino."],
  ],
  "opening":OPENING,
 },
 "Maya": {
  "room":"maya_home", "home":"Bahay ng pamilya ni Maya", "name":"Maya", "door":Vector2(572,147),
  "note":"Tingnan ang report bilang barangay volunteer.",
  "ending":"Itinala mo sa log ang labindalawang nakauwi. Nag-iwan ka ng puwang para sa mga pangalang kulang.",
  "intro":[
   ["MAYA • SA BAHAY","Nagtatabi ka ng mga kumot at tubig para sa susunod na barangay duty. Sa lumang volunteer file, may pahinang hindi mo pa naipasa."],
   ["TAWAG NI TANOD DADO","‘May report sa court. May babae raw na nagtatanong kung nakauwi lahat. Naisip ko baka may kinalaman iyon sa evacuation.’"],
   ["MAYA","Kinuha mo ang ID at folder. Baka may saksi pang gising."],
  ],
  "opening":OPENING,
 },
 "Nico": {
  "room":"nico_home", "home":"Bahay ni Nico sa eskinita", "name":"Nico", "door":Vector2(161,350),
  "note":"Alamin kung sino ang naghihintay sa address ng lumang court.",
  "ending":"Wala ka nang delivery na ihahabol ngayong gabi. Sa wakas, may mensaheng nakarating din.",
  "intro":[
   ["NICO • SA BAHAY","May ibinalik sa iyong pakete. “Sa court” lang ang address. Walang pangalan ng tatanggap."],
   ["DISPATCHER • VOICE MESSAGE","‘Huwag mong iwan sa gate. May babae raw na lumalapit sa mga rider doon, pero nawawala bago ka makapag-abot.’"],
   ["NICO","Walang contact number sa pakete. Saka biglang umilaw ang cellphone mo."],
  ],
  "opening":OPENING,
 },
}
enum Step { HALL, ENVELOPE, STORE, FIRST, PAPER, EDDIE, BOY, SEARCH, ELENA, PHOTO, REPORT, PAY, DONE }
# Checklist action, location and destination for each playable step.
const TASKS := [
 ["Dado","Barangay Hall","hall"],
 ["Itim na sobre","Board sa hall","hall"],
 ["Aling Nena","Tindahan","store"],
 ["Sundan ang bola","Gitna ng court","court"],
 ["Basang papel","Gitna ng court","court"],
 ["Mang Eddie","Hardware","hardware"],
 ["Mang Boy","Junk shop","junk"],
 ["Hanapin ang talaan","Junk shop","junk"],
 ["Elena Reyes","Bangko sa court","court"],
 ["Naiwang litrato","Bangko sa court","court"],
 ["Ulat kay Dado","Barangay Hall","hall"],
 ["Kunin ang ₱500","Board sa hall","hall"]
]
const OBJECTIVES := [
 "Pumunta sa Barangay Hall sa kanto. Kausapin si Dado.",
 "Basahin ang itim na sobre sa kanan ni Dado at tanggapin ang misyon.",
 "Kausapin si Aling Nena sa tindahan sa kaliwa ng hall.",
 "Pumunta sa court sa tabi ng ilog. Sa gabi, lapitan ang bola sa gitna.",
 "Pulutin ang basang papel sa gitna ng court.",
 "Dalhin ang ID at listahan kay Mang Eddie sa hardware sa kanan ng hall.",
 "Kausapin si Mang Boy sa junk shop sa tabi ng jeep.",
 "Sa junk shop, hanapin ang resibo, litrato at susi bago buksan ang folder.",
 "Dalhin ang sulat kay Elena sa kaliwang bangko ng court sa gabi.",
 "Kunin ang litrato sa kaliwang bangko ng court.",
 "Itanong kay Dado ang tungkol sa paaralan. Bumalik sa Barangay Hall.",
 "Kunin ang bayad sa ikalawang sobre sa board ng Barangay Hall.",
 "Napayapa na si Elena. Nasa kuwaderno ang lihim na litrato."
]
const CLUES := [
 "ID ni Elena Reyes  ·  “Siguraduhing walang maiiwan.”",
 "Basang talaan  ·  12 pangalan sa pahina 1 ng 2.",
 "Salaysay ni Eddie  ·  May utos na sirain ang mga talaan.",
 "Sulat ng mga bata  ·  Ligtas ang unang grupo ng 12."
]
# A question changes only the witness testimony, never the case state.
const RUMOR_OTHER := [
  ["Jepoy","May bumibilang. Ang hina, parang pinapatulog ’yung bata.",""],
  ["Bogs","Ano ’yon, binilang niya ’yung mga naglaro?",""],
  ["Jepoy","Anim lang sila, di ba? Bakit hanggang dose ang bilang niya?",""]
]
const SCENES := {
 "rumor":[
  ["Bogs","Pre, anim lang daw silang naglaro kagabi. Pero pito ang anino sa court.",""],
  ["Jepoy","Baka si Jordan ’yon.",""],
  ["Bogs","Naka-bestida, pre!",""],
  ["Jepoy","Pre… uwi na tayo.","flicker"],
  ["Jepoy","Doon sa bangko sa kaliwa. Nandoon pa ’yung tuwalya ko.",""],
  ["Bogs","Akala ko ba umuwi ka na bago pa dumilim?",""],
  ["Jepoy","Bumalik ako. May nakaupo sa bangko, kaya hindi ko na kinuha.",""],
  ["Bogs","Teka. Kaya pala tinanong ako ni Aling Nena kung kumpleto tayong nakauwi.",""],
  ["Jepoy","Pati ikaw? Pinatawag pa nga niya ako sa nanay ko.",""],
  ["Bogs","Sabi ko nga, “Opo, kaming anim.” Alam mo kung anong sagot niya?",""],
  ["Bogs","“Eh ’yung iba?”",""]
 ],
 "dado":[
  ["Dado","O, ikaw pala. Kanina pa may naghahanap sa ’yo.",""],
  ["you","Sino po?",""],
  ["Dado","Wala akong nakitang pumasok. Paglingon ko, may itim na sobre na sa board sa kanan.",""],
  ["you","Paano n’yo alam na para sa akin?",""],
  ["Dado","Basahin mo ang pangalan.",""]
 ],
 "accept":[
  ["you","Kuya Dado, legit ba ’to? May bayad talaga?",""],
  ["Dado","Mas maayos pa ngang magbayad ’yan kaysa sa barangay.",""],
  ["you","Sino nga po?",""],
  ["Dado","…Mag-ingat ka na lang.","flicker"],
  ["phone","Magsimula ka sa babaeng nagtitinda sa kanto. Nasa kanya ang isang gamit ng yumao.","sms"]
 ],
 "nena":[
  ["Aling Nena","Anak, bakit gabi ka na naman gumagala?",""],
  ["you","May itatanong po ako tungkol sa babaeng nagpapakita sa court.",""],
  ["Aling Nena","Si Elena… Kasama ko siya sa evacuation center noong malaking baha.",""],
  ["Aling Nena","Ang dami niyang nailigtas na bata. Pero siya mismo, hindi na nakauwi.",""],
  ["Aling Nena","Gabi-gabi, iisa ang tanong niya. “Nakauwi na ba silang lahat?”",""],
  ["Aling Nena","Iniwan niya ’tong ID sa kaha ko. Basahin mo ang nasa likod.",""],
  ["id","ELENA REYES   /   Barangay Volunteer\nKupas ang litrato. Sa likod, “Siguraduhing walang maiiwan.”","paper"]
 ],
 "count":[
  ["voice","Isa… dalawa… tatlo…",""],
  ["voice","Apat… lima… anim… pito… walo… siyam…",""],
  ["voice","Sampu… labing-isa… labindalawa…",""],
  ["Elena","Nasaan ’yung iba?","appear"]
 ],
 "paper":[
  ["page","May labindalawang pangalan sa basang papel. Sa ibaba, may nakatatak na “PAHINA 1 NG 2”.","paper"],
  ["you","May isa pa palang listahan. Baka alam ni Mang Eddie kung sino ang huling nag-ayos ng ilaw dito.",""]
 ],
 "eddie":[
  ["Mang Eddie","Kilala ko ’yung nasa ID. Kami ni Elena ang nagkabit ng mga ilaw sa evacuation center.",""],
  ["you","Bakit laging namamatay ang ilaw sa court?",""],
  ["Mang Eddie","Baterya lang ’yan. Papalitan ko. Hindi lahat ng sira rito, multo ang may gawa.",""],
  ["you","Paano naman po ’tong listahan?",""],
  ["Mang Eddie","Sandali… Akala ko sinunog na nila lahat ng kopya nito.",""],
  ["you","Sinunog? Sino po?",""],
  ["Mang Eddie","Puntahan mo si Mang Boy. Sa junk shop niya dinala ang mga papeles mula sa hall.",""],
  ["file","May nag-utos na sirain ang mga dokumento. Hindi binanggit ni Mang Eddie kung sino.","paper"]
 ],
 "boy":[
  ["Mang Boy","Matagal na nilang pinapaitapon sa akin ’yang mga papeles. Pero hindi ko itinapon.",""],
  ["you","Bakit po?",""],
  ["Mang Boy","Mga pangalan ng tao ’yan, hindi basta kalakal.",""],
  ["Mang Boy","Nasa nakataling folder ang talaan. Hanapin muna ang resibo, litrato at susi. Suriin mo ’yung mga kumikislap.",""]
 ],
 "cabinet":[
  ["receipt","Resibo mula sa barangay hall. “Kahon 12 • Mga talaan ng paglikas.” May pirma pero binura ang pangalan.","paper"]
 ],
 "carton":[
  ["school","Nasa ilalim ng karton ang larawan ng lumang paaralan. Sa hagdan, nakaukit ang petsa ng baha.","paper"]
 ],
 "table":[
  ["key","Sa siwang ng sirang mesa, may susi. May nakatatak na 12 sa tansong hawakan.","key"]
 ],
 "folder":[
  ["file","Bumukas ang kandado. Nasa loob ang talaan ng unang grupo at isang sulat-kamay ng mga bata.","key"],
  ["letter","“Mahal naming Ate Elena, salamat po sa pagliligtas sa amin. Nakauwi na po kaming lahat.”","paper"],
  ["file","Labindalawa ang pangalan. Labindalawa ang pirmang sumundo. Pero wala rito ang pangalawang pahina.",""],
  ["phone","Eddie ’to. Napalitan ko na ang baterya. Bukas na ang ilaw sa court.","eddie"]
 ],
 "meeting":[
  ["Elena","Labindalawa sila… Ipinangako ko sa mga magulang nila na walang maiiwan.",""],
  ["you","Elena, may dala ako para sa iyo.",""]
 ],
 "gentle":[
  ["you","Ana, Jun, Mico, Tess, Ruel, Isa…",""],
  ["you","…Paolo, Liza, Tonio, Beth, Carlo at May. Sinundo silang lahat. Ligtas na sila.",""],
  ["Elena","Kabisado ko pa ang mga boses nila. Salamat sa pagbanggit ng pangalan ng bawat isa.",""]
 ],
 "evidence":[
  ["you","Ito ang ID mo, ang talaan at ang sulat nila. Tingnan mo, may pirma ng sumundo sa bawat bata.",""],
  ["Elena","Sulat-kamay ni May ’to. Ganyan siya magsulat ng “M”… ang laki-laki.",""]
 ],
 "twist":[
  ["Elena","Salamat… Akala ko habang-buhay ko na silang hihintayin.",""],
  ["Elena","Sandali… Kung nakauwi na silang lahat…",""],
  ["Elena","Sino ’yung mga batang naririnig kong umiiyak sa ilalim ng paaralan?",""]
 ],
 "photo":[
  ["secret","Naiwan sa bangko ang litrato ng paaralan. Sa likod, nakasulat sa pulang tinta…","paper"],
  ["secret","HINDI KAMI KASAMA SA LISTAHAN.",""]
 ],
 "report":[
  ["Dado","O, kumusta? Wala na ba ’yung babae?",""],
  ["you","Opo. Pero may itatanong sana ako tungkol sa lumang paaralan.",""],
  ["Dado","…Saan mo narinig ’yan?",""],
  ["you","May sinabi po si Elena tungkol sa mga batang nasa ilalim—",""],
  ["Dado","Tama na.",""],
  ["Dado","May bago kang sobre sa board.",""]
 ],
 "paid":[
  ["you","Kakabalik ko lang. Paano niya nalaman na tapos na ako?",""],
  ["Dado","Hindi ko rin alam.",""]
 ],
 "jeep":[
  ["you","Walang tao sa loob. Sino’ng bumusina?",""],
  ["phone","Magpahinga ka muna. Bukas ng gabi, may huling biyahe kang kailangang abutan.","sms"]
 ]
}
