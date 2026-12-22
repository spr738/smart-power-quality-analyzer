function result = analyze_power_quality(v, fs, f0, nominal)
% Analyze a uniformly sampled single-phase voltage waveform.
arguments
    v (:,1) double {mustBeFinite, mustBeNonempty}
    fs (1,1) double {mustBePositive, mustBeFinite}
    f0 (1,1) double {mustBePositive, mustBeFinite}
    nominal (1,1) double {mustBePositive, mustBeFinite} = 230
end
if fs <= 2*10*f0
    error('PQ:SampleRate','Sample rate must exceed the tenth harmonic Nyquist rate.');
end
n = round(fs/f0);
if numel(v) < 10*n
    error('PQ:Length','At least ten cycles are required.');
end
% Causal one-cycle RMS, indexed by the final sample of each window.
s = [0; cumsum(v.^2)];
rmsV = sqrt(max(0,(s(n+1:end)-s(1:end-n))/n));
t = ((n:numel(v))'-1)/fs;
% Initialize from the first three cycles, bounded to the nominal range.
initial = median(rmsV(1:min(2*n,numel(rmsV))));
reference = min(1.05*nominal,max(0.95*nominal,initial));
ref = zeros(size(rmsV)); state = zeros(size(rmsV));
alpha = 1-exp(-1/(fs*2));
for k=1:numel(rmsV)
    ref(k)=reference;
    ratio=rmsV(k)/reference;
    if ratio < 0.10
        state(k)=3;
    elseif ratio < 0.90
        state(k)=1;
    elseif ratio > 1.10
        state(k)=2;
    else
        % Adapt only in the healthy band and limit drift from nominal.
        reference=reference+alpha*(rmsV(k)-reference);
        reference=min(1.05*nominal,max(0.95*nominal,reference));
    end
end
% Keep events lasting at least half a cycle.
edges=[1; find(diff(state)~=0)+1; numel(state)+1];
events=struct('type',{},'start_s',{},'duration_s',{},'min_pu',{},'max_pu',{});
labels={'sag','swell','interruption'};
for j=1:numel(edges)-1
    a=edges(j); b=edges(j+1)-1; kind=state(a);
    if kind~=0 && (b-a+1)>=ceil(n/2)
        pu=rmsV(a:b)./ref(a:b);
        events(end+1)=struct('type',labels{kind},'start_s',t(a), ...
            'duration_s',(b-a+1)/fs,'min_pu',min(pu),'max_pu',max(pu)); %#ok<AGROW>
    end
end
% Windowed FFT of the final ten cycles. Integrate nearby bins per harmonic.
segment=v(end-10*n+1:end); segment=segment-mean(segment);
L=numel(segment); w=0.5-0.5*cos(2*pi*(0:L-1)'/(L-1));
spectrum=abs(fft(segment.*w));
freq=(0:floor(L/2))'*fs/L;
power=spectrum(1:numel(freq)).^2;
energy=zeros(10,1);
for h=1:10
    [~,center]=min(abs(freq-h*f0));
    idx=max(1,center-2):min(numel(freq),center+2);
    energy(h)=sum(power(idx));
end
if energy(1)<=eps(max(1,sum(power)))
    thd=NaN;
else
    thd=100*sqrt(sum(energy(2:end))/energy(1));
end
result=struct('time',t,'rms',rmsV,'reference',ref,'state',state, ...
    'events',events,'frequency',freq,'spectrum',sqrt(power), ...
    'thd_percent',thd,'window_samples',n);
end
