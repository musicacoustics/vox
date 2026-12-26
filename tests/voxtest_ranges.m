function voxtest_ranges(voxdir)
%VOXTEST_RANGES  Ranges of pressure and stress in the main window, ingressive flow (#104)
%   voxtest_ranges(voxdir) works in voxdir (a copy of VOX/matlab):
%   - voxflow and press with synthetic areas: flow into the lungs is the
%     mirror image of the flow out of the lungs (areas above and below the
%     glottis and the two masses exchanged), real also for small pressures
%   - main window: scale, red bars, notes and colours of subglottal pressure
%     and active stress; numbers beyond the scale, text and an empty field;
%     values of a control file beyond the scale
%   - Fold Calc and Combi with negative pressure: real, finite, flow into
%     the lungs
%   Run it hidden (see runvoxtests).

global GRONF GRON Hndl Infold TMAX %#ok<GVMIS,NUSED> VOX is driven through its globals
fprintf('MATLAB %s, ranges of the main window in %s\n', version, voxdir);
cd(voxdir);
nfail = 0;
here = fileparts(mfilename('fullpath'));
warning('off', 'MATLAB:dispatcher:nameConflict');
addpath(fullfile(here, 'stubs')); rehash;

% 1. flow and pressures: mirror image
av = [2 1 3 4]*1e-6; am = [1 2 3 1.5]*1e-6; as = 0.6e-4; avoc = 0.4e-4;
worst = 0; allreal = true;
for p = [0.01 1 100 800 10000]
    [u1, pv1, pm1] = glottis(p, av, am, as, avoc);
    [u2, pv2, pm2] = glottis(-p, am, av, avoc, as);    % seen from above
    % the pressure in the vocal tract is the reference: shift by p
    worst = max([worst, max(abs(u2 + u1)./abs(u1)), max(abs(pm2 + p - pv1))/p, max(abs(pv2 + p - pm1))/p]);
    allreal = allreal && isreal(u2) && all(u2 < 0) && isreal(pm2) && all(isfinite([u1 pv1 pm1 pv2 pm2]));
end
check(sprintf('flow into the lungs is the mirror image (deviation %.1e)', worst), worst < 1e-9);
check('flow into the lungs is real, finite and negative for every mass', allreal);

% 2. main window
vox;
GRONF = 0; GRON = 0; set([Hndl.gronf Hndl.gron], 'Value', 0);
P = voxrange('pressure'); S = voxrange('stress');
check('scales of the sliders', isequal([get(Hndl.ptg, 'Min') get(Hndl.ptg, 'Max')], P.scale) && ...
    isequal([get(Hndl.tvakt, 'Min') get(Hndl.tvakt, 'Max')], S.scale));
check('red bars: two for the pressure, one for the stress', ...
    numel(findobj(Hndl.figureNumber, 'Tag', 'voxrange_pressure')) == 2 && ...
    numel(findobj(Hndl.figureNumber, 'Tag', 'voxrange_stress')) == 1);
start = Infold.ptg;
type(Hndl.ptgStr, 'refreshptg', '1200');
check('1200 Pa: no note', Infold.ptg == 1200 && get(Hndl.ptg, 'Value') == 1200 && isempty(note('ptg')));
type(Hndl.ptgStr, 'refreshptg', '-800');
check('-800 Pa: ingressive, not marked as beyond physiology', Infold.ptg == -800 && ...
    contains(note('ptg'), 'ingressive') && ~isred(Hndl.ptgStr));
type(Hndl.ptgStr, 'refreshptg', '12000');
check('12000 Pa: beyond physiology, red', Infold.ptg == 12000 && contains(note('ptg'), 'beyond') && isred(Hndl.ptgStr));
type(Hndl.ptgStr, 'refreshptg', '99999');
check('99999 Pa: end of the scale', Infold.ptg == P.scale(2) && strcmp(get(Hndl.ptgStr, 'String'), num2str(P.scale(2))));
type(Hndl.ptgStr, 'refreshptg', '900');
for s = {'abc', '', 'NaN', '[1 2]', '3i'}
    type(Hndl.ptgStr, 'refreshptg', s{1});
    check(sprintf('field "%s": previous value', s{1}), Infold.ptg == 900 && ...
        strcmp(get(Hndl.ptgStr, 'String'), '900') && get(Hndl.ptg, 'Value') == 900);
end
set(Hndl.ptg, 'Value', 1503.7); vox('refreshptg', 'slider');
check('slider: steps of 10 Pa', Infold.ptg == 1500 && strcmp(get(Hndl.ptgStr, 'String'), '1500'));
Infold.ptg = 533.33; vox('refreshptg', 'strsli'); vox('refreshptg', 'slider');
check('slider that has not been moved keeps 533.33 Pa', Infold.ptg == 533.33);
Infold.ptg = 30000; vox('refreshptg', 'strsli');       % as a control file
check('30000 Pa of a control file: used and shown, slider at its end', Infold.ptg == 30000 && ...
    strcmp(get(Hndl.ptgStr, 'String'), '30000') && get(Hndl.ptg, 'Value') == P.scale(2) && isred(Hndl.ptgStr));
prof = voxprofile();
check('parameter profile stores the value, not the slider', prof.PTG == 30000);
type(Hndl.tvaktStr, 'refreshtvakt', '120');
check('120 kPa: inside', Infold.tvakt == 120 && isempty(note('tvakt')) && ~isred(Hndl.tvaktStr));
type(Hndl.tvaktStr, 'refreshtvakt', '400');
check('400 kPa: beyond physiology', Infold.tvakt == 400 && contains(note('tvakt'), 'beyond') && isred(Hndl.tvaktStr));
type(Hndl.tvaktStr, 'refreshtvakt', '-5');
check('-5 kPa: 0', Infold.tvakt == 0);
type(Hndl.tvaktStr, 'refreshtvakt', '40');

% 3. calculations with negative pressure
TMAX = 30; vox('refreshDuration', 'strsli');
type(Hndl.ptgStr, 'refreshptg', '-800');
vox('foldcalc');
y = getfield(get(Hndl.figureNumber, 'UserData'), 'y'); %#ok<GFLD>
check(sprintf('Fold Calc -800 Pa: real, finite, mean %.3g', mean(y)), isreal(y) && all(isfinite(y)) && mean(y) < 0);
vox('combicalc');
y = getfield(get(Hndl.figureNumber, 'UserData'), 'y'); %#ok<GFLD>
check('Combi -800 Pa: real, finite, a signal', isreal(y) && all(isfinite(y)) && any(y ~= 0));
type(Hndl.ptgStr, 'refreshptg', num2str(start));
vox('foldcalc');
y = getfield(get(Hndl.figureNumber, 'UserData'), 'y'); %#ok<GFLD>
check('afterwards Fold Calc with the pressure of the start: flow out of the lungs', isreal(y) && mean(y) > 0);

if nfail == 0
    disp('RESULT PASS ranges of the main window, negative pressure: marks, fields, mirrored flow, Fold Calc, Combi');
else
    fprintf('RESULT FAIL %d checks\n', nfail);
end

    function check(name, ok)
        words = {'FAILED', 'ok'};
        fprintf('%-6s %s\n', words{1 + ok}, name);
        nfail = nfail + ~ok;
    end
    function type(field, action, str)
        set(field, 'String', str);
        vox(action, 'string');
    end
    function s = note(name)
        M = getappdata(Hndl.(name), 'voxrange');
        s = extractAfter(get(M.label, 'String'), strlength(M.text));
    end
    function yes = isred(field)
        c = get(field, 'ForegroundColor');
        yes = c(1) > 0.6 && c(2) < 0.3;
    end
end

function [u, pv, pm] = glottis(p, av, am, sum_as, sum_avoc)
% voxflow and press (scripts) for the pressure p below the glottis
VOC = 0; SUB = 0; ps_gl_ac = 0; pin_gl_ac = 0; pin = 0; ps = p; ps0 = p; %#ok<NASGU>
rho = 1.293; c = 350; z_voc_1 = rho*c/sum_avoc; %#ok<NASGU>
amin = min(av, am); MAXM = numel(av); vc = av == 0; mc = am == 0; %#ok<NASGU>
Infold = struct();
u = []; pv = zeros(1, MAXM); pm = pv;
voxflow;
press;
end
