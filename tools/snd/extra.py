"""Sounds made only by calculation (no recordings): laser, flame, building work, marking a target. Run from the project folder: python3 tools/snd/extra.py"""
import numpy as np, wave
R=44100; rng=np.random.default_rng(9); TAU=2*np.pi
def filt(x,lo=0,hi=0,o=2):
    X=np.fft.rfft(x,len(x)+2048); f=np.fft.rfftfreq(len(x)+2048,1/R)+1e-6; h=np.ones_like(f)
    if lo: h/=np.sqrt(1+(lo/f)**(2*o))
    if hi: h/=np.sqrt(1+(f/hi)**(2*o))
    return np.fft.irfft(X*h)[:len(x)]
def noise(s): return rng.standard_normal(int(s*R))
def save(n,x,peak,drive=1.3,fade=0.08):
    x=filt(x,45); x/=np.abs(x).max(); x=np.tanh(x*drive)/np.tanh(drive); f=min(len(x),int(fade*R)); x[-f:]*=np.linspace(1,0,f)**2
    with wave.open('audio/%s.wav'%n,'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x/np.abs(x).max()*peak*32767).astype('<i2').tobytes())
def t(s): return np.arange(int(s*R))/R
a=t(0.45); f=1900*np.exp(-a*5)+260; ph=np.cumsum(f)/R*TAU; save('laser',(np.sin(ph)+0.4*np.sin(ph*2.01)+0.25*filt(noise(0.45),2500,9000))*np.exp(-a*8)*np.minimum(1,a*900),0.6,1.6)
a=t(0.8); save('flame',(filt(noise(0.8),60,700)+0.35*filt(noise(0.8),900,4200))*np.minimum(1,a*14)*np.exp(-np.maximum(0,a-0.4)*5)*(1+0.4*filt(noise(0.8),0,18)*25),0.62,1.5,0.25)
n=int(0.9*R); x=np.zeros(n)
for at,fr in [(0.0,1300),(0.24,1180),(0.5,1360)]:
    q=t(0.3); k=int(at*R); h=(np.sin(TAU*fr*q)*0.6+np.sin(TAU*fr*2.76*q)*0.35+np.sin(TAU*fr*5.4*q)*0.15)*np.exp(-q*22)+filt(noise(0.3),300,5000)*np.exp(-q*90)*0.5; x[k:k+len(h)]+=h[:n-k]
save('build',x,0.5)
a=t(0.22); save('select',np.sin(TAU*1450*a)*np.exp(-a*30)+0.6*np.sin(TAU*1930*np.maximum(0,a-0.07))*(a>0.07)*np.exp(-np.maximum(0,a-0.07)*30),0.4)
s=4.0; a=t(s); n=len(a)                      # jet engine, closed loop: roar, whine and a slow flutter that all fit four seconds
def ring(x): X=np.fft.rfft(x); return X
f=np.fft.rfftfreq(n,1/R); ph=np.exp(1j*rng.uniform(0,TAU,len(f))); roar=np.fft.irfft(ph*np.where(f>30,1,0)*(1/np.sqrt(1+(f/420)**2))*(1+0.8*np.exp(-((f-130)/60)**2)),n); hiss=np.fft.irfft(np.exp(1j*rng.uniform(0,TAU,len(f)))*np.exp(-((f-3200)/1500)**2),n)
roar/=np.abs(roar).max(); hiss/=np.abs(hiss).max(); x=roar+0.35*hiss*(1+0.2*np.sin(TAU*2*a))+0.07*np.sin(TAU*2150*a)+0.05*np.sin(TAU*2860*a); x=np.tanh(x*1.4)
with wave.open('audio/eng_jet.wav','wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x/np.abs(x).max()*0.6*32767).astype('<i2').tobytes())
