function voxtest_yydata(voxdir)
%VOXTEST_YYDATA  Swedish /yy/ from published MRI and X-ray data (#86)
%   voxtest_yydata(voxdir) works in voxdir (a copy of VOX/matlab):
%   1. menu: one entry per vowel of areadata, the last three are y1 to y3; the
%      two characters that name the result files occur only once
%   2. areadata: length, volume and lips of the published data
%   3. resonances of the stairs model against the published ones: MRI against
%      the formants of the same speaker (F2 within 3 %, F3 within 8 %), X-ray
%      against the formants Fant calculated from the original (within 8 %);
%      F1 is not compared, the walls of the model are rigid
%   4. Tract Calc (stairs, tubes), Combi and the panel "Resonances" with the
%      new vowels: finite signals, the marked resonance is the second one
%   5. choosing a vowel again after the calculations: its own result and its
%      own area function (all three had the same file, out_styy.mat)
%   Run it hidden (see runvoxtests).

global TMAX Hndl c rho Xi0 %#ok<GVMIS> VOX is driven through its globals
fprintf('MATLAB %s, Swedish /yy/ from published data in %s\n', version, voxdir);
cd(voxdir);
nfail = 0;
vox;
set(Hndl.surfs, 'value', 0);

% 1) menu
names = cellstr(get(Hndl.VOWEL, 'String'));
sizes = arrayfun(@(v) numel(areadata(v)), 1:numel(names));
check(sprintf('menu: %d vowels, the last: %s', numel(names), strjoin(names(end-2:end).', ', ')), ...
    numel(names) == 24 && all(sizes > 0) && isequal(names(22:24), {'/y1/ (ny, est.)'; '/y2/ (ny, MRI)'; '/y3/ (ny, X-ray)'}));
short = cellfun(@(s) s(2:3), names, 'UniformOutput', false);
check(sprintf('names of the result files: %d for %d vowels', numel(unique(short)), numel(names)), numel(unique(short)) == numel(names));

% 2) and 3) data
%       length [cm], volume [cm^3], lips [cm^2], F2 and F3 [Hz], tolerance
want = {23, 18.40, 38.3, 1.16, [2089 2483], [0.03 0.08]
        24, 19.00, 76.9, 4.37, [1800 2665], [0.08 0.08]};
fine = (100:2:4500)';
for k = 1:2
    [v, len, vol, lips, F, tol] = want{k, :};
    [r, spacing] = areadata(v);
    A = 1e4*pi*r(:).^2;
    check(sprintf('%s: length %.2f cm, volume %.1f cm^3, lips %.2f cm^2', names{v}, 100*numel(r)*spacing, 100*spacing*sum(A), A(end)), ...
        abs(100*numel(r)*spacing - len) < 0.2 && abs(100*spacing*sum(A)/vol - 1) < 0.03 && abs(A(end) - lips) < 0.01);
    T = voxtracttransfer(struct('radius', r(:), 'spacing', spacing), fine, struct('damping', Xi0/10, 'radimp', 1, 'c', c, 'rho', rho));
    L = abs(T.far);
    p = fine(find(L(2:end-1) > L(1:end-2) & L(2:end-1) > L(3:end)) + 1).';
    check(sprintf('%s: resonances %s Hz, published F2 and F3 %s Hz', names{v}, mat2str(p), mat2str(F)), ...
        numel(p) >= 3 && all(abs(p(2:3)./F - 1) < tol));
end

% 4) in the program
for v = 23:24
    set(Hndl.VOWEL, 'value', v);
    vox('refreshPopup');
    for mode = [2 1]
        set(Hndl.TractCalcMode, 'value', mode);
        vox('tractcalcmode');
        duration(20);
        vox('tractcalc');
        d = get(Hndl.figureNumber, 'UserData');
        check(sprintf('%s: Tract Calc in mode %d, %d samples', names{v}, mode, numel(d.y)), all(isfinite(d.y(:))) && any(d.y(:)));
    end
    duration(10);
    evalc('vox(''combicalc'')');
    d = get(Hndl.figureNumber, 'UserData');
    check(sprintf('%s: Combi, %d samples at %g Hz', names{v}, numel(d.y), d.Fs), all(isfinite(d.y)) && any(d.y) && d.Fs == 22050);
    set(Hndl.ModTract, 'value', 1);
    vox('modtract');
    set(findobj(Hndl.ModTractFig, 'String', 'Resonances'), 'Value', 1);
    voxtractvary('toggle');
    S = voxtractvary('state');
    f0 = get(S.h.peak, 'XData');
    L0 = get(S.h.peak, 'YData');
    voxtractvary('find');
    S = voxtractvary('state');
    check(sprintf('%s: marked %.0f Hz; best lip opening %.2f cm^2: %.0f Hz, %+.1f dB', names{v}, f0, S.now, ...
        get(S.h.peak, 'XData'), get(S.h.peak, 'YData')), abs(f0/want{v-22, 5}(1) - 1) < 0.08 && get(S.h.peak, 'YData') >= L0);
    set(Hndl.ModTract, 'value', 0);
    vox('modtract');
end

% 5) every vowel with its own result and shape
duration(5);
for value = [2 4]                    % Tract Calc, Combi
    set(Hndl.INPUT, 'value', value);
    vox('input');
    r = cell(1, 3);
    for pass = 1:2
        for v = 22:24
            set(Hndl.VOWEL, 'value', v);
            vox('refreshPopup');
            d = get(Hndl.figureNumber, 'UserData');
            own = isequal(d.radius(:), reshape(areadata(v), [], 1));
            if pass == 1
                if value == 2
                    vox('tractcalc');
                else
                    evalc('vox(''combicalc'')');
                end
                d = get(Hndl.figureNumber, 'UserData');
                r{v-21} = d.y;
            else
                own = own && isequal(d.y, r{v-21});
            end
            check(sprintf('%s: input %d, pass %d: own area function and result (%s)', names{v}, value, pass, d.filename), own);
        end
    end
    check('the three results are different', ~isequal(r{1}, r{2}) && ~isequal(r{2}, r{3}) && ~isequal(r{1}, r{3}));
end

vox('closevox');
if nfail == 0
    fprintf('RESULT PASS Swedish /yy/ from MRI and X-ray data: menu, resonances, Tract Calc, Combi, tract editor, own results\n');
else
    fprintf('RESULT FAIL %d checks failed\n', nfail);
    exit(1);
end

    function duration(ms)
        TMAX = ms;
        set(Hndl.DurationStr, 'string', num2str(ms));
        vox('refreshDuration', 'strsli');
    end
    function check(label, ok)
        if ok
            fprintf('%-110s ok\n', label);
        else
            fprintf('%-110s FAILED\n', label);
            nfail = nfail + 1;
        end
    end
end
