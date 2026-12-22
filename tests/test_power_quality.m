function tests = test_power_quality
tests=functiontests(localfunctions);
end
function setupOnce(~)
addpath(fullfile(fileparts(fileparts(mfilename('fullpath'))),'src'));
end
function testDisturbances(tc)
[~,v,fs,f0]=demo_waveform(1);
r=analyze_power_quality(v,fs,f0,230);
types={r.events.type};
verifyTrue(tc,all(ismember({'sag','swell','interruption'},types)));
verifyGreaterThan(tc,numel(r.rms),0);
end
function testHarmonics(tc)
fs=6400; f0=50; t=(0:fs-1)'/fs;
v=sqrt(2)*230*(sin(2*pi*f0*t)+0.03*sin(6*pi*f0*t)+0.01*sin(10*pi*f0*t));
r=analyze_power_quality(v,fs,f0);
verifyEqual(tc,r.thd_percent,100*sqrt(0.03^2+0.01^2),'AbsTol',0.1);
verifyEmpty(tc,r.events);
end
function testNoiseAndInput(tc)
[~,v,fs,f0]=demo_waveform(5);
r=analyze_power_quality(v,fs,f0);
verifyTrue(tc,isfinite(r.thd_percent));
verifyError(tc,@()analyze_power_quality(v(1:20),fs,f0),'PQ:Length');
end
