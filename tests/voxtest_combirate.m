function voxtest_combirate(voxdir)
%VOXTEST_COMBIRATE  Combi with stairs for vowels with other segment lengths
%   voxtest_combirate(voxdir) works in voxdir (a copy of VOX/matlab):
%   1. voxcombirate: suitable sample frequencies stay, others are replaced by
%      the nearest whole number that fits
%   2. Combi for the first vowel, /o1/ (11), vowel 15 and the first vowel again:
%      no error (#79), the field shows the sample frequency, finite signal,
%      result with this sample frequency; the first vowel gives the same
%      signal before and after the change
%   Run it hidden (see runvoxtests).

global TMAX Fs Hndl %#ok<GVMIS> VOX is driven through its globals
fprintf('MATLAB %s, sample frequency of Combi in %s\n', version, voxdir);
cd(voxdir);
nfail = 0;

in   = [1 22050; 10 44100; 11 22050; 11 22601; 14 44100; 15 22050; 1 22601; 1 39163];
want = [22050 4; 44100 2; 22601 3; 22601 3; 67803 1; 39163 3; 22050 4; 44100 2];
got  = zeros(size(want));
for k = 1:size(in, 1)
    [got(k, 1), got(k, 2)] = voxcombirate(in(k, 1), in(k, 2));
end
check('suitable frequencies stay, others get the nearest suitable one', isequal(got, want));

vox;
set(Hndl.surfs, 'value', 0);
set(Hndl.TractCalcMode, 'value', 1);
vox('tractcalcmode');
first = calculate(1, 22050);
calculate(11, 22601);
calculate(15, 39163);
again = calculate(1, 22050);
check('first vowel: same signal after the change of the frequency', isequal(first, again));

vox('closevox');
if nfail == 0
    fprintf('RESULT PASS Combi with stairs sets the sample frequency for vowels 1, 11 and 15\n');
else
    fprintf('RESULT FAIL %d checks failed\n', nfail);
    exit(1);
end

    function y = calculate(vowel, rate)
        set(Hndl.VOWEL, 'value', vowel);
        vox('refreshPopup');
        TMAX = 10;
        set(Hndl.DurationStr, 'string', '10');
        vox('refreshDuration', 'strsli');
        evalc('vox(''combicalc'')');
        d = get(Hndl.figureNumber, 'UserData');
        y = d.y;
        check(sprintf('vowel %d: %d samples at %g Hz, largest pressure %.3g Pa', vowel, numel(y), d.Fs, max(abs(y))), ...
            Fs == rate && d.Fs == rate && str2double(get(Hndl.FsStr, 'String')) == rate ...
            && numel(y) == ceil(0.01*rate) && all(isfinite(y)) && any(y ~= 0));
    end

    function check(label, ok)
        if ok
            fprintf('%-90s ok\n', label);
        else
            fprintf('%-90s FAILED\n', label);
            nfail = nfail + 1;
        end
    end
end
