"""Transforme les donnees telechargees en fichiers du jeu.
Usage : python preparer.py ciel|images [filtre]   (sources dans ../sources)"""
import sys, os, csv, json, math
import numpy as np
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); S=os.path.join(R,'sources')
OB=math.radians(23.4392911)
def ecl(ra,de):
    r=np.radians(ra); d=np.radians(de); x=np.cos(d)*np.cos(r); y=np.cos(d)*np.sin(r); z=np.sin(d)
    return np.stack([x,-y*math.sin(OB)+z*math.cos(OB),-(y*math.cos(OB)+z*math.sin(OB))],-1)
def lignes(n):
    return [l.rstrip('\n').split('|') for l in open(os.path.join(R,'data',n),encoding='utf-8') if l.strip() and l[0]!='#']
def ciel():
    A=[]
    for q in csv.DictReader(open(os.path.join(S,'hygdata_v41.csv'),encoding='utf-8')):
        if q['proper']=='Sol': continue
        d=float(q['dist']); m=float(q['mag'])
        if d>=90000 or d<=0: d=1000.
        c=float(q['ci']) if q['ci'] else .6; c=min(max(c,-.35),2.2)
        A.append((float(q['ra'])*15,float(q['dec']),d,m,4600*(1/(.92*c+1.7)+1/(.92*c+.62))))
    A=np.array(A); D=ecl(A[:,0],A[:,1]); d=A[:,2].copy(); n=0
    for l in lignes('etoiles.txt'):
        v=ecl(float(l[2]),float(l[3])); an=np.degrees(np.arccos(np.clip(D@v,-1,1))); k=np.where(an<.12)[0]
        if len(k)==0: print('sans correspondance :',l[1]); continue
        b=k[np.argmin(A[k,3])]; d[b]=float(l[4])*.306601; D[b]=v; n+=1
    P=D*d[:,None]; ab=A[:,3]-5*np.log10(d/10)
    out=np.column_stack([P,ab,A[:,4]]).astype('<f4')
    br=np.where(A[:,3]<6.8)[0]; ids={l[0]:i for i,l in enumerate(lignes('constellations.txt'))}; seg=[]; rate=0; vus=set()
    for f in json.load(open(os.path.join(S,'constellations.lines.json'),encoding='utf-8'))['features']:
        i=ids.get(f['id'][:3]); 
        if i is None: print('inconnue',f['id']); continue
        vus.add(i)
        for L in f['geometry']['coordinates']:
            pts=[]
            for ra,de in L:
                v=ecl(ra,de); an=np.degrees(np.arccos(np.clip(D[br]@v,-1,1))); b=np.argmin(an)
                if an[b]<.4: pts.append(P[br[b]])
                else: pts.append(v*100); rate+=1
            for a,b in zip(pts,pts[1:]): seg+= [(*a,i),(*b,i)]
    sg=np.array(seg,'<f4')
    with open(os.path.join(R,'data','etoiles.bin'),'wb') as o:
        o.write(np.array([len(out)],'<u4').tobytes()+out.tobytes()+np.array([len(sg)],'<u4').tobytes()+sg.tobytes())
    print(len(out),'etoiles,',n,'destinations calees,',len(sg)//2,'segments,',rate,'sommets sans etoile,',len(vus),'constellations')
CARTES={'soleil':('8k_sun.jpg',4096,2048),'mercure':('8k_mercury.jpg',8192,2048),'venus':('4k_venus_atmosphere.jpg',4096,2048),'terre':('8k_earth_daymap.jpg',8192,4096),
 'terre_nuit':('8k_earth_nightmap.jpg',8192,4096),'terre_nuages':('8k_earth_clouds.jpg',8192,4096),'lune':('8k_moon.jpg',8192,4096),'mars':('8k_mars.jpg',8192,4096),'jupiter':('8k_jupiter.jpg',8192,4096),
 'saturne':('8k_saturn.jpg',8192,2048),'uranus':('2k_uranus.jpg',2048,1024),'neptune':('2k_neptune.jpg',2048,1024),'voie_lactee':('8k_stars_milky_way.jpg',8192,4096),'saturne_anneaux':('8k_saturn_ring_alpha.png',8192,2048),
 'io':('io.tif',8192,2048),'europe':('europe.tif',8192,2048),'ganymede':('ganymede.tif',8192,2048),'callisto':('callisto.tif',8192,2048),'triton':('triton.tif',8192,2048),'pluton':('pluton.tif',8192,2048)}
# id : (decalage du meridien, gamma, teinte sombre, teinte claire)
NOUV={'titan':(1,.8,(.55,.30,.10),(1.,.72,.36)),'encelade':(0,.38,(.70,.85,.95),(1.,1.,1.)),'tethys':(0,.55,(.85,.85,.85),(1.,.99,.96)),'dione':(0,.6,(.80,.80,.82),(1.,.98,.95)),'rhea':(0,.62,(.80,.77,.74),(1.,.98,.95)),
 'japet':(0,1.25,(.75,.55,.40),(1.,.96,.88)),'charon':(0,.8,(.60,.42,.36),(.96,.94,.93)),'phobos':(0,1.1,(.62,.52,.45),(.80,.70,.61)),'ceres':(1,1.1,(.60,.60,.62),(.82,.81,.80)),'vesta':(0,.75,(.62,.58,.54),(.96,.93,.88))}
CARTES.update({k:(k+'.tif',4096 if k in ('titan','japet') else 8192,2048) for k in NOUV})
TEINTE={'europe':((.42,.30,.20),(1.,.97,.91)),'callisto':((.16,.13,.11),(1.,.93,.84)),'pluton':((.22,.11,.07),(1.,.91,.79))}
def flou(a,r):
    """Flou gaussien : periodique en longitude, replie aux poles."""
    h,w=a.shape; b=np.concatenate([a,a[::-1]]); fy=np.fft.fftfreq(2*h)[:,None]; fx=np.fft.rfftfreq(w)[None]
    return np.fft.irfft2(np.fft.rfft2(b)*np.exp(-2*(np.pi*r)**2*(fx*fx+fy*fy)),s=b.shape)[:h].astype('f4')
def corriger(k,im):
    """Lunes USGS : meridien 0 au centre, teinte des cartes grises, zones non photographiees comblees par extension floue."""
    if k not in ('io','europe','ganymede','callisto','triton','pluton') and k not in NOUV: return im
    from PIL import Image
    im=im.resize((8192,4096),Image.LANCZOS); a=np.asarray(im).astype('f4')/255
    if k in ('europe','ganymede','callisto','pluton') or (k in NOUV and NOUV[k][0]): a=np.roll(a,4096,1)
    if k in NOUV: a=(a/np.percentile(a[::16,::16],99.7)).clip(0,1)
    s=np.asarray(Image.fromarray((a*255).astype('u1')).resize((512,256),Image.BOX)).astype('f4')/255
    ok=s.max(2)>.035; trou=~ok
    if trou.mean()>.002:
        p=s*ok[...,None]; w=ok.astype('f4')
        for r in (3,8,20,50,110):   # diffusion a rayon croissant, periodique en longitude
            g=np.stack([flou(p[...,c],r) for c in range(3)],-1); h=flou(w,r); v=g/np.maximum(h,1e-6)[...,None]; q=(w<.5)&(h>.03); p[q]=v[q]; w[q]=1
        p=np.stack([np.asarray(Image.fromarray(flou(p[...,c],3)).resize((8192,4096),Image.BICUBIC)) for c in range(3)],-1)
        m=np.asarray(Image.fromarray(np.clip(flou(trou.astype('f4'),2)*2.2,0,1)).resize((8192,4096),Image.BICUBIC)).clip(0,1)[...,None]
        rng=np.random.default_rng(1); b=sum(np.asarray(Image.fromarray(rng.random((4*2**i,8*2**i)).astype('f4')).resize((8192,4096),Image.BICUBIC))/2**(i*.6) for i in range(1,8)); b=(b-b.mean())/b.std()
        a=a*(1-m)+p*(1+.07*b[...,None])*m; print(k,'zone comblee : %.0f %%'%(trou.mean()*100))
    if k in TEINTE:
        c0,c1=(np.array(x,'f4') for x in TEINTE[k]); g=a.mean(2,keepdims=True); g=(g/np.percentile(g[::16,::16],99)).clip(0,1); g=g**(.75 if k=='callisto' else 1); a=g*(c0/c0.max()*(1-g)+c1*g)
    if k in NOUV:
        _,ga,c0,c1=NOUV[k]; g=a.mean(2,keepdims=True)**ga; g=.62+.5*(g-g.mean()) if k=='titan' else g; g=g.clip(0,1); a=g*(np.array(c0,'f4')*(1-g)+np.array(c1,'f4')*g)
    if k=='triton': g=a.mean(2,keepdims=True); a=(g+(a-g)*.18)*np.array((1.06,.98,.95),'f4')
    if k=='io': g=a.mean(2,keepdims=True); a=(g+(a-g)*.9)*np.array((1.12,1.02,.9),'f4')
    return Image.fromarray((a.clip(0,1)*255).astype('u1'))
def image(k):
    from PIL import Image
    Image.MAX_IMAGE_PIXELS=None; f,hd,li=CARTES[k]; im=Image.open(os.path.join(S,f)); src=im.size
    im=im.convert('RGBA' if k=='saturne_anneaux' else 'RGB')
    im=corriger(k,im)
    for dos,w in (('hd',hd),('lite',li)):
        w=min(w,im.width); h=16 if k=='saturne_anneaux' else w//2; os.makedirs(os.path.join(R,'textures',dos),exist_ok=True)
        j=im.resize((w,h),Image.LANCZOS); j.save(os.path.join(R,'textures',dos,k+('.png' if k=='saturne_anneaux' else '.jpg')),quality=94)
    print(k,src)
if __name__=='__main__':
    if sys.argv[1]=='ciel': ciel()
    else:
        for k in sys.argv[2:] or CARTES: image(k)
