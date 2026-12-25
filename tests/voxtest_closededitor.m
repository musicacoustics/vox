function voxtest_closededitor(voxdir)
%VOXTEST_CLOSEDEDITOR  Choose a vowel after closing the tract editor (#88)
%   voxtest_closededitor(voxdir) works in voxdir (a copy of VOX/matlab):
%   the tract editor (switch "m.") is closed with the X of its window; then
%   another vowel is chosen: no error, the switch is off, the stored result
%   of the vowel is loaded with its own area function. With the editor open
%   the switch stays on.
%   Run it hidden (see runvoxtests).

global TMAX Hndl SD_NAMES %#ok<GVMIS> VOX is driven through its globals
fprintf('MATLAB %s, closed tract editor in %s\n', version, voxdir);
cd(voxdir);
nfail = 0;
vox;
set(Hndl.surfs, 'value', 0);
TMAX = 5;
set(Hndl.DurationStr, 'string', '5');
vox('refreshDuration', 'strsli');
choose(5);
vox('tractcalc');
stored = get(Hndl.figureNumber, 'UserData');

for mode = 1:2   % stairs, tubes
    set(Hndl.TractCalcMode, 'value', mode);
    vox('tractcalcmode');
    choose(3);
    set(Hndl.ModTract, 'value', 1);
    vox('modtract');
    choose(4);
    check(sprintf('mode %d, editor open: the switch stays on', mode), ...
        get(Hndl.ModTract, 'value') == 1 && isequal(SD_NAMES(2, 1:5), 'out_m'));
    close(Hndl.ModTractFig);
    areas3('refresh');   % as from a control file or the batch mode
    try
        choose(5);
        message = 'no error';
    catch err
        message = err.message;
    end
    d = get(Hndl.figureNumber, 'UserData');
    check(sprintf('mode %d, editor closed: %s, switch off, own area function', mode, message), strcmp(message, 'no error') ...
        && get(Hndl.ModTract, 'value') == 0 && ~isequal(SD_NAMES(2, 1:5), 'out_m') ...
        && isequal(d.radius(:), reshape(areadata(5), [], 1)));
    if mode == 1
        check('stored result loaded', isequal(d.y, stored.y));
    end
end

vox('closevox');
if nfail == 0
    fprintf('RESULT PASS vowel after closing the tract editor: no error, switch off, stored result\n');
else
    fprintf('RESULT FAIL %d checks failed\n', nfail);
    exit(1);
end

    function choose(v)
        set(Hndl.VOWEL, 'value', v);
        vox('refreshPopup');
    end

    function check(label, ok)
        if ok
            fprintf('%-100s ok\n', label);
        else
            fprintf('%-100s FAILED\n', label);
            nfail = nfail + 1;
        end
    end
end
