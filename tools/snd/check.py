import wave,glob,numpy as np,os
for f in sorted(glob.glob('D:/zero-hour/game/audio/*.wav')):
    w=wave.open(f); r=w.getframerate(); x=np.frombuffer(w.readframes(w.getnframes()),'<i2')/32768; X=np.abs(np.fft.rfft(x))**2; q=np.fft.rfftfreq(len(x),1/r); c=np.cumsum(X)/X.sum(); b=[X[(q>=a)&(q<z)].sum()/X.sum()*100 for a,z in [(0,120),(120,500),(500,2000),(2000,20000)]]
    n=int(0.05*r); e=[np.sqrt((x[i:i+n]**2).mean()) for i in range(0,len(x)-n+1,n)] or [0]; print('%-14s %5.2fs peak %.2f rms50 %.2f at %.2fs | low %2d lowmid %2d mid %2d high %2d | seam %.3f'%(os.path.basename(f)[:-4],len(x)/r,abs(x).max(),max(e),np.argmax(e)*0.05,*b,abs(x[0]-x[-1])))
