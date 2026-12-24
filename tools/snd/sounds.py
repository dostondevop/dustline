"""Builds every game sound from the CC0 recordings plus synthesised engines. Run: python -I sounds.py"""
import numpy as np, subprocess, zipfile, glob, os, wave, sys
R=44100; A='D:/zero-hour/assets/'; OUT='D:/zero-hour/game/audio/'; rng=np.random.default_rng(5)
Z={'c':zipfile.ZipFile(A+'snd_combat/combat.zip'),'b':zipfile.ZipFile(A+'snd_bang/bang.zip')}
G=A+'snd_guns/x/Prepared SFX Library/'; cache={}
def dec(data=None,path=None):
    p=subprocess.run(['ffmpeg','-v','error','-i',path or 'pipe:0','-f','f32le','-ac','1','-ar',str(R),'pipe:1'],input=data,capture_output=True); return np.frombuffer(p.stdout,np.float32).astype(float)
def src(n):
    if n in cache: return cache[n].copy()
    k,f=n.split(':')
    if k=='g': x=dec(path=G+f+'.wav')
    else:
        m=[i for i in Z[k].namelist() if os.path.basename(i).startswith(f)]
        if not m: raise SystemExit('missing '+n)
        x=dec(data=Z[k].read(m[0]))
    x=x/np.abs(x).max(); on=np.argmax(np.abs(x)>0.25); x=x[max(0,on-60):]; cache[n]=x; return x.copy()
def fit(x,s): n=int(s*R); return np.pad(x,(0,max(0,n-len(x))))[:n]
def filt(x,lo=0,hi=0,o=2):
    X=np.fft.rfft(x,len(x)+2048); f=np.fft.rfftfreq(len(x)+2048,1/R)+1e-6; h=np.ones_like(f)
    if lo: h/=np.sqrt(1+(lo/f)**(2*o))
    if hi: h/=np.sqrt(1+(f/hi)**(2*o))
    return np.fft.irfft(X*h)[:len(x)]
def pitch(x,k): n=int(len(x)/k); return np.interp(np.arange(n)*k,np.arange(len(x)),x)
def noise(s): return rng.standard_normal(int(s*R))
def env(n,a,d): t=np.arange(n)/R; return np.minimum(1,t/max(a,1e-4))*np.exp(-t/d)
def mix(*l):
    n=max(len(x)+int(o*R) for x,g,o in l); y=np.zeros(n)
    for x,g,o in l: i=int(o*R); y[i:i+len(x)]+=x*g
    return y
def air(x,s,amt,hi=2600):
    """open country echo: a soft tail and a few late reflections"""
    n=int(s*R); t=np.arange(n)/R; ir=filt(rng.standard_normal(n),90,hi)*np.exp(-t/(s*0.24))*np.minimum(1,t/0.05); ir/=np.sqrt((ir**2).sum())
    for d in rng.uniform(0.12,s*0.55,4): ir[int(d*R)]+=0.22*np.exp(-d/(s*0.4))
    m=len(x)+n; f=1<<int(np.ceil(np.log2(m))); w=np.fft.irfft(np.fft.rfft(x,f)*np.fft.rfft(ir,f),f)[:m]
    return np.pad(x,(0,n))+w*amt
def far(x,s=2.6): y=air(filt(x,60,900,1),s,1.3,900); return y[:int((s+0.4)*R)]
def save(n,x,peak=0.92,drive=1.0,fade=0.12,loop=False):
    x=filt(x-x.mean(),42); x/=np.abs(x).max(); x=np.tanh(x*drive)/np.tanh(drive)
    if not loop:
        k=np.where(np.abs(x)>0.004)[0]; x=x[:k[-1]+1]; f=min(len(x),int(fade*R)); x[-f:]*=np.linspace(1,0,f)**2
    x=(x*peak*32767).astype('<i2')
    with wave.open(OUT+n+'.wav','wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes(x.tobytes())
def loopify(x,s,c=0.35):
    n=int(s*R); k=int(c*R); y=x[:n].copy(); r=np.linspace(0,1,k); y[:k]=x[:k]*np.sqrt(r)+x[n:n+k]*np.sqrt(1-r); return y
def tail(x,s,d): x=fit(x,s); return x*np.exp(-np.maximum(0,np.arange(len(x))/R-d)/0.12)

def guns():
    for i,f in enumerate(['AK-47/C_28P','AR-15/D_24P','SKS/U_14P','AK-47/C_31P']): x=tail(src('g:'+f),0.9,0.35); save('rifle%d'%(i+1),x,0.85,1.6); save('rifle_far%d'%(i+1),far(x,1.4),0.6) if i<2 else None
    for i,f in enumerate(['Mosin Nagant/M_21P','1917/B_16P','Tikka/W_24P','Savage 10 .300 Blackout/T_17P']):
        x=tail(pitch(src('g:'+f),0.84),0.8,0.26); x=mix((x,1,0),(tail(filt(src('b:bang_0%d'%(i+1)),0,700),0.5,0.1),0.5,0)); save('mg%d'%(i+1),x,0.9,2.2); save('mg_far%d'%(i+1),far(x,1.5),0.6) if i<2 else None
    for i in range(3):
        x=mix((tail(pitch(src('g:Mossberg/N_26P' if i%2 else 'g:Nova/O_17P'),0.72),0.7,0.2),1,0),(tail(src('b:cannon_0%d'%(i+1)),0.6,0.2),0.8,0)); save('autocannon%d'%(i+1),x,0.92,2.0)
def cannons():
    for i in range(3):
        crack=pitch(src(['g:Mosin Nagant/M_26P','g:1917/B_24P','g:Mosin Nagant/M_21P'][i]),0.55); body=pitch(src('b:cannon_0%d'%(i+2)),0.72); low=filt(pitch(src('c:low_frequency_explosion_00%d'%(i%2)),0.95),0,240)
        x=mix((fit(crack,1.2),1.5,0),(tail(src('g:Tikka/W_24P'),0.4,0.06),0.9,0),(fit(body,1.5),0.9,0),(fit(low,1.4),0.32,0.0),(filt(noise(0.5),300,6000)*env(int(0.5*R),0.001,0.06),0.30,0))
        y=air(x,2.4,0.55); save('cannon%d'%(i+1),y[:int(2.8*R)],0.95,2.4); save('cannon_far%d'%(i+1),far(x,3.0),0.75,1.3)
def booms():
    for i in range(4):
        a=src('c:explosion_crunch_00%d'%i); b=src('b:bang_0%d'%(i+3)); e=src('c:Earth Spell Impact %d'%(i+1)); low=filt(pitch(src('c:low_frequency_explosion_000'),0.8+0.08*i),0,170)
        deb=filt(noise(2.2),900,6500)*env(int(2.2*R),0.15,0.5)*(rng.random(int(2.2*R))>0.985)
        x=mix((fit(pitch(b,0.7),1.4),1.5,0),(tail(pitch(src('g:1917/B_16P'),0.7),0.5,0.08),1.0,0),(filt(noise(0.8),250,5000)*env(int(0.8*R),0.001,0.12),0.32,0),(fit(pitch(a,0.78),2.2),0.6,0.006),(fit(low,2.0),0.34,0),(fit(filt(e,120,5000),2.2),0.35,0.08),(deb,0.25,0.25))
        y=air(x,3.0,0.5); save('boom%d'%(i+1),y[:int(3.6*R)],0.95,2.2); save('boom_far%d'%(i+1),far(x,3.4),0.8,1.4)
    for i in range(3): x=mix((src('c:BlastImpact_0%d'%(i+1)),1,0),(tail(src('b:bang_0%d'%(i+7)),0.6,0.2),0.6,0)); save('pop%d'%(i+1),air(x,1.0,0.3),0.85,1.6)
    for i in range(2):
        s=src('c:Water Spell Impact %d'%(i*2+1)); x=mix((filt(src('c:low_frequency_explosion_00%d'%i),0,260),0.7,0),(filt(noise(1.8),500,6000)*env(int(1.8*R),0.05,0.4),0.22,0.03),(filt(s,200,7000),0.5,0.06)); save('splash%d'%(i+1),x,0.85,1.5)
    parts=[(filt(src('c:Earth Spell Impact %d'%(k+1)),60,5000),0.7,k*0.33+rng.random()*0.1) for k in range(5)]+[(src('c:explosion_crunch_00%d'%k),0.45,k*0.42) for k in range(4)]+[(src('c:BreakGlass_0%d'%(k+1)),0.25,0.1+k*0.3) for k in range(3)]
    n=int(3.0*R); parts.append((filt(noise(3.0),40,300)*env(n,0.3,0.9),0.25,0)); save('collapse',air(mix(*parts),2.0,0.3),0.92,1.8)
    x=mix((src('c:impact_punch_heavy_002'),0.8,0),(src('c:Break_02'),0.6,0.01)); save('hurt',x,0.7,1.4)
def launches():
    for i in range(2):
        n=int(2.2*R); t=np.arange(n)/R; w=np.zeros(n); q=noise(2.2)
        for lo,hi,d in [(900,7000,0.25),(400,3000,0.5),(120,1200,0.8)]: w+=filt(q,lo,hi)*np.minimum(1,t/0.03)*np.exp(-t/d)
        w*=1+0.35*filt(noise(2.2),0,30)*6; w/=np.abs(w).max(); x=mix((tail(pitch(src('g:Model 12/K_17P'),0.6+0.06*i),0.6,0.15),0.8,0),(w,0.8,0.03),(fit(filt(src('c:Wind Spell Impact %d'%(i+1)),150,4000),1.6),0.3,0.02)); save('rocket%d'%(i+1),air(x,1.4,0.25),0.88,1.6); save('missile%d'%(i+1),air(mix((w,1,0),(filt(src('b:bang_02'),0,900),0.5,0)),1.6,0.3),0.85,1.5)
    n=int(5.0*R); t=np.arange(n)/R; p=np.exp(-((t-2.0)/0.75)**2)+0.18*np.exp(-((t-2.9)/1.1)**2); q=noise(5.0); a=filt(q,1200,9000)*np.exp(-((t-1.75)/0.5)**2)+filt(q,200,2200)*p*1.4+filt(noise(5.0),50,420)*np.exp(-((t-2.5)/1.0)**2)*2.2
    save('jet',a,0.92,2.0,0.6)
def pulses(s,rate,jit,shape,hi,lo=30):
    n=int(s*R); y=np.zeros(n+R); t=0.0; k=0
    while t<s:
        i=int(t*R); g=shape(k); L=int(0.12*R); y[i:i+L]+=filt(rng.standard_normal(L),lo,hi,1)*env(L,0.001,0.02)*g; t+=(1+rng.normal(0,jit))/rate; k+=1
    return y[:n]
def engines():
    s=4.0; T=s+0.5
    d=pulses(T,38,0.05,lambda k:1.0+0.5*(k%4==0)+rng.random()*0.3,700)+0.6*filt(noise(T),60,260)*0.6; tr=pulses(T,13,0.06,lambda k:0.5+rng.random()*0.6,5200,900); x=d/np.abs(d).max()+0.22*tr/np.abs(tr).max()+0.05*filt(noise(T),1500,5000); save('eng_tank',loopify(x,s),0.8,1.6,loop=True)
    d=pulses(T,62,0.03,lambda k:1.0+0.3*(k%6==0),1100); x=d/np.abs(d).max()+0.22*filt(noise(T),250,2400); save('eng_car',loopify(x,s),0.7,1.4,loop=True)
    rate=16.5; n=int(T*R); t=np.arange(n)/R; ph=(t*rate)%1; sl=np.exp(-ph*9)*np.minimum(1,ph*60); x=filt(noise(T),70,900)*sl*2.2+filt(noise(T),30,130)*sl*2.0+0.16*filt(noise(T),1800,6500)*(0.6+0.4*sl)+0.03*np.sin(TAU*1450*t+2*np.sin(TAU*5*t)); save('eng_heli',loopify(x,s),0.85,1.8,loop=True)
    x=filt(noise(T),70,600)*1.0+0.35*filt(noise(T),600,2500)+0.25*pulses(T,24,0.08,lambda k:1,300); save('eng_boat',loopify(x,s),0.7,1.3,loop=True)
    def quad(s2,base,var):
        n=int(s2*R); t=np.arange(n)/R; y=np.zeros(n)
        for m in range(4):
            wob=np.cumsum(filt(rng.standard_normal(n),0,7)*900)/R; f=base*(1+0.018*m)+var*np.sin(TAU*(0.5+m*0.25)*t+m)*8+wob*0; ph=TAU*np.cumsum(f)/R+wob
            for h,g in [(1,0.5),(2,1.0),(3,0.45),(4,0.6),(6,0.3),(8,0.16),(12,0.07)]: y+=g*np.sin(ph*h+m*h)
        y/=np.abs(y).max(); hiss=filt(noise(s2),1500,9000); return filt(y,220,7500)*0.7+hiss*0.12*(1+0.3*y)
    save('fly',loopify(quad(3.5,205,1.0),3.0),0.7,1.5,loop=True); x=quad(1.7,190,2.0); save('drone',x*np.minimum(1,np.arange(len(x))/R/0.1),0.6,1.4,0.7); save('eng_drone',loopify(quad(3.5,190,1.4),3.0),0.6,1.4,loop=True)
    n=int(8.5*R); t=np.arange(n)/R; g=filt(noise(8.5),0,0.5); g=0.6+0.4*g/np.abs(g).max(); x=filt(noise(8.5),90,520,1)*g+0.18*filt(noise(8.5),700,3000)*g**2; save('wind',loopify(x,8.0,0.5),0.5,loop=True)
    x=np.zeros(n)                                       # night insects
    for m in range(5):
        f=4100+m*170; p=0.55+0.13*m; ph=((t+m*0.37)%p); ch=(ph<0.16)*np.sin(np.pi*np.clip(ph/0.16,0,1))*(0.5+0.5*np.sign(np.sin(TAU*32*t))); x+=np.sin(TAU*f*t)*ch*(0.3+0.7*rng.random())
    save('night',loopify(filt(x,2500,7000)+0.5*filt(noise(8.5),100,400),8.0,0.5),0.35,loop=True)
TAU=2*np.pi
def small():
    n=int(0.05*R); save('click',filt(noise(0.05),1200,6000)*env(n,0.0005,0.006)+0.4*filt(src('c:Break_01'),400,5000)[:n]*env(n,0.0005,0.012),0.5,fade=0.01)
    def radio(l,s,hi=2600):                             # short radio tones with squelch, no music
        n=int(s*R); t=np.arange(n)/R; y=0.10*filt(noise(s),500,hi)
        for a,b,f in l: g=((t>a)&(t<b))*np.minimum(1,(t-a)/0.004).clip(0,1)*np.minimum(1,(b-t)/0.01).clip(0,1); y+=np.sin(TAU*f*t)*g*0.5+np.sin(TAU*f*3*t)*g*0.08
        return filt(y,350,3200)*np.minimum(1,(s-t)/0.02)
    save('order',radio([(0.0,0.035,1050)],0.11),0.42,1.3,0.02); save('ready',radio([(0.02,0.09,880),(0.13,0.20,1170)],0.30),0.5,1.3,0.04); save('alarm',radio([(0.02,0.16,640),(0.22,0.36,640),(0.42,0.56,640)],0.65),0.55,1.8,0.04)
    save('rank',mix((filt(src('c:impact_punch_heavy_000'),0,1500),0.8,0),(radio([(0.05,0.14,780),(0.17,0.34,1040)],0.45),0.5,0.02)),0.6,1.3); save('cash',mix((filt(src('c:SmallImpact_01'),900,7000),0.6,0),(filt(src('c:SmallImpact_02'),900,7000),0.6,0.07)),0.4)
    x=filt(noise(0.9),700,9000); x*=0.6+0.4*np.sign(np.sin(TAU*47*np.arange(len(x))/R)); save('static',x,0.5,1.5,0.1)
for f in (globals()[a] for a in sys.argv[1:]): f()
