function voxtest_wideglottis(voxdir)
%VOXTEST_WIDEGLOTTIS  Fold Calc and Combi with a wide glottis give real results (#107)
%   voxtest_wideglottis(voxdir) works in voxdir (a copy of VOX/matlab):
%   rest width 250 and 500 um, pressure 800 and -800 Pa, 20 ms Fold Calc,
%   and Combi 10 ms with 500 um. Neighbouring masses are pushed together
%   there, their tension is negative; dampforc took its root, and all
%   following samples were complex.
%   Run it hidden (see runvoxtests).

global GRONF GRON Hndl Infold TMAX %#ok<GVMIS,NUSED> VOX is driven through its globals
fprintf('MATLAB %s, wide glottis in %s\n', version, voxdir);
cd(voxdir);
nfail = 0;
here = fileparts(mfilename('fullpath'));
warning('off', 'MATLAB:dispatcher:nameConflict');
addpath(fullfile(here, 'stubs')); rehash;

vox;
GRONF = 0; GRON = 0; set([Hndl.gronf Hndl.gron], 'Value', 0);
TMAX = 20; vox('refreshDuration', 'strsli');
for width = [250 500]
    for pressure = [800 -800]
        setfolds(width, pressure);
        vox('foldcalc');
        check(sprintf('Fold Calc, %d um, %d Pa', width, pressure), pressure);
    end
end
TMAX = 10; vox('refreshDuration', 'strsli');
setfolds(500, 800);
vox('combicalc');
check('Combi, 500 um, 800 Pa', 0);

if nfail == 0
    disp('RESULT PASS wide glottis: Fold Calc and Combi real and finite');
else
    fprintf('RESULT FAIL %d of 5 runs\n', nfail);
end

    function setfolds(width, pressure)
        Infold.w0lp = [width 0 0];   Infold.w0rp = [width 0 0];
        Infold.wmaxla = [width 0 0]; Infold.wmaxra = [width 0 0];
        Infold.ptg = pressure; vox('refreshptg', 'strsli');
    end
    function check(name, direction)
        y  = getfield(get(Hndl.figureNumber, 'UserData'), 'y'); %#ok<GFLD>
        ok = isreal(y) && all(isfinite(y)) && any(y ~= 0) && direction*mean(y) >= 0;
        words = {'FAILED', 'ok'};
        fprintf('%-6s %s: %d samples, %d complex, %d not finite, mean %.3g\n', words{1 + ok}, name, ...
            numel(y), nnz(imag(y)), nnz(~isfinite(y)), mean(real(y)));
        nfail = nfail + ~ok;
    end
end
