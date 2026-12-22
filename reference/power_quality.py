"""Independent standard-library reference for the MATLAB analysis."""
import cmath
import math

def analyze(v, fs, f0=50.0, nominal=230.0):
    if fs <= 20*f0 or f0 <= 0 or nominal <= 0:
        raise ValueError("Invalid sampling or nominal parameters")
    n=round(fs/f0)
    if len(v)<10*n or not all(math.isfinite(x) for x in v):
        raise ValueError("Insufficient or nonfinite samples")
    squares=[x*x for x in v]
    total=sum(squares[:n]); rms=[math.sqrt(total/n)]
    for i in range(n,len(v)):
        total += squares[i]-squares[i-n]
        rms.append(math.sqrt(max(0,total/n)))
    initial=sorted(rms[:2*n])
    ref=min(1.05*nominal,max(0.95*nominal,(initial[(len(initial)-1)//2]+initial[len(initial)//2])/2))
    alpha=1-math.exp(-1/(2*fs))
    states=[]
    for value in rms:
        pu=value/ref
        if pu<0.1: state="interruption"
        elif pu<0.9: state="sag"
        elif pu>1.1: state="swell"
        else:
            state="healthy"
            ref=min(1.05*nominal,max(0.95*nominal,ref+alpha*(value-ref)))
        states.append(state)
    events=[]
    start=0
    for end in range(1,len(states)+1):
        if end==len(states) or states[end]!=states[start]:
            if states[start]!="healthy" and end-start>=math.ceil(n/2):
                events.append((states[start],(start+n-1)/fs,(end-start)/fs))
            start=end
    segment=v[-10*n:]; mean=sum(segment)/len(segment)
    length=len(segment)
    windowed=[(x-mean)*(0.5-0.5*math.cos(2*math.pi*i/(length-1))) for i,x in enumerate(segment)]
    energies=[]
    for harmonic in range(1,11):
        center=round(harmonic*f0*length/fs)
        energy=0.0
        for k in range(max(0,center-2),min(length//2,center+2)+1):
            rot=cmath.exp(-2j*math.pi*k/length); phase=1+0j; acc=0j
            for x in windowed:
                acc+=x*phase; phase*=rot
            energy+=abs(acc)**2
        energies.append(energy)
    thd=100*math.sqrt(sum(energies[1:])/energies[0]) if energies[0]>1e-20 else math.nan
    return events,thd
