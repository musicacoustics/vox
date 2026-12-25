function [rate, steps] = voxcombirate(vowel, Fs)
%VOXCOMBIRATE  Sample frequency of Combi that fits the tract model (stairs)
%   [RATE, STEPS] = VOXCOMBIRATE(VOWEL, FS) returns the sample frequency RATE
%   for the vowel with the number VOWEL and the number of STEPS of the tract
%   model per sample. The waves move by one segment per step, so the tract
%   model has its own rate, which depends on the length of the segments, and
%   RATE has to be an integer part of it. RATE is FS if that fits, otherwise
%   the nearest one that does (#79).
%
%   See also combicalc, tractsig, areadata.

if vowel < 11 || vowel >= 22
    tractrate = 88200;
elseif vowel < 15
    tractrate = 67803;
else
    tractrate = 117489;
end
if rem(tractrate, Fs) == 0
    rate = Fs;
else
    rates  = tractrate./(1:floor(tractrate/1000));
    rates  = rates(rates == round(rates));   % whole numbers, for WAV files
    [~, i] = min(abs(log(rates/Fs)));
    rate   = rates(i);
end
steps = tractrate/rate;
end
