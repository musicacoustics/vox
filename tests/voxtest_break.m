function voxtest_break(voxdir)
%VOXTEST_BREAK  Break and Quit during a calculation (#77)
%   voxtest_break(voxdir) works in voxdir (a copy of VOX/matlab). A timer
%   calls vox('break') or vox('quit') at the beginning of a calculation that
%   would take much longer (see voxbreaktimer):
%   - Fold Calc without and with mass display, Combi, Tract Calc: the
%     calculation stops early, the result is the beginning of a complete
%     calculation (bit-identical), and the matrices in figdata (contact
%     forces, impulses, time, phonovibrogram) have one row per calculated
%     sample
%   - Break is processed within 1 s (the displays, which process it, are
%     updated at most every 0.2 s)
%   - Quit in Fold Calc: no new result
%   - Combi, Break between the check in combicalc and the fold step (put into
%     foldsig.m of this copy): stops after this sample (#89)
%   Run it hidden (see runvoxtests).

global TMAX GRONF Hndl figdata Fs %#ok<GVMIS> VOX is driven through its globals
fprintf('MATLAB %s, Break and Quit in %s\n', version, voxdir);
cd(voxdir);
nfail = 0;
lag = NaN;
vox;
set(Hndl.surfs, 'value', 0);
setgraphics(0);

% complete short runs
yf = calculate(20, 'foldcalc', '');
yc = calculate(20, 'combicalc', '');
yt = calculate(20, 'tractcalc', '');

y = calculate(5000, 'foldcalc', 'break');
checkbreak('Fold Calc', y, yf, 5000);
checkfigdata('Fold Calc', numel(y), false);

setgraphics(1);
y = calculate(5000, 'foldcalc', 'break');
checkbreak('Fold Calc with mass display', y, yf, 5000);
checkfigdata('Fold Calc with mass display', numel(y), true);
setgraphics(0);

y = calculate(5000, 'combicalc', 'break');
checkbreak('Combi', y, yc, 5000);

y = calculate(5000, 'tractcalc', 'break');
checkbreak('Tract Calc', y, yt, 5000);

file = voxoutdir('out_vf_n10000.mat');
before = dir(file);
calculate(5000, 'foldcalc', 'quit');
after = dir(file);
check(sprintf('Quit in Fold Calc: no new result (after %.2f s)', lag), ...
    lag < 1 && before.datenum == after.datenum && before.bytes == after.bytes);

lines = regexp(fileread('foldsig.m'), '\r?\n', 'split');
start = find(startsWith(lines, 'global rho'), 1);
lines = [lines(1:start), {'if ~Infold.flags.ALONE && isequal(Infold.k, 50), vox(''break''); end'}, lines(start+1:end)];
fid = fopen('foldsig.m', 'w');
fprintf(fid, '%s\n', lines{:});
fclose(fid);
clear foldsig
y = calculate(20, 'combicalc', '');
check(sprintf('Combi, Break before the fold step of sample 50: %d samples as in the complete calculation', numel(y)), ...
    numel(y) == 50 && isequal(y, yc(1:50)));

vox('closevox');
if nfail == 0
    fprintf('RESULT PASS Break in Fold Calc, Combi, Tract Calc and Quit\n');
else
    fprintf('RESULT FAIL %d checks failed\n', nfail);
    exit(1);
end

    function setgraphics(on)
        GRONF = on;
        set(Hndl.gronf, 'value', on);
    end

    function y = calculate(ms, action, stopaction)
        TMAX = ms;
        set(Hndl.DurationStr, 'string', num2str(ms));
        vox('refreshDuration', 'strsli');
        lag = NaN;
        if ~isempty(stopaction)
            t = voxbreaktimer(stopaction, @setlag);
            cleanup = onCleanup(@() delete(t));
        end
        evalc('vox(action)');
        y = getfield(get(Hndl.figureNumber, 'UserData'), 'y'); %#ok<GFLD>
    end

    function setlag(value)
        lag = value;
    end

    function checkbreak(label, y, yfull, ms)
        n = min(numel(y), numel(yfull));
        check(sprintf('%s: stopped after %d samples (Break processed after %.2f s)', label, numel(y), lag), ...
            lag < 1 && n > 0 && numel(y) < ms/1000*Fs);
        check(sprintf('%s: the first %d samples as in the complete calculation', label, n), ...
            isequal(y(1:n), yfull(1:n)));
    end

    function checkfigdata(label, n, vibro)
        names = setdiff(fieldnames(figdata), {'OldData', 'vibro'});
        rows = cellfun(@(f) size(figdata.(f), 1), names);
        ok = all(rows == n) && figdata.time(end,1) == n/Fs;
        if vibro
            ok = ok && size(figdata.vibro, 1) == n;
        end
        check(sprintf('%s: %d matrices with %d rows', label, numel(names) + vibro, n), ok);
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
