function [t,v,fs,f0] = demo_waveform(noise_rms)
% Synthetic waveform with known disturbances and harmonics.
arguments
    noise_rms (1,1) double {mustBeNonnegative} = 1
end
fs=6400; f0=50; t=(0:fs-1)'/fs;
scale=ones(size(t));
scale(t>=0.25 & t<0.40)=0.65;
scale(t>=0.50 & t<0.65)=1.25;
scale(t>=0.72 & t<0.82)=0.02;
stream=RandStream('mt19937ar','Seed',2026);
v=sqrt(2)*230*scale.*(sin(2*pi*f0*t)+0.03*sin(6*pi*f0*t)+0.01*sin(10*pi*f0*t));
v=v+noise_rms*randn(stream,size(t));
end
