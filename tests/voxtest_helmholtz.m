function voxtest_helmholtz(voxdir)
%VOXTEST_HELMHOLTZ  Mouth cavity as Helmholtz resonator in the tract editor (#84)
%   voxtest_helmholtz(voxdir) works in voxdir (a copy of VOX/matlab):
%   1. voxhelmholtz: "tune" and "frequency" are inverse, "shape" keeps the
%      volume, the acoustic mass of the neck and the length of the tract
%   2. voxtracttransfer with a resonator: behind a very thin tube the maximum
%      is at the calculated resonance frequency (stairs and tubes, both
%      radiation models); resonator and the same resonator as cylinders give
%      the same resonances of /u/ below 1.5 kHz within 8 % (the cavity is
%      3 cm long, as a lumped element about 6 % too high at 1 kHz)
%   3. editor: button, three curves, fields, frequency, search for area,
%      length and volume, "To shape" and "From shape", other vowel, off
%   Run it hidden (see runvoxtests).

global Hndl c rho Xi0 XI %#ok<GVMIS> VOX is driven through its globals
fprintf('MATLAB %s, Helmholtz resonator of the mouth in %s\n', version, voxdir);
cd(voxdir);
nfail = 0;
vox;
set(Hndl.surfs, 'value', 0);

% 1) resonator alone
[radius, spacing] = areadata(13);
H  = voxhelmholtz('fit', radius, spacing);
S  = 1e4*pi*radius.^2;
check(sprintf('/o3/: V %.1f cm^3, l %.1f mm, A %.2f cm^2, %.0f Hz', 1e6*H.volume, 1e3*H.length, 1e4*H.area, ...
    voxhelmholtz('frequency', H, c, 1)), abs(1e6*H.volume - sum(S(29:31))*100*spacing) < 1e-6 && H.back == 28 ...
    && abs(1e4*H.area - 2/sum(1./S(32:33))) < 1e-6);
ok = true;
for radimp = 1:2
    ok = ok && abs(voxhelmholtz('frequency', voxhelmholtz('tune', H, 1700, c, radimp), c, radimp) - 1700) < 1e-6;
end
check('area of the neck for 1700 Hz gives 1700 Hz', ok);
r2 = voxhelmholtz('shape', H, radius, spacing);
H2 = voxhelmholtz('fit', r2, spacing);
check('as cylinders: same length of the tract, volume and mass of the neck', numel(r2) == numel(radius) && ...
    isequal(r2(1:28), radius(1:28)) && abs(H2.volume/H.volume - 1) < 1e-9 ...
    && abs(H2.area/H2.length*H.length/H.area - 1) < 1e-9);
found = true;
for v = 1:24
    [r, s] = areadata(v);
    h = voxhelmholtz('fit', r, s);
    found = found && h.volume > 0 && h.area > 0 && h.back >= 1 && abs((h.back*s + h.cavity + h.length)/(numel(r)*s) - 1) < 1e-9;
end
check('all 24 vowels: back part, cavity and neck give the length of the tract', found);

% 2) resonator at the end of the tract
f = (100:2:4000)';
H = voxhelmholtz('tune', H, 1500, c, 1);
for model = 1:2
    for radimp = 1:2
        if model == 1
            geo = struct('radius', 1e-4, 'spacing', spacing);
            opt = struct('damping', Xi0, 'radimp', radimp, 'c', c, 'rho', rho);
        else
            geo = struct('tubes', [spacing 1e-4 1e-4]);
            opt = struct('damping', XI, 'radimp', radimp, 'c', c, 'rho', rho);
        end
        geo.helmholtz = H;
        [~, k] = max(abs(getfield(voxtracttransfer(geo, f, opt), 'mouth')));
        fH = voxhelmholtz('frequency', H, c, radimp);
        check(sprintf('model %d, radiation %d: maximum at %d Hz, calculated %.0f Hz', model, radimp, f(k), fH), ...
            abs(f(k) - fH) < 0.06*fH);
    end
end
opt = struct('damping', Xi0/10, 'radimp', 1, 'c', c, 'rho', rho);
[radius, spacing] = areadata(2);           % /u/: large cavity, small lips
H   = voxhelmholtz('fit', radius, spacing);
geo = struct('radius', radius(1:H.back), 'spacing', spacing, 'helmholtz', H);
F1  = peaks(f, abs(getfield(voxtracttransfer(geo, f, opt), 'far')));
geo = struct('radius', voxhelmholtz('shape', H, radius, spacing), 'spacing', spacing);
F2  = peaks(f, abs(getfield(voxtracttransfer(geo, f, opt), 'far')));
low = F2 < 1500;
check(sprintf('/u/: resonator %s Hz, as cylinders %s Hz', mat2str(F1(1:2)), mat2str(F2(low))), ...
    sum(low) == 2 && all(abs(F1(1:2) - F2(low)) < 0.08*F2(low)));

% 3) editor
set(Hndl.VOWEL, 'value', 13);
vox('refreshPopup');
set(Hndl.ModTract, 'value', 1);
vox('modtract');
voxtractvary('toggle');
P = voxtractvary('state');
check('without resonator: two curves, fields off', strcmp(get(P.h.withresonator, 'Visible'), 'off') ...
    && strcmp(get(P.h.volume, 'Enable'), 'off') && P.vary == 1);
before = editorradius();
voxtractvary('helmholtz');
P = voxtractvary('state');
check('button: green curve, resonator in the area function, its neck is varied', ...
    strcmp(get(P.h.withresonator, 'Visible'), 'on') && strcmp(get(P.h.arearesonator, 'Visible'), 'on') ...
    && strcmp(get(P.h.volume, 'Enable'), 'on') && P.vary == 2);
set(P.h.volume, 'String', '20');
voxtractvary('resonator');
P = voxtractvary('state');
set(P.h.frequency, 'String', '1600');
voxtractvary('tune');
P = voxtractvary('state');
check(sprintf('fields: V 20 cm^3, 1600 Hz gives A %s cm^2', get(P.h.area, 'String')), abs(P.H.volume - 20e-6) < 1e-12 ...
    && strcmp(get(P.h.frequency, 'String'), '1600') && abs(voxhelmholtz('frequency', P.H, c, 1) - 1600) < 1e-6);
set(P.h.length, 'String', 'x');
voxtractvary('resonator');
P2 = voxtractvary('state');
check('fields: text is ignored', isequal(P2.H, P.H) && ~strcmp(get(P.h.length, 'String'), 'x'));
for vary = 2:4
    voxtractvary('fromshape');
    set(P.h.vary, 'Value', vary);
    voxtractvary('vary');
    start = get(P.h.curvenow, 'YData');
    voxtractvary('find');
    P = voxtractvary('state');
    found = get(P.h.curvenow, 'YData');
    check(sprintf('search %d: %.2f, level %.2f dB (before %.2f, best of the curve %.2f)', vary, P.now, found, ...
        start, max(P.ygrid)), found >= max(P.ygrid) - 0.01 && ~(found < start - 0.01));
end
check('the shape itself is unchanged', isequal(editorradius(), before));

% volumes that no mouth has: possible, marked in red (#100)
voxtractvary('fromshape');
set(P.h.vary, 'Value', 4);
voxtractvary('vary');
P = voxtractvary('state');
black = get(P.h.volume, 'ForegroundColor');
check(sprintf('volume: scale %g to %g cm^3, %.1f cm^3 is not marked', P.lim, P.now), isequal(P.lim, [1 1000]) && ...
    strcmp(get(P.h.unreal, 'Visible'), 'on') && isempty(get(P.h.limitnote, 'String')) ...
    && isequal(get(P.h.unreal, 'XData')', [100 1000 1000 100]));
set(P.h.slider, 'Value', log(500));
voxtractvary('slide');
P = voxtractvary('state');
marked = ~isequal(get(P.h.volume, 'ForegroundColor'), black) && ~isequal(get(P.h.value, 'ForegroundColor'), black) ...
    && isequal(get(P.h.curvenow, 'Color'), P.nowcolors{2}) && contains(get(P.h.limitnote, 'String'), 'not realistic');
fH = voxhelmholtz('frequency', P.H, c, 1);
check(sprintf('volume: %.0f cm^3, resonance %.0f Hz, marked, curve complete', 1e6*P.H.volume, fH), ...
    abs(P.H.volume - 500e-6) < 1e-9 && marked && numel(get(P.h.withresonator, 'YData')) > 100 ...
    && all(isfinite(get(P.h.withresonator, 'YData'))) && numel(P.xgrid) == 61 && abs(P.xgrid(41) - 100) < 1e-9);
voxtractvary('toshape');
P = voxtractvary('state');
check(['"To shape": ' get(P.h.limitnote, 'String')], max(editorradius()) <= 0.04 + 1e-12 ...
    && contains(get(P.h.limitnote, 'String'), '40 mm'));
voxtractvary('original');
set(P.h.volume, 'String', '100');
voxtractvary('resonator');
P = voxtractvary('state');
check('volume: 100 cm^3 is not marked', isequal(get(P.h.volume, 'ForegroundColor'), black) && isempty(get(P.h.limitnote, 'String')));
set(P.h.volume, 'String', '1001');
voxtractvary('resonator');
P = voxtractvary('state');
check('volume: more than 1000 cm^3 is ignored', abs(P.H.volume - 100e-6) < 1e-12 && strcmp(get(P.h.volume, 'String'), '100.0'));
set(P.h.vary, 'Value', 2);
voxtractvary('vary');
P = voxtractvary('state');
check('other property: no red part of the scale', strcmp(get(P.h.unreal, 'Visible'), 'off') && strcmp(get(P.h.unrealslider, 'Visible'), 'off'));

% neck at the maximum: written into the shape, Tract Calc in the same model
voxtractvary('fromshape');
set(P.h.vary, 'Value', 2);
voxtractvary('vary');
voxtractvary('find');
P = voxtractvary('state');
resonator = get(P.h.curvenow, 'YData');
voxtractvary('toshape');
P = voxtractvary('state');
shape = max(20*log10(abs(getfield(voxtracttransfer(struct('radius', editorradius(), 'spacing', P.spacing), ...
    (P.range(1):10:P.range(2))', P.opt), 'far')))) - P.ref;
check(sprintf('"To shape": level %.1f dB, resonator %.1f dB, original 0 dB', shape, resonator), ...
    shape > 3 && abs(shape - resonator) < 3 && isequal(size(editorradius()), size(before)));
voxtractvary('original');
check('"Original shape"', max(abs(editorradius() - before)) < 1e-9);
set(Hndl.TractMod.Mode, 'Value', 2);
areas3('mode');
P = voxtractvary('state');
y = get(P.h.withresonator, 'YData');
check('tube model with resonator', P.tubes && numel(y) > 100 && all(isfinite(y)));
set(Hndl.TractMod.Mode, 'Value', 1);
areas3('mode');
set(Hndl.VOWEL, 'value', 22);
vox('refreshPopup');
P = voxtractvary('state');
check(sprintf('other vowel: resonator of the new shape, back part %d cylinders', P.H.back), ...
    isequal(P.H, voxhelmholtz('fit', areadata(22), P.spacing)));
voxtractvary('helmholtz');
P = voxtractvary('state');
check('button again: off, lip opening is varied', isempty(P.H) && P.vary == 1 ...
    && strcmp(get(P.h.withresonator, 'Visible'), 'off') && strcmp(get(P.h.arearesonator, 'Visible'), 'off'));

vox('closevox');
if nfail == 0
    fprintf('RESULT PASS Helmholtz resonator: frequency, transfer function, fields, search, to and from the shape\n');
else
    fprintf('RESULT FAIL %d checks failed\n', nfail);
    exit(1);
end

    function r = editorradius()
        r = getfield(get(Hndl.figureNumber, 'UserData'), 'radius');
        r = r(:);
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

function F = peaks(f, L)
k = find(L(2:end-1) > L(1:end-2) & L(2:end-1) >= L(3:end)) + 1;
F = f(k).';
end
