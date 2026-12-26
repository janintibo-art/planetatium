"""Fabrique l'ambiance sonore (boucle parfaite) et le souffle des voyages. Usage : python sons.py"""
import os, wave, numpy as np
R=os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),'sons'); os.makedirs(R,exist_ok=True)
F=32000; D=64; N=F*D; t=np.arange(N)/F; g=np.random.default_rng(7)
def ecrire(n,x):
    x=x/np.abs(x).max()*.8
    with wave.open(os.path.join(R,n),'wb') as w: w.setnchannels(2); w.setsampwidth(2); w.setframerate(F); w.writeframes((x.T*32767).astype('<i2').tobytes())
def bruit(bas,haut,n):
    f=np.fft.rfftfreq(n,1/F); s=np.exp(-.5*((np.log(np.maximum(f,1))-np.log((bas*haut)**.5))/(np.log(haut/bas)/2))**2)
    return np.fft.irfft(s*np.exp(2j*np.pi*g.random(len(f)))/np.sqrt(np.maximum(f,20)),n)
out=np.zeros((2,N)); ac=[(45,52,57,64,71),(41,53,57,60,67),(48,55,60,64,74),(43,50,59,62,69)]
for i,a in enumerate(ac):
    ph=((t/D-i/4+.5)%1-.5)*4; env=np.where(np.abs(ph)<1,np.cos(ph*np.pi/2)**2,0)
    for m in a:
        for h,v in ((1,1),(2,.30),(3,.10)):
            for c in (0,1):
                for det in (-.14,.09):
                    f=round((440*2**((m-69)/12)*h+det*(1+c*.5)+c*.05)*D)/D; lfo=1+.25*np.sin(2*np.pi*(t*g.integers(2,7)/D+g.random()))
                    out[c]+=np.sin(2*np.pi*(f*t+g.random()))*env*lfo*v/(1+max(0,m-50)*.05)
out/=np.abs(out).max()
for c in (0,1): b=bruit(120,900,N); out[c]+=b/np.abs(b).max()*.16*(1+.5*np.sin(2*np.pi*(3*t/D+c*.3)))
ecrire('ambiance.wav',out)
n=int(F*3.6); u=np.arange(n)/n; e=np.sin(np.pi*u**.75)**2; y=np.zeros((2,n))
for c in (0,1): a=bruit(60,300,n); b=bruit(250,1600,n); y[c]=(a/np.abs(a).max()+b/np.abs(b).max()*.45*np.sin(np.pi*u)**2)*e
ecrire('voyage.wav',y); print('sons ecrits')
