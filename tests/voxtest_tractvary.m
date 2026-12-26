function voxtest_tractvary(voxdir)
%VOXTEST_TRACTVARY  Resonances in the tract editor: lip opening, search (#82)
%   voxtest_tractvary(voxdir) works in voxdir (a copy of VOX/matlab):
%   1. voxtracttransfer: stairs equal to the spectrum of Tract Calc for two
%      vowels, for /a/ with both radiation models; cones equal to the result of ctim2
%      (formants within 1.5 %, median of the level within 0.5 dB)
%   2. vowel 22 /yy/ (estimated): resonances 2 to 4 within 2 % of the
%      published formants of the Swedish /y:/
%   3. editor: "Resonances" opens the panel and closes it again without
%      traces; model of the editor = model of the main window; room for the
%      panel also in a large window, controls in front of their frame (#101)
%   4. lip opening by slider and field: only the lips change, line and
%      curves follow, values outside the scale are limited
%   5. "Find maximum": no lip opening of a fine scan is better, for all aims,
%      stairs and tubes; "Original shape" returns to the data of the vowel
%   6. Tract Calc at the maximum gives the calculated level
%   7. another vowel and Combi with the open panel
%   Run it hidden (see runvoxtests).

global TMAX Hndl c rho Xi0 %#ok<GVMIS> VOX is driven through its globals
fprintf('MATLAB %s, resonances in the tract editor in %s\n', version, voxdir);
cd(voxdir);
nfail = 0;
vox;
set(Hndl.surfs, 'value', 0);
f = (100:20:4500)';

% 1) frequency domain against the time loops
for v = [3 11]
    choose(v);
    for radimp = 1:1+(v == 3)
        d = get(Hndl.figureNumber, 'UserData');
        d.properties.radimp = radimp;
        set(Hndl.figureNumber, 'UserData', d);
        r = tractcalc(40);
        T = voxtracttransfer(struct('radius', r.radius, 'spacing', r.spacing), f, options(Xi0, radimp));
        Y = spectrum(r.y, r.Fs, f);
        dev = max(abs(Y - T.mouth)./abs(Y));
        check(sprintf('vowel %d, radiation %d: spectrum of Tract Calc, deviation %.1e', v, radimp, dev), dev < 1e-5);   % rest after 40 ms
    end
end
tubes = [0.0714 0.0038 0.0030; 0.1032 0.0030 0.0127];
[y, ~, P] = ctim2(tubes, 200, 0.135, 0, [], 0, [], [], 1);
fine = (100:2:4500)';
Y = abs(spectrum(y, P.out.Fs, fine)./sinc(fine/P.out.Fs).^2)*rho*c;
T = voxtracttransfer(struct('tubes', tubes), fine, options(0.135, 1));
Fy = peaks(fine, Y);
Ft = peaks(fine, abs(T.mouth));
dB = median(abs(20*log10(Y./abs(T.mouth))));
check(sprintf('cones: formants %s Hz, ctim2 %s Hz, level %.2f dB', mat2str(Ft), mat2str(Fy), dB), ...
    numel(Fy) == numel(Ft) && all(abs(Fy - Ft) < 0.015*Fy) && dB < 0.5);

% 2) estimated vowel
[radius, spacing] = areadata(22);
F = peaks(fine, abs(getfield(voxtracttransfer(struct('radius', radius, 'spacing', spacing), fine, options(Xi0/10, 1)), 'far')));
check(sprintf('/yy/: resonances %s Hz, published 260 2060 2675 3310', mat2str(F)), ...
    numel(F) >= 4 && all(abs(F(2:4) - [2060 2675 3310]) < 0.02*[2060 2675 3310]));

% 3) panel
choose(13);
set(Hndl.ModTract, 'value', 1);
vox('modtract');
fig  = Hndl.ModTractFig;
drawnow; pause(1);            % window is there, as for a user
pos0 = get(fig, 'Position');
n0   = numel(findall(fig));   % objects
front0 = get(allchild(fig), 'Tag');   % from the front to the back
check('editor completely on the screen', pos0(2) >= 0 && sum(pos0([2 4])) <= 1);
check('editor opens with the model of the main window', get(Hndl.TractMod.Mode, 'Value') == 1);
voxtractvary('toggle');
S = voxtractvary('state');
check('panel open, all controls of the editor still there', ~isempty(S) && ...
    ~isempty(findobj('Tag', 'radius')) && ~isempty(findobj('Tag', 'defaults')));
voxtractvary('toggle');
check('panel closed: size and number of objects as before', isempty(voxtractvary('state')) && ...
    max(abs(get(fig, 'Position') - pos0)) < 0.01 && numel(findall(fig)) == n0);
check('panel closed: no control behind the frame', isequal(get(allchild(fig), 'Tag'), front0));
large = [0.1 0.05 0.8 0.88];
set(fig, 'Position', large);
drawnow; pause(1);
voxtractvary('toggle');
S = voxtractvary('state');
right = get(S.h.right, 'Position');
pos = get(fig, 'Position');
check(sprintf('large window: panel has %.0f %% of the width, height %.2f (before %.2f)', 100*right(3), pos(4), large(4)), ...
    right(3) > 0.4 && pos(4) >= large(4) - 0.01);
voxtractvary('toggle');
check('large window: size as before', max(abs(get(fig, 'Position') - large)) < 0.01);
set(fig, 'Position', pos0);
drawnow; pause(1);
voxtractvary('toggle');

% 4) lip opening
orig = areadata(13);
S = voxtractvary('state');
set(S.h.slider, 'Value', log(3));
voxtractvary('slide');
[okshape, okline] = shape(3);
check('slider: lip opening 3 cm^2, only the last 1 cm changed', okshape);
check('slider: line of the area function follows', okline);
set(S.h.value, 'String', '1.5');
voxtractvary('value');
[okshape, okline] = shape(1.5);
check('field: lip opening 1.5 cm^2, line follows', okshape && okline);
set(S.h.value, 'String', '500');
voxtractvary('value');
r = editorradius();
check('field: limited to the scale, radius at most 40 mm', max(r) <= 0.0401);
set(S.h.value, 'String', 'abc');
voxtractvary('value');
check('field: text is ignored', isequal(editorradius(), r) && ~strcmp(get(S.h.value, 'String'), 'abc'));

% 5) search
for model = 1:2
    set(Hndl.TractMod.Mode, 'Value', model);
    areas3('mode');
    for aim = 1:3
        voxtractvary('original');
        set(S.h.aim, 'Value', aim);
        set(S.h.target, 'String', '1600');
        voxtractvary('range');
        S = voxtractvary('state');
        before = get(S.h.curvenow, 'YData');
        voxtractvary('find');
        S = voxtractvary('state');
        found = get(S.h.curvenow, 'YData');
        check(sprintf('model %d, aim %d: %.2f cm^2, value %.2f (original %.2f, best of the curve %.2f)', ...
            model, aim, S.now, found, before, max(S.ygrid)), found >= max(S.ygrid) - 0.01 && ~(found < before - 0.01));
    end
end
set(Hndl.TractMod.Mode, 'Value', 1);
areas3('mode');
set(S.h.aim, 'Value', 1);
voxtractvary('range');
voxtractvary('original');
check('"Original shape": data of the vowel', max(abs(editorradius() - orig(:))) < 1e-9);

% 6) Tract Calc at the maximum
r0 = tractcalc(40);
voxtractvary('find');
S  = voxtractvary('state');
r1 = tractcalc(40);
T  = voxtracttransfer(struct('radius', [r0.radius(:) r1.radius(:)], 'spacing', r1.spacing), f, options(Xi0, 1));
dev = max(abs(spectrum(r1.y, r1.Fs, f)./spectrum(r0.y, r0.Fs, f) - T.mouth(:,2)./T.mouth(:,1)));
check(sprintf('Tract Calc uses the shape found (%.2f cm^2), deviation %.1e', S.now, dev), ...
    dev < 1e-4 && abs(S.now - 2.7) < 0.1 && max(abs(r1.radius(:) - r0.radius(:))) > 0.001);

% 7) other vowel, Combi
choose(22);
S = voxtractvary('state');
check(sprintf('other vowel: %d cylinders, range %s Hz', numel(S.original), mat2str(S.range)), ...
    numel(S.original) == numel(areadata(22)) && isequal(S.radius, S.original) && S.range(1) < 2060 && S.range(2) > 2060);
check(sprintf('/yy/: marked is the second resonance, %.0f Hz', get(S.h.peak, 'XData')), abs(get(S.h.peak, 'XData') - 2080) < 40);
set(Hndl.INPUT, 'value', 4);
vox('input');
TMAX = 10;
set(Hndl.DurationStr, 'string', '10');
vox('refreshDuration', 'strsli');
evalc('vox(''combicalc'')');
d = get(Hndl.figureNumber, 'UserData');
check(sprintf('Combi with the open panel: %d samples at %g Hz', numel(d.y), d.Fs), all(isfinite(d.y)) && any(d.y));
set(Hndl.ModTract, 'value', 0);
vox('modtract');
check('editor closed', ~any(ishghandle(fig)) && isempty(voxtractvary('state')));

vox('closevox');
if nfail == 0
    fprintf('RESULT PASS resonances in the tract editor: transfer function as Tract Calc, lip opening, search, estimated /yy/\n');
else
    fprintf('RESULT FAIL %d checks failed\n', nfail);
    exit(1);
end

    function choose(vowel)
        set(Hndl.VOWEL, 'value', vowel);
        vox('refreshPopup');
    end
    function r = tractcalc(ms)
        TMAX = ms;
        set(Hndl.DurationStr, 'string', num2str(ms));
        vox('refreshDuration', 'strsli');
        vox('tractcalc');
        r = get(Hndl.figureNumber, 'UserData');
    end
    function o = options(damping, radimp)
        o = struct('damping', damping, 'radimp', radimp, 'c', c, 'rho', rho);
    end
    function r = editorradius()
        r = getfield(get(Hndl.figureNumber, 'UserData'), 'radius');
        r = r(:);
    end
    function [ok, okline] = shape(area)
        rr = editorradius();
        n  = numel(orig);
        ok = isequal(rr(1:n-2), orig(1:n-2).') && abs(1e4*pi*rr(n)^2 - area) < 0.01 ...
            && abs(rr(n-1)/rr(n) - orig(n-1)/orig(n)) < 1e-9;
        l  = findobj(Hndl.TractMod.areafunc, 'Type', 'line');
        yy = get(l(end), 'YData');
        okline = max(abs(yy(1:2:2*n-1).' - 1000*rr)) < 1e-6;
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

function Y = spectrum(y, Fs, f)
Y = exp(-2j*pi*f*(0:numel(y)-1)/Fs)*y(:);
end

function F = peaks(f, L)
k = find(L(2:end-1) > L(1:end-2) & L(2:end-1) >= L(3:end)) + 1;
F = f(k).';
end
