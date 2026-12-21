extends RefCounted

# Prefix length of the physical exhibits at each case boundary.
const CUTS = [0,2,4,5,7,8,9,10,11,13,14]
const ORDER = ["bell","book","hut","cradle","piano","glass","vanity","ledger","clock","pew","pillow","horse","globe","altar"]
const ROOMS = ["uwakan","uwakan","eresa","eresa_nursery","eresa_hall","eresa_hall","eresa_suite","eresa_library","eresa_hall","eresa_chapel","eresa_suite","eresa_nursery","eresa_library","eresa_chapel"]
const SITES = [
	"Uwakan · Kampana sa kaliwang kubo|Uwakan · Bell at the left hut",
	"Uwakan · Talaan sa kanang kubo|Uwakan · Register at the right hut",
	"Hasyenda · Kubo sa kaliwa ng mansiyon|Estate · Hut left of the manor",
	"2F · Duyan sa ikalawang pinto|2F · Cradle behind door two",
	"1F · Piyano sa kaliwa|1F · Piano on the left",
	"1F · Salamin sa kanan|1F · Hall mirror on the right",
	"2F · Tokador sa unang pinto|2F · Dressing table behind door one",
	"2F · Aklat ng utang sa ikatlong pinto|2F · Debt ledger behind door three",
	"1F · Orasan sa tabi ng salamin|1F · Clock beside the mirror",
	"2F · Kaliwang upuan sa ikaapat na pinto|2F · Left pew behind door four",
	"2F · Unan ni Isabel sa unang pinto|2F · Isabel’s pillow behind door one",
	"2F · Kabayong kahoy sa ikalawang pinto|2F · Rocking horse behind door two",
	"2F · Globo sa ikatlong pinto|2F · Globe behind door three",
	"2F · Altar sa ikaapat na pinto|2F · Altar behind door four"
]
const TITLES = [
	"Ang Ikawalong Panauhin|The Eighth Guest",
	"Ang Bughaw na Laso|The Blue Ribbon",
	"Ang Piyanong Walang Tumutugtog|The Piano That Plays Alone",
	"Ang Batang Nasa Salamin|The Child in the Mirror",
	"Ang Lihim ng Katiwala|The Caretaker’s Secret",
	"Ang Silid sa Ilalim ng Hagdan|The Room Under the Stairs",
	"Ang Pitong Libingan|Seven Graves",
	"Ang Kasalanan ni Isabel|Isabel’s Sin",
	"Ang Huling Katok ni Luz|Luz’s Last Knock",
	"Ang Sumpa ng Hasyenda Eresa|The Curse of the Eresa Estate"
]
# Question, controls, solution and inspectable material. Audio clues have a visual equivalent.
const LOCKS = [
	["Paano pinauuwi ni Isabel ang batang kulang sa mesa?|Ring Isabel’s call for the missing child.",
	["Maikli|Short","Mahaba|Long"],[0,0,1],"Sa tanso ng kampana, dalawang tuldok at isang guhit.  •  •  ━|Two dots and a dash on the brass bell.  •  •  ━"],
	["Aling bakas ang susundan mo? Ano ang itatali sa duyan?|Whose tracks do you follow? What belongs on the cradle?",
	["Sapatos|Shoes","Paa|Bare feet","Bughaw na laso|Blue ribbon","Itim na tali|Black cord"],[1,2],"Pitong pares ng sapatos sa kubo. May putik sa asul na sinulid na nakasabit sa duyan.|Seven pairs of shoes left behind. Mud on a strand of blue thread at the cradle."],
	["Saluhin ang huling dalawang nota ng awit ni Luz.|Echo the final two notes of Luz’s song.",
	["Do","Re","Mi","Fa","Sol","La","Si"],[2,1],"Do    ·    Mi    ·    Re          Do    ·    Mi    ·    Re"],
	["Isulat ang totoong pangalan mula sa salamin.|Recover the name from the looking glass.",
	["Z","L","U","S"],[1,2,0],"Z    U    L      ·      Magsimula sa kanan.|Z    U    L      ·      Start at the right."],
	["Ayusin ang mga resibo mula sa pinakauna.|Sort the receipts from earliest to latest.",
	["Libing|Burial","Kandado|Lock","Sundo|Pickup"],[2,1,0],"Sundo  17:10     ·     Libing  21:00     ·     Kandado  20:00.  Kita ang orihinal na oras sa ilalim ng tinta.|Pickup  17:10     ·     Burial  21:00     ·     Lock  20:00.  The original times show through the ink."],
	["Anong baitang ang aalisin para mabuksan ang silid?|Which stair conceals the room?",
	["IV","VI","VIII","XII"],[2],"Sa bawat oras na tinunog, may isang kalmot sa kahoy. Tumigil ang orasan nang alas-otso.|One scratch in the wood for every stroke of the clock. It stopped at eight."],
	["Piliin ang dalawang nawawalang inisyal sa tamang ayos.|Fill the two missing initials in order.",
	["M","P","R","C","L"],[3,1],"Lapida     A C I M P R S         ·         Ukit     A _ I M _ R S|Graves     A C I M P R S         ·         Pew     A _ I M _ R S"],
	["Sino ang nagsara ng kapilya? Ano ang sinubukan niyang burahin?|Who locked the chapel? What did she try to erase?",
	["Tomas","Isabel","Petsa|Date","Pangalan ni Luz|Luz’s name"],[1,3],"“Anak, pinatungan ko ng tinta ang pangalan mo. Nasa bulsa ko pa ang susi.”|“My child, I covered your name in ink. The key is still in my pocket.”"],
	["Paikutin ang globo. Paglabas ng susi, sundan ang mga ilaw.|Turn the globe. When the key falls, follow the lights.",
	["Hilaga|North","Silangan|East","Kanluran|West","Timog|South"],[2,1,2],"Sa paanan ng globo    ·    LUBOG   /   SIKAT   /   LUBOG|At the base of the globe    ·    SUNSET   /   SUNRISE   /   SUNSET"],
	["Buksan ang rehas. Tawagin ang bata. Ihayag kung sino ang may pananagutan.|Unlock the gate. Call the child. Name the person who signed.",
	["Isabel","Maniningil|Collector","Luz","Susi|Key"],[3,2,0],"Nasa iyo ang susi ni Tomas at laso ni Luz. Anino ni Isabel ang lagda sa ilalim ng altar.|You have Tomas’s key and Luz’s ribbon. Isabel’s shadow signed the contract under the altar."]
]
# Fragments recovered as each lock opens. These are written evidence, not spoken lines.
const NOTES = [
	"May puwang sa talaan sa pagitan ng hapunan at ng libing. Sa papel, may bilog na mantsa ng maliit na baso.|Between supper and the burial is an empty line. A child’s drinking glass left a ring on the page.",
	"Ang tahi sa laso ay kapareho ng monogram sa panyong nasa bulsa ng damit ni Isabel. May tatlong nota sa laylayan.|The stitching matches the monogram on Isabel’s handkerchief. Three notes are sewn into its hem.",
	"Sa loob ng piyano, may silindrong kinakalawang. Tinakpan mo ito. Nagpatuloy ang awit sa salamin sa kabila ng bulwagan.|Inside the piano is a rusting cylinder. You cover it. The song continues in the mirror across the hall.",
	"Sa likod ng salamin, magkapatong ang dalawang lagda. Gumagalaw pa rin ang isa kahit ibinaba mo na ang pluma.|Two signatures overlap on the back of the mirror. One keeps writing after you put the pen down.",
	"17:10   Pitong sakay sa bangka.    20:00   Nakasara na ang kapilya.    21:00   Pitong bangkay. Walang pamasahe si Luz.|17:10   Seven aboard the boat.    20:00   Chapel locked.    21:00   Seven dead. No fare recorded for Luz.",
	"Sa ilalim ng ikawalong baitang, sumilip ka sa silid ng katiwala. Nakasabit ang kasunduan. “Sa paglubog ng araw, babawiin ang pitong buhay. Isang pangalan ang kabayaran sa bagong buhay.”|Through the eighth stair you peer into the caretaker’s room. The contract hangs there. “At sunset, seven lives shall be reclaimed. One name shall buy a new life.”",
	"Alma, Celso, Ines, Mario, Pilar, Ramon, Selya. Lahat sila’y nakarating sa pampang. Nang lumubog ang araw, sabay silang nawalan ng hininga.|Alma, Celso, Ines, Mario, Pilar, Ramon, Selya. They all made it to shore. At sundown, all seven stopped breathing.",
	"Sa likod ng sulat, pahabol ni Tomas. “Isabel, hindi na tayo ang kumakatok. Ikinulong mo ang anak mo kasama ang naniningil.”|Tomas added a line on the back. “Isabel, that isn’t us knocking anymore. You locked your daughter in with the collector.”",
	"Sa susi, may nakasulat. “Maibabalik ang anino sa lumagda. Sabihin ang pangalan niya sa harap ng altar.”|The key is engraved. “A shadow may return to its owner. Name the signer before the altar.”",
	"Nakabuka ang huling pahina. Sa halip na resibo, may guhit ng mag-inang naglalakad pauwi.|The last page lies open. Where a receipt should be, a child has drawn a mother and daughter walking home."
]
const FATES = [
	"Ang ikawalong pangalan|The eighth name",
	"Ang huling bantay|The last watch",
	"Dalawang anino|Two shadows"
]
const CHOICES = [
	"Ilathala ang talaan   ·   +10 reputasyon|Publish the register   ·   +10 reputation",
	"Sunugin ang kasunduan   ·   +₱1,200|Burn the contract   ·   +₱1,200",
	"Ibalik ang anino kay Isabel   ·   Payapang mansiyon|Return Isabel’s shadow   ·   Quiet manor"
]
const RESULTS = [
	"Kasama na si Luz sa walong pangalang binabasa sa plaza. Sa mansiyon, naririnig pa ang kanilang mga yapak.|All eight names are read aloud at the plaza. Their footsteps still echo through the manor.",
	"Isinuko ni Tomas ang natitirang sahod ng katiwala. Si Isabel ang magbabantay sa kapilya. Mas bihira na ang mga pagpaparamdam.|Tomas returns his last wages. Isabel stands watch over the chapel. Hauntings grow less frequent.",
	"Nang tumunog ang kampana, magkahawak-kamay na lumabas ang mag-ina. Tumigil ang mga pagpaparamdam sa loob ng mansiyon.|At the sound of the bell, mother and child walk out hand in hand. The rooms of the manor fall silent."
]
const LINES = {
	"deed": ["Tomas","Sa mga papel na inanod mula sa Silangan, may kasulatan ng Hasyenda Eresa. Hawakan mo sa tapat ng ilaw.","Among the papers washed out of Silangan is the deed to the Eresa estate. Hold it up to the light."],
	"start": ["Isabel","Nasa iyo ang kasulatan. Isang pangalan ang binura ko sa likod. Anak ko siya.","You have the deed. I erased one name from the back. It belonged to my daughter."],
	"bell": ["Luz","Inay, naririnig mo ba? Dalawang maikli, isang mahaba. Ganyan mo ako tinatawag pauwi.","Mama, can you hear me? Two short rings, one long. That's how you used to call me home."],
	"book": ["Tomas","Pito ang inilibing namin. Walo ang plato sa mesa. May kanin pa sa pinakamaliit.","We buried seven. There were eight plates on the table. The smallest still had rice on it."],
	"hut": ["Tomas","Binasag ko ang bintana ng kubo. Pitong pares ng sapatos ang naiwan. May batang tumakbong nakayapak.","I broke the hut window. Seven pairs of shoes lay inside. A child ran out barefoot."],
	"cradle": ["Luz","Sa akin ang asul na laso. Tahi ni Inay ang pangalan ko sa likod. Basahin mo.","That blue ribbon is mine. Mama stitched my name on the back. Read it."],
	"piano": ["Luz","Do, mi, re. Do, mi, re. Kapag naliligaw ako, ulitin mo ang huling dalawang nota.","Do, mi, re. Do, mi, re. When I lose my way, play the last two notes again."],
	"glass": ["Isabel","Pitong mukha ang nakikita ko. Ikaw ang nasa salamin, pero bakit anino ko ang sumusunod sa iyo?","I see seven faces. You're in the mirror. Why is my shadow following you?"],
	"vanity": ["Luz","Baliktad ang sulat ko sa salamin. Basahin mo mula kanan, para malaman mo kung sino ako.","My writing on the mirror is backwards. Read it from the right to see who I am."],
	"ledger": ["Tomas","Bago bumaha, pitong tao ang ipinasundo ni Isabel. Utang niya sa taga-singil ang bawat sakay.","Before the flood, Isabel sent for seven people. For every ride, she owed the collector a debt."],
	"clock": ["Tomas","Huminto ang orasan nang alas otso. Sa ikawalong hakbang, sa ilalim ng hagdan, may narinig akong kalmot.","The clock stopped at eight. Under the eighth stair I heard someone scratching."],
	"pew": ["Isabel","Inukit ko sa upuan ang pitong pangalan sa mga puntod. Hiram lang pala ang buhay na ibinigay sa kanila.","I carved the seven names from the graves into this pew. The lives they were given were only borrowed."],
	"pillow": ["Isabel","Ako ang nagkandado sa kapilya. Akala ko, kapag binura ko ang pangalan mo, hindi ka niya masisingil.","I locked the chapel. I thought if I erased your name, he couldn't collect from you."],
	"horse": ["Luz","Inay, ako ang kumakatok sa kahoy. Pitong beses akong sumigaw. Sa ikawalo, ibang boses ang sumagot.","Mama, I'm the one knocking on the wood. I called out seven times. On the eighth, another voice answered."],
	"globe": ["Tomas","Itinago ko ang susi sa globo. Pinihit ko pakanluran, pasilangan, at pakanluran ulit. Patawad, Luz.","I hid the key in the globe. I turned it west, east, then west again. Forgive me, Luz."],
	"altar": ["Luz","Nasa ilalim ako ng altar. Kapag humingi siya ng pangalan, huwag mong ibigay ang iyo.","I'm under the altar. If he asks for a name, don't give him yours."],
	"c51": ["Isabel","Lagi akong nagtatabi ng pagkain para kay Luz. Bawat umaga, may bakas ng daliri sa kanin.","I always set a place for Luz. Every morning I found tiny fingerprints in the rice."],
	"c52": ["Luz","Tama. Ako si Luz Eresa. Sa tunog ng piyano ko nahanap ang daan pauwi.","Yes. I'm Luz Eresa. The sound of the piano led me home."],
	"c53": ["Luz","Narinig mo ang ikawalong nota? Galing iyon sa likod ng salamin. May gumagaya sa akin.","Did you hear that eighth note? It came from behind the mirror. Someone is copying me."],
	"c54": ["Isabel","Kahit ang boses ng anak ko, ninakaw niya. Hanapin mo ang talaan ng katiwala sa aklatan.","He even stole my daughter's voice. Find the caretaker's ledger in the library."],
	"c55": ["Tomas","Ako si Tomas, ang katiwala. Peke ang petsa sa resibo. Buhay pa si Luz nang isara ang kapilya.","I'm Tomas, the caretaker. The receipt was backdated. Luz was alive when they sealed the chapel."],
	"c56": ["Tomas","Dito ko itinago ang kasunduan. May pitong lapida sa papel. Ipares mo sa ukit sa kapilya.","I hid the contract here. Seven headstones are drawn on it. Match them to the carving in the chapel."],
	"c57": ["Luz","Narito silang pito. May bakanteng puwesto para sa akin. Basahin mo muna ang sulat ni Inay.","All seven are here. There's an empty space for me. Please read Mama's letter first."],
	"c58": ["Isabel","Nang bumalik ako, wala nang hininga si Luz. Sa takot kong mawala siya, inilagda ko ang anino ko.","When I came back, Luz was no longer breathing. I signed away my shadow because I couldn't bear to lose her."],
	"c59": ["Luz","Ang anino ni Inay ang naniningil. Hawak mo na ang susi. Buksan mo ang pinto, kahit natatakot ka.","Mama's shadow is collecting the debt. You have the key now. Open the door, even if you're afraid."],
	"chase": ["Tomas","Nakita ka niya! Takbo! Sa ilalim ng liwanag ka dumaan!","He's seen you! Run! Stay in the light!"],
	"boss": ["Maniningil","Isang pangalan ang kulang sa resibo. Ibigay mo ang iyo at palalayain ko ang bata.","One name is missing from my receipt. Give me yours and I'll release the child."],
	"retry": ["Luz","Dinig pa rin kita. Bumangon ka. Sundan mo ang mga ilaw.","I can still hear you. Get up. Follow the lights."],
	"c60": ["Isabel","Akin ang aninong iyan. Ako ang pumirma. Anak, puwede ka nang lumabas.","That shadow belongs to me. I signed the contract. Sweetheart, you can come out now."],
	"end0": ["Luz","Narinig ko ang pangalan ko sa plaza. Inay, may puwesto pa ba ako sa tabi mo?","I heard my name in the plaza. Mama, is there still a place for me beside you?"],
	"end1": ["Isabel","Nasunog na ang kasunduan. Hindi na niya mahahawakan si Luz. Ako ang maiiwang bantay dito.","The contract has burned. He can never touch Luz again. I'll stay here to keep watch."],
	"end2": ["Luz","Inay, tingnan mo. Dalawa na ang anino natin. Sabay na tayong umuwi.","Mama, look. We each have a shadow now. Let's go home together."]
}
