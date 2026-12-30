extends Control
var host
var running:=true
var kind:=""
var token:=""
var life:=0.0
var clock:=0.0
var total:=0.0
var order=[]
var index:=0
var stage:=0
var names=[]
var hand:=Vector2(66,234)
var ghost:=Vector2(48,230)
var hiding:=false
var seen:=false
var possession:=0.0
var label:Label
var hero:AtlasTexture
var shade:AtlasTexture
var status:Label
var chase_dt:=0.0
var art=[]
var slots
func t(a,b):return host.t(a,b)
func base(h,id,mode):
 host=h
 clip_contents=true
 for item in [["decor-v3.png",1],["decor-v3.png",0],[h.g.world.INTERIOR,2],[h.g.world.PROPS,15],[h.g.world.STREET_PROPS,3],[h.g.world.PROPS,14]]:
  art.append(h.g.world.atlas(item[0],item[1]))
 token=id
 kind=mode
 custom_minimum_size=Vector2(708,191)
 if mode!="pattern":
  hero=AtlasTexture.new()
  hero.atlas=host.dress(h.g.player_sheet(h.g.player_role))
  hero.region=Rect2(128,128,64,64)
  shade=AtlasTexture.new()
  shade.atlas=h.g.player_sheet("Albularyo")
  shade.region=Rect2(64,0,64,64)
func cinema(h,id):
 base(h,id,"movie")
func chase(h,id):
 base(h,id,"chase")
 custom_minimum_size.y=285
 var root=get_parent()
 host.g.text(root,t("WASD para lumakad. Sa berdeng aparador, pindutin ang E para magtago. Hintaying lumayo ang anino, saka pindutin uli ang E at pumunta sa pinto.","Move with WASD. Press E at the green closet to hide. When the shadow retreats, press E again and reach the door."),17)
 label=h.g.text(root,"",17,h.g.MINT)
 total=23-h.x.hard*2
 clock=total
 status=h.g.text(root,"",17,h.g.GOLD)
func sequence(h,id,i):
 base(h,id,"pattern")
 var job=id.begins_with("job")
 var root=get_parent()
 var list=[
 ["Prutas|Kahon|Timbang","Fruit|Crate|Scale"],["Plaka|Oras|Pasada","Plate|Time|Route"],["Petsa|Halaga|Resibo","Date|Sum|Receipt"],["Tupi|Tali|Hatid","Fold|Tie|Deliver"],["Frame|Tunog|Ilaw","Frame|Sound|Light"],["Pula|Asul|Dilaw","Red|Blue|Gold"]]
 if not job:
  list=[["Asin|Dasal|Ilaw","Salt|Prayer|Light"],["Tiket|Barya|Sakay","Ticket|Coin|Ride"],["Susi|Tawag|Ilaw","Key|Call|Light"],["Mitsa|Apoy|Dasal","Wick|Flame|Prayer"],["Isa|Dalawa|Tatlo","One|Two|Three"],["Kandila|Apoy|Awit","Candle|Flame|Song"],["Tigil|Dinig|Akyat","Stop|Listen|Climb"]]
 names=Array(h.l.pair(list[i],0).split("|"))
 if timed():host.g.text(root,t("Piliin ang susunod sa hanay habang nasa berdeng bahagi ang guhit.","Match each step as the cursor crosses the green section."),17)
 else:host.g.text(root,t("Sundan ang hanay mula kaliwa. Piliin ang tamang pindutan bago maubos ang oras.","Match the strip from left to right before time runs out."),17)
 label=h.g.text(root,"",18,h.g.MINT)
 var row=HBoxContainer.new()
 row.add_theme_constant_override("separation",14)
 root.add_child(row)
 for j in 3:
  var b=h.g.button(row,str(j+1)+"   "+names[j],choose.bind(j))
  b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  if j==0:b.grab_focus()
 status=h.g.text(root,"",16,h.g.GOLD)
 for j in (4+h.x.hard):order.append(randi_range(0,2))
 if id=="tower":order=[0,1,2]
 total=14-h.x.hard
 clock=total
func choose(i):
 if not running or kind!="pattern":return
 if i!=order[index]:finish(false);return
 if timed() and not in_zone():finish(false);return
 index+=1
 host.g.mission.sounds.play("tap",-6)
 if index>=order.size():
  stage+=1
  if token!="tower" or stage==3:finish(true);return
  order=[[0,1,2],[2,1,0,2],[0,0,1,2,1]][stage]
  index=0
  clock=total
func key(k):
 if kind=="pattern" and k>=KEY_1 and k<=KEY_3:choose(k-KEY_1);return true
 if kind=="chase" and k in [KEY_E,KEY_ENTER,KEY_SPACE]:
  if hiding:hiding=false
  elif hand.distance_to(Vector2(332,137))<=78:hiding=true
  return true
 return false
func finish(ok):
 if not running:return
 running=false
 if ok:host.resolve(token)
 else:host.failure(token)
func _process(dt):
 if not running:return
 life+=dt
 queue_redraw()
 if kind=="movie":return
 clock-=dt
 if clock<=0:finish(false);return
 if kind=="pattern":
  label.text="   ·   ".join(PackedStringArray(order.map(func(i):return names[i])))
  status.text="%d / %d     ·     %.1f s"%[index,order.size(),clock]+("     /    %d of 3"%(stage+1) if token=="tower" else "")
  return
 if slots:slots.step_time(dt)
 if not hiding:
  var before=hand
  var dir=host.input.direction()
  var speed=164.
  if slots:
   speed=198. if slots.sprint() else 164.
   if slots.dodge>0:
    speed=316.
    dir=slots.vector
  hand=(hand+dir*dt*speed).clamp(Vector2(27,86),Vector2(size.x-26,261))
  if slots:
   slots.move_cost(dt,slots.sprint() and slots.dodge<=0,before!=hand)
   if slots.dodge>0:slots.stride=before!=hand
  if life>1.5:ghost=ghost.move_toward(hand,dt*(92+17*host.x.hard)*(slots.pace(ghost) if slots else 1.))
  if life>1.5 and ghost.distance_to(hand)<42 and not (slots and slots.blocked()):possession+=dt*47
  else:possession=maxf(0,possession-dt*3)
 else:
  chase_dt+=dt
  ghost=ghost.move_toward(Vector2(30,249),dt*129)
  possession=maxf(0,possession-dt*30)
  seen=chase_dt>=1.8
 if possession>=100:finish(false);return
 if not hiding and seen and hand.x>=maxf(size.x,708)-89 and hand.y<158:finish(true);return
 label.text=t("Sapi","Possession")+"   %d%%      ·      %.1f s"%[possession,clock] 
 status.text=t("Lumabas [E] at tumakbo sa pinto.","Leave [E] and run for the door.") if hiding and seen else (t("Huwag gumalaw…","Stay still…") if hiding else t("Bukas na ang pinto!","Door unlocked!") if seen else t("Magtago muna sa aparador.","Hide in the closet first."))
func rect(x,y,w,height,c):
 var area=Rect2(round(x),round(y),w,height).intersection(Rect2(Vector2.ZERO,size))
 if area.has_area():draw_rect(area,Color(c))
func _draw():
 if host==null:return
 var w=size.x
 rect(0,0,w,size.y,"091b26")
 if kind=="pattern":
  for j in order.size():
   var x=w*(j+.5)/order.size()
   var color=["e9ac60","7fc6b8","c8a7f0"][order[j]]
   draw_circle(Vector2(x,91),42,Color("213b48") if j>=index else Color("387c68"))
   if index==j:draw_arc(Vector2(x,91),49,0,TAU,36,Color.GOLD,3)
   for i in order[j]+1:rect(x-5+(i-order[j]*.5)*17,72,10,40,color)
  if timed():
   rect(0,150,w,20,"304655")
   rect(w*.27,150,w*.46,20,"4b9785")
   rect(w*marker()-3,147,6,26,"fff3bc")
  rect(0,185,w*clock/total,5,"edc478")
  return
 var cinema_mode=kind=="movie"
 var horizon=109 if cinema_mode else 69
 for j in 26:
  var u=fposmod(j*49-life*9,w+60)-30
  var height=19+absi(int(sin(j*8.3)*50))
  rect(u,horizon-height,46,height,"16343f")
  rect(u+7,horizon-height+9,6,7,"a38956")
  rect(u+19,horizon-height+9,6,7,"537579")
 rect(0,horizon,w,size.y-horizon,"273345")
 for j in 11:rect(0,horizon+18*j,w,1,"344558")
 if cinema_mode:
  draw_circle(Vector2(w*.78,53),25,Color("ffe2ac"))
  for j in 9:
   rect(fposmod(100*j+life*23,w),122+j*5,62,3,"4c7780")
  for k in 3:
   draw_texture_rect(art[3],Rect2(36+k*315,37,58,98),false,Color("9aa9be"))
   for r in 12:draw_circle(Vector2(65+k*315,61),36-r*2,Color(1,.78,.36,.02))
  draw_texture_rect(art[4],Rect2(w*.52-100,28,191,143),false,Color("#86a2ae"))
  var dx=65+minf(158,life*29)
  var pose=host.g.HumanWalk.player_pose(hero.atlas,2,life*1.08,life<5.25)
  hero.region=Rect2(pose%4*64,(pose >> 2)*64,64,64)
  draw_texture_rect(hero,Rect2(dx,49,110,110),false)
  draw_texture_rect(shade,Rect2(w-220,39+sin(life*3)*6,106,106),false,Color(.54,1,.89,.63+.21*sin(life*2)))
  for j in 54:rect(fposmod(27*j-life*35,w),fposmod(j*81+life*162,192),1,9,"b5dded71")
  rect(0,0,w,13,"04101b")
  rect(0,176,w,16,"04101b")
 else:
  for x in [80,495]:
   draw_texture_rect(art[1],Rect2(x,16,105,85),false,Color("#748998"))
  draw_texture_rect(art[2],Rect2(248,6,168,162),false,Color("91ffe0" if not hiding else "52cca4"))
  for j in 10:draw_circle(Vector2(332,107),67-j*3,Color(.22,.95,.67,.021))
  draw_texture_rect(art[0],Rect2(w-124,4,130,143),false,Color("ffd097" if seen else "9792ae"))
  draw_texture_rect(art[5],Rect2(15,24,74,91),false,Color("88b6a6"))
  if seen:
   for j in 12:draw_circle(Vector2(w-61,72),58-j*3,Color(1,.78,.31,.045))
  if not hiding:
   var pose=host.g.HumanWalk.player_pose(hero.atlas,2,life*1.44,true)
   hero.region=Rect2(pose%4*64,(pose >> 2)*64,64,64)
   draw_texture_rect(hero,Rect2(hand-Vector2(36,64),Vector2(72,72)),false)
  draw_circle(ghost-Vector2(0,32),49,Color(.8,.1,.1,.16))
  draw_texture_rect(shade,Rect2(ghost-Vector2(50,93+sin(life*5)*4),Vector2(100,100)),false,Color(.15,.09,.25,.95))
  for i in [-1,1]:rect(ghost.x+i*7-2,ghost.y-60+sin(life*5)*-4,5,4,"ffce83")
  rect(0,278,w*possession*.01,7,"d85856")

 if slots:slots.paint(self,hand,life)
func marker():return .5+.47*sin(life*(2.6+.45*host.x.hard))
func in_zone():return absf(marker()-.5)<.23
func timed():return token in ["job0","job3","job5","court_side","store_wisp"]
