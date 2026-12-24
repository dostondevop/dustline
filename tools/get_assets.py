import urllib.request,json,os,concurrent.futures as cf,hashlib
UA={'User-Agent':'asset-fetch/1.0'}; A='D:/zero-hour/assets/'
def rd(u): return urllib.request.urlopen(urllib.request.Request(u,headers=UA),timeout=120).read()
T='sand_03 aerial_sand gravelly_sand brown_mud_dry aerial_grass_rock leafy_grass withered_grass snow_02 snow_field_aerial rock_face_04 rocky_terrain_02 gravel_road asphalt_02 dry_mud_field_001 forest_leaves_03 yellow_plaster_02 concrete_wall_007 red_sandstone_wall damp_sand burned_ground_01'.split()
def tex(i):
    f=json.loads(rd('https://api.polyhaven.com/files/'+i))
    for m,n in (('Diffuse','d'),('nor_gl','n'),('Rough','r')):
        x=f[m]['1k']['jpg']; b=rd(x['url']); assert hashlib.md5(b).hexdigest()==x['md5'],i
        open(A+'tex/%s_%s.jpg'%(i,n),'wb').write(b)
    return i
def big(a):
    b=rd('https://opengameart.org/sites/default/files/'+a[0]); open(A+a[1],'wb').write(b); return '%s %d'%(a[0],len(b))
with cf.ThreadPoolExecutor(6) as ex:
    fs=[ex.submit(big,a) for a in (('Prepared%20SFX%20Library.7z','snd_guns/guns.7z'),('150gameeffectsounds.zip','snd_combat/combat.zip'),('25-CC0-bang-sfx.zip','snd_bang/bang.zip'))]+[ex.submit(tex,i) for i in T]
    for f in cf.as_completed(fs): print('ok',f.result(),flush=True)
print('ALL DONE')
