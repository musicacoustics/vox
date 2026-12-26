function varargout = voxtractvary(action)
%VOXTRACTVARY  Resonances in the tract editor: vary the lips, find the maximum
%   Teaching tool in the window "Design of VT area function" (#82). The
%   button "Resonances" of the editor calls VOXTRACTVARY('toggle') and opens
%   a panel to the right of the area function:
%      - transfer function of the present shape (blue, model as chosen in the
%        editor: stairs or tubes) and of the original data of the vowel
%        (grey, stairs); it follows every change of the shape
%      - slider and field for the lip opening: the last 1 cm of the tract is
%        scaled, as the mouth opening of the control files does
%      - aim of the search over the lip opening, for a range of frequencies:
%        highest level of a maximum, most energy, or strongest maximum at a
%        target frequency; the curve has a gap where the range contains no
%        maximum
%      - lower plot: how loud the resonance is for every value of what is
%        varied (orange: now); its highest point is the best value
%      - "Find maximum" sets the best lip opening, "Play" shows all of them,
%        "Original shape" returns to the data of the vowel
%   The button "Helmholtz" (#84) replaces the mouth cavity and the lips by a
%   Helmholtz resonator at the end of the back part of the tract (green,
%   lumped element, see voxhelmholtz). So three curves can be compared: the
%   original data, the shape in the model of the editor, and the same back
%   part with the resonator.
%      - fields for the volume V of the mouth cavity, the equivalent vocal
%        tract area A at the lips and the length l of the lips (the neck of
%        the resonator); a new value of the resonance frequency changes A
%      - the popup menu "Vary" selects what the slider, the search and
%        "Play" change: the lip opening of the shape, or A, l or V
%   All four properties can be varied far beyond what a mouth can do (#100,
%   limits in voxrange): these parts of the lower plot and of the slider and
%   these values are red, a note tells the physiological range. Without the
%   check mark "beyond physiology" the slider, the search and "Play" keep to
%   the physiological range.
%      - "From shape" takes the resonator from the shape, "To shape" writes
%        it as cylinder and neck into the shape
%   The shape is that of the editor: Tract Calc and Combi use it.
%   Levels: sound pressure in 1 m distance for the same glottal flow,
%   relative to the maximum of the original shape within the range.
%
%   VOXTRACTVARY('update') is called by areas3 after every change; it
%   returns at once if the panel is closed or a calculation runs.
%   S = VOXTRACTVARY('state') returns the state of the panel (for tests).
%
%   See also areas3, voxtracttransfer, voxhelmholtz, voxcontrolapply.

global Hndl CALC %#ok<GVMIS>
if ~isfield(Hndl, 'ModTractFig') || ~any(ishghandle(Hndl.ModTractFig))
    if nargout, varargout{1} = []; end
    return
end
fig = Hndl.ModTractFig;
S   = getappdata(fig, 'voxtractvary');
if strcmp(action, 'state')
    varargout{1} = S;
    return
elseif strcmp(action, 'toggle')
    if isempty(S)
        openpanel(fig);
        voxtractvary('update');
    else
        closepanel(fig, S);
    end
    return
elseif isempty(S)
    return
end

switch action
    case 'update'
        if isequal(CALC, 1) && ~S.user    % areas3('refresh') in a batch run
            return
        end
        update(fig, S);

    case 'slide'                           % while moving: only the changed lines
        setvalue(fig, S, exp(get(S.h.slider, 'Value')), true);

    case 'slider'
        setvalue(fig, S, exp(get(S.h.slider, 'Value')));

    case 'value'
        v = str2double(get(S.h.value, 'String'));
        if isfinite(v) && v > 0
            setvalue(fig, S, min(max(v, S.lim(1)), S.lim(2)));
        else
            set(S.h.value, 'String', sprintf('%.2f', S.now));
        end

    case 'vary'
        S.vary = get(S.h.vary, 'Value');
        S.key  = [];
        if S.vary > 1 && isempty(S.H)      % needs the resonator
            S.H = voxhelmholtz('fit', S.radius, S.spacing);
        end
        update(fig, S);

    case 'helmholtz'                       % on or off
        if isempty(S.H)
            S.H    = voxhelmholtz('fit', S.radius, S.spacing);
            S.vary = 2;                    % its neck is varied and optimised
        else
            S.H    = [];
            S.vary = 1;
        end
        S.key = [];
        update(fig, S);

    case 'fromshape'
        S.H   = voxhelmholtz('fit', S.radius, S.spacing);
        S.key = [];
        update(fig, S);

    case 'toshape'
        data = get(Hndl.figureNumber, 'UserData');
        radius = voxhelmholtz('shape', S.H, S.radius, S.spacing);
        data.radius = reshape(min(radius, 0.04), size(data.radius));
        redraw(fig, S, data);
        if ishghandle(fig) && any(radius > 0.04)   % after the update, which shows its own note
            note = 'shape limited to 40 mm radius';
            if radius(S.H.back+1) > 0.04           % cavity
                note = sprintf('%s: V = %.0f cm³', note, 1e6*pi*0.04^2*sum(radius(S.H.back+1:end) == radius(S.H.back+1))*S.spacing);
            end
            shownote(S, note, true);
        end

    case 'resonator'                       % fields V, l, A
        v = str2double(get([S.h.volume, S.h.length, S.h.area], 'String'));
        limits = vertcat(S.ranges{[4 3 2]});
        limits = vertcat(limits.scale);
        wrong  = find(~(v(:) >= limits(:,1) & v(:) <= limits(:,2)), 1);   % also NaN
        if isempty(wrong)
            S.H.volume = 1e-6*v(1);
            S.H.length = 1e-3*v(2);
            S.H.area   = 1e-4*v(3);
        end
        S.key = [];
        update(fig, S);
        if ~isempty(wrong)
            names = 'VlA';
            units = {S.ranges{4}.unit, S.ranges{3}.unit, S.ranges{2}.unit};
            shownote(S, sprintf('%s: %g to %g %s possible', names(wrong), limits(wrong,:), units{wrong}), true);
        end

    case 'extended'                        % scale beyond the physiological range or not
        S.extended = get(S.h.extended, 'Value') == 1;
        S.key = [];
        update(fig, S);

    case 'tune'                            % field of the frequency
        v = str2double(get(S.h.frequency, 'String'));
        if isfinite(v) && v >= 50 && v <= 5000
            H = voxhelmholtz('tune', S.H, v, S.opt.c, S.opt.radimp);
            if 1e4*H.area <= S.ranges{2}.scale(2) && 1e4*H.area >= S.ranges{2}.scale(1)
                S.H = H;
            end
        end
        S.key = [];
        update(fig, S);

    case {'range', 'aim'}
        r = str2double({get(S.h.from, 'String'), get(S.h.to, 'String'), get(S.h.target, 'String')});
        if all(isfinite(r(1:2))) && r(1) >= 50 && r(2) >= r(1) + 50 && r(2) <= 5000
            S.range = r(1:2);
        end
        if isfinite(r(3)) && r(3) >= 50 && r(3) <= 5000
            S.target = r(3);
        end
        S.aim = get(S.h.aim, 'Value');
        S.key = [];
        update(fig, S);

    case 'find'
        [x, y] = levelcurve(S, S.xgrid);
        [~, k] = max(y);
        if isnan(y(k))                     % no maximum in the range for any value
            return
        end
        lo = log(x(max(k-1, 1)));
        hi = log(x(min(k+1, numel(x))));
        best = exp(fminbnd(@(v) -aimvalue(S, exp(v)), lo, hi, optimset('TolX', 1e-3)));
        if ~(aimvalue(S, best) >= y(k))    % maximum at the end of the scale
            best = x(k);
        end
        setvalue(fig, S, best);

    case 'play'
        now0 = S.now;
        for v = [S.xgrid, fliplr(S.xgrid)]
            if ~ishghandle(fig) || isempty(getappdata(fig, 'voxtractvary'))
                return                     % closed meanwhile
            end
            setvalue(fig, getappdata(fig, 'voxtractvary'), v, true);
            pause(0.02);
        end
        setvalue(fig, getappdata(fig, 'voxtractvary'), now0);

    case 'original'
        data = get(Hndl.figureNumber, 'UserData');
        data.radius = reshape(S.original, size(data.radius));
        redraw(fig, S, data);
end
end

% -------------------------------------------------------------------------
function setvalue(fig, S, value, varargin)
% new value of what is varied, in the unit of the slider
if S.vary == 1
    setlips(fig, S, value, varargin{:});
else
    S.H = withvalue(S, value);
    update(fig, S);
end
end

function H = withvalue(S, value)
% resonator with other values (cm^2, mm or cm^3) of the varied property
H = S.H;
names = {'area', 'length', 'volume'};
units = [1e-4, 1e-3, 1e-6];
H.(names{S.vary-1}) = units(S.vary-1)*value(:).';
end

function setlips(fig, S, lipsarea, fast)
% lip opening [cm^2]: scales the last 1 cm of the shape in the editor
global Hndl %#ok<GVMIS>
data = get(Hndl.figureNumber, 'UserData');
if numel(data.radius) ~= numel(S.radius)
    return                                 % other vowel, not drawn yet
end
data.radius = reshape(withlips(S, lipsarea), size(data.radius));
redraw(fig, S, data, nargin > 3 && fast);
end

function redraw(fig, S, data, fast)
% show a changed shape in the editor; areas3 calls voxtractvary('update').
% fast: only the line of the area function, for movements (stairs)
global Hndl AREA_DAT %#ok<GVMIS>
if nargin > 3 && fast && ~S.tubes
    set(Hndl.figureNumber, 'UserData', data);
    [x, y] = steps(data.radius(:), data.spacing, 1);
    set(AREA_DAT.line, 'XData', x([1:end end]), 'YData', y([1:end end]));   % as areas3
    voxsetchanged(Hndl.TractMod.areafunc, 'YLim', [0 max(y)+1]);
    update(fig, S);
    return
end
S.user = true;
setappdata(fig, 'voxtractvary', S);
data.properties.color = S.color;           % tubes: the same colour while varying
set(Hndl.figureNumber, 'UserData', data);
areas3('refresh');
if ishghandle(fig)
    S = getappdata(fig, 'voxtractvary');
    S.user = false;
    setappdata(fig, 'voxtractvary', S);
end
end

function radius = withlips(S, lipsarea)
% shapes (columns) with the lip openings lipsarea [cm^2]
idx    = lipindex(numel(S.radius), S.spacing);
radius = repmat(S.radius, 1, numel(lipsarea));
radius(idx,:) = min(S.lipform*(sqrt(lipsarea(:).'/pi)/100), 0.04);   % 40 mm as in areas3
end

function idx = lipindex(n, spacing)
idx = n - max(1, round(0.01/spacing)) + 1 : n;   % last 1 cm, as voxcontrolapply
end

% -------------------------------------------------------------------------
function T = transfer(S, radius, f, damping)
% pressure in 1 m for the shapes in the columns of radius, model of the editor
if nargin < 4
    damping = S.opt.damping;
end
opt = S.opt;
opt.damping = damping;
if S.tubes
    T = zeros(numel(f), size(radius, 2));
    for k = 1:size(radius, 2)
        nodes  = areaintpol(radius(:,k), S.maxsegments, S.maxdevlimit);
        geo    = struct('tubes', radiusconvert(radius(:,k), S.spacing, nodes));
        T(:,k) = getfield(voxtracttransfer(geo, f, opt), 'far');
    end
else
    T = getfield(voxtracttransfer(struct('radius', radius, 'spacing', S.spacing), f, opt), 'far');
end
end

function T = transferresonator(S, H, f, damping)
% the same for the back part of the shape with the resonators H (rows)
opt = S.opt;
if nargin > 3
    opt.damping = damping;
end
back = S.radius(1:H.back);
if S.tubes
    nodes = areaintpol(back, S.maxsegments, S.maxdevlimit);
    geo   = struct('tubes', radiusconvert(back, S.spacing, nodes));
else
    geo   = struct('radius', back, 'spacing', S.spacing);
end
geo.helmholtz = H;
T = getfield(voxtracttransfer(geo, f, opt), 'far');
end

function [x, y] = levelcurve(S, x)
% aim of the search over the varied property x
f = (S.range(1):10:S.range(2))';
if S.vary == 1
    T = transfer(S, withlips(S, x), f);
else
    T = transferresonator(S, withvalue(S, x), f);
end
L = 20*log10(abs(T)) - S.ref;
switch S.aim
    case 1                                 % highest level
        y = strongest(f, L);
    case 2                                 % energy, relative to the original
        y = 10*log10(sum(10.^(L/10), 1)) - S.refenergy;
    otherwise                              % distance of the peak to the target
        [~, fp] = strongest(f, L);
        y = -abs(fp - S.target);
end
end

function [level, fp] = strongest(f, L)
% level and frequency of the highest maximum of every column of L; NaN if
% the curve only rises or falls within the range (flank of a resonance
% outside), so that the search stays at the resonances of the range
n     = size(L, 2);
level = nan(1, n);
fp    = level;
top   = L(2:end-1,:) > L(1:end-2,:) & L(2:end-1,:) >= L(3:end,:);
for m = find(any(top, 1))
    k = find(top(:,m)) + 1;
    [level(m), i] = max(L(k,m));
    k = k(i);                              % between the points by a parabola
    fp(m) = f(k) + (f(2) - f(1))/2*(L(k-1,m) - L(k+1,m))/(L(k-1,m) - 2*L(k,m) + L(k+1,m));
end
end

function s = peaktext(level, fp)
if isnan(level)
    s = 'no maximum in the range';
else
    s = sprintf('%.0f Hz, %+.1f dB', fp, level);
end
end

function y = aimvalue(S, x)
[~, y] = levelcurve(S, x);
end

function F = resonances(S, radius)
% resonances below 5 kHz: maxima with small wall losses
% (radius: shape, or resonator at the end of the back part)
f = (100:4:5000)';
if isstruct(radius)
    L = abs(transferresonator(S, radius, f, S.opt.damping/10));
else
    L = abs(transfer(S, radius, f, S.opt.damping/10));
end
k = find(L(2:end-1) > L(1:end-2) & L(2:end-1) >= L(3:end)) + 1;
F = f(k(1:min(4, numel(k)))).';
end

% -------------------------------------------------------------------------
function update(fig, S)
% calculate and draw everything that depends on the shape
global Hndl c rho Xi0 IMPORT %#ok<GVMIS>
data = get(Hndl.figureNumber, 'UserData');
mode = get(Hndl.TractMod.Mode, 'Value');
p    = data.properties;
key  = {data.radius(:), data.spacing, mode, p.damping, p.radimp, p.maxsegments, ...
    p.maxdevlimit, S.range, S.target, S.aim, S.vary, S.H, S.extended};
if isequal(key, S.key)
    return
end
S.key         = key;
S.radius      = data.radius(:);
S.spacing     = data.spacing;
S.tubes       = mode == 2;
S.maxsegments = p.maxsegments;
S.maxdevlimit = p.maxdevlimit;
S.opt         = struct('damping', p.damping, 'radimp', p.radimp, 'c', c, 'rho', rho);
S.color       = p.color;

% original data: area function of the vowel or first one of the import
if isequal(IMPORT, 1) && isfield(data, 'importradius')
    original = data.importradius(1,:).';
else
    original = areadata(get(Hndl.VOWEL, 'value')).';
end
newvowel = ~isequal(original, S.original);
O = S;                                     % the same calculation for the original
O.radius = original;
O.tubes  = false;
if S.tubes
    O.opt.damping = Xi0;                   % loss of the stairs
end
S.original = original;
if newvowel
    if ~isempty(S.H)
        S.H      = voxhelmholtz('fit', S.radius, S.spacing);
        S.key{12} = S.H;
    end
    F = resonances(O, original);
    if numel(F) > 1                        % range around the second resonance
        limits = F(2)*[0.8 1.25];
        if numel(F) > 2                    % not up to the third one
            limits(2) = min(limits(2), (F(2) + F(3))/2);
        end
        S.range  = min(max(50*round(limits/50), 50), 5000);
        S.target = 50*round(F(2)/50);
    end
    S.key{8} = S.range;
    S.key{9} = S.target;
    set(S.h.from, 'String', num2str(S.range(1)));
    set(S.h.to, 'String', num2str(S.range(2)));
    set(S.h.target, 'String', num2str(S.target));
end

% transfer functions
f   = (50:10:5000)';
fr  = (S.range(1):10:S.range(2))';
okey = {original, O.spacing, O.opt, S.range};
if ~isequal(okey, S.originalkey)           % the original changes only with the settings
    S.originalkey = okey;
    Lo = 20*log10(abs(transfer(O, original, fr)));
    S.ref       = strongest(fr, Lo);
    if isnan(S.ref)
        S.ref   = max(Lo);
    end
    S.refenergy = 10*log10(sum(10.^((Lo - S.ref)/10)));
    S.originalres = resonances(O, original);
    set(S.h.original, 'XData', f, 'YData', 20*log10(abs(transfer(O, original, f))) - S.ref);
end
L   = 20*log10(abs(transfer(S, S.radius, f))) - S.ref;
Lr  = 20*log10(abs(transfer(S, S.radius, fr))) - S.ref;
[peak, fpeak] = strongest(fr, Lr);
set(S.h.now, 'XData', f, 'YData', L);
set(S.h.peak, 'XData', fpeak, 'YData', peak);
set(S.h.rangearea, 'XData', S.range([1 2 2 1]), 'YData', [-45 -45 25 25]);
set(S.h.rangetext, 'Position', [S.range(1) + 30, -44, 0]);
set(S.h.title, 'String', ['shape now: ' peaktext(peak, fpeak)]);

% resonator at the end of the back part
on = ~isempty(S.H);
if on
    LH = 20*log10(abs(transferresonator(S, S.H, f))) - S.ref;
    [levelH, fH] = strongest(fr, 20*log10(abs(transferresonator(S, S.H, fr))) - S.ref);
    set(S.h.withresonator, 'XData', f, 'YData', LH);
    set(S.h.title2, 'String', ['with Helmholtz resonator: ' peaktext(levelH, fH)]);
    set(S.h.volume, 'String', sprintf('%.1f', 1e6*S.H.volume));
    set(S.h.length, 'String', sprintf('%.1f', 1e3*S.H.length));
    set(S.h.area, 'String', sprintf('%.2f', 1e4*S.H.area));
    set(S.h.frequency, 'String', sprintf('%.0f', voxhelmholtz('frequency', S.H, c, p.radimp)));
end
voxsetchanged(S.h.withresonator, 'Visible', onoff(on));
voxsetchanged(S.h.title2, 'Visible', onoff(on));
voxsetchanged(S.h.helmholtz, 'Value', double(on));
for h = [S.h.volume, S.h.length, S.h.area, S.h.frequency, S.h.fromshape, S.h.toshape]
    voxsetchanged(h, 'Enable', onoff(on));
end

% lip opening, or property of the resonator: value now, limits
S.lipnow = 1e4*pi*S.radius(end)^2;
idx      = lipindex(numel(S.radius), S.spacing);
if numel(S.lipform) ~= numel(idx) || any(abs(min(S.lipform*S.radius(end), 0.04) - S.radius(idx)) > 1e-9)
    S.lipform = S.radius(idx)/S.radius(end);   % proportions of the lips, kept when wide lips reach 40 mm
end
values   = {S.lipnow};
if on
    values(2:4) = {1e4*S.H.area, 1e3*S.H.length, 1e6*S.H.volume};
end
S.now    = values{S.vary};
R        = S.ranges{S.vary};
if S.extended
    S.lim = R.scale;
else
    S.lim = R.physio;
end
S.xgrid  = exp(linspace(log(S.lim(1)), log(S.lim(2)), 1 + round(20*log10(S.lim(2)/S.lim(1)))));
if S.vary == 1                             % the curve is the same for all values
    fixed = round(withlips(S, 1), 9);
else
    fixed = {S.radius, withvalue(S, 1)};
end
ckey = [{fixed, S.xgrid, S.aim, S.target, mode, S.vary}, S.originalkey, key(4:7)];
if ~isequal(ckey, S.curvekey)
    S.curvekey = ckey;
    [~, S.ygrid] = levelcurve(S, S.xgrid);
    colors = {get(S.h.now, 'Color'), get(S.h.withresonator, 'Color')};
    set(S.h.curve, 'XData', S.xgrid, 'YData', S.ygrid, 'Color', colors{1 + (S.vary > 1)});
end
y    = S.ygrid;
ynow = aimvalue(S, S.now);
set(S.h.curvenow, 'XData', S.now, 'YData', ynow);
labels = {'Level [dB]', 'Energy [dB]', 'Distance [Hz]'};
units  = {'Lip opening [cm^2]', 'Equivalent vocal tract area at the lips, A [cm^2]', ...
    'Equivalent length of the lips, l [mm]', 'Volume of the mouth cavity, V [cm^3]'};
heads  = {'How loud is the resonance for each value?', 'Energy in the search range for each value', ...
    'Distance of the resonance to the target for each value'};
headline = [heads{S.aim} '  \color[rgb]{0.957 0.447 0.188}\bullet now'];
if S.extended
    headline = [headline '  \color[rgb]{0.82 0.13 0.18}\bullet beyond physiology'];
end
voxsetchanged(S.h.curvetitle, 'String', headline);
voxsetchanged(get(S.h.axcurve, 'YLabel'), 'String', labels{S.aim});
voxsetchanged(get(S.h.axcurve, 'XLabel'), 'String', units{S.vary});
if all(isnan(y)), y = 0; end
span = max(max(y) - min(y), 1);
ylimits = [min(y) - 0.05*span, max(y) + 0.1*span];
voxsetchanged(S.h.axcurve, 'XLim', S.lim, 'YLim', ylimits);

% beyond physiology: red parts of the curve and the slider, red values
low  = max(R.physio(1), S.lim(1));
high = min(R.physio(2), S.lim(2));
voxsetchanged(S.h.beyond, 'XData', [S.lim([1 1]) low low; high high S.lim([2 2])].', ...
    'YData', repmat(ylimits([1 2 2 1]).', 1, 2));
part = log([low high]/S.lim(1))/log(S.lim(2)/S.lim(1));   % of the scale
track = @(x) 0.30 + 0.50*(0.045 + 0.91*x); % without arrows and half the handle
bars = [track(0) track(part(1)); track(part(2)) track(1)];
for k = 1:2
    width = bars(k,2) - bars(k,1);
    pos   = get(S.h.sliderbeyond(k), 'Position');
    if width > 1e-3
        voxsetchanged(S.h.sliderbeyond(k), 'Position', [bars(k,1) pos(2) width pos(4)], 'Visible', 'on');
    else
        voxsetchanged(S.h.sliderbeyond(k), 'Visible', 'off');
    end
end
outside  = voxoutside(S.now, R);
nowcolor = S.nowcolors{1 + (outside ~= 0)};
voxsetchanged(S.h.curvenow, 'Color', nowcolor, 'MarkerFaceColor', nowcolor);
voxsetchanged(S.h.value, 'ForegroundColor', S.textcolors{1 + (outside ~= 0)});
if on
    fields = [S.h.area, S.h.length, S.h.volume];
    for k = 1:3
        voxsetchanged(fields(k), 'ForegroundColor', S.textcolors{1 + (voxoutside(values{k+1}, S.ranges{k+1}) ~= 0)});
    end
end
notes = {R.below, sprintf('physiological: %g to %g %s', R.physio, R.unit), R.above};
shownote(S, notes{outside + 2}, outside ~= 0);
set(S.h.slider, 'Min', log(S.lim(1)), 'Max', log(S.lim(2)), ...
    'Value', min(max(log(S.now), log(S.lim(1))), log(S.lim(2))));
set(S.h.value, 'String', sprintf('%.2f', S.now));
voxsetchanged(S.h.vary, 'Value', S.vary);
voxsetchanged(S.h.target, 'Enable', onoff(S.aim == 3));
list = {['original' sprintf('%6d', S.originalres) ' Hz'], ...
    ['now     ' sprintf('%6d', resonances(S, S.radius)) ' Hz']};
if on
    list{3} = ['Helmh.  ' sprintf('%6d', resonances(S, S.H)) ' Hz'];
end
set(S.h.list, 'String', list);

% area function: original data and lips
[xo, yo] = steps(original, S.spacing, 1);
voxsetchanged(S.h.areaoriginal, 'XData', xo, 'YData', yo);
[xl, yl] = steps(S.radius, S.spacing, idx(1));
set(S.h.arealips, 'XData', xl, 'YData', yl);
if on                                      % cavity and neck of the resonator
    x0 = 1000*S.H.back*S.spacing;
    x1 = x0 + 1000*S.H.cavity;
    x2 = x1 + 1000*S.H.length;
    rc = 1000*sqrt(S.H.volume/S.H.cavity/pi);
    rn = 1000*sqrt(S.H.area/pi);
    set(S.h.arearesonator, 'XData', [x0 x0 x1 x1 x2 x2], 'YData', [0 rc rc rn rn 0]);
    limits = [max(1000*numel(S.radius)*S.spacing, x2), max([yo(:); 1000*S.radius; rc; rn]) + 1];
    voxsetchanged(Hndl.TractMod.areafunc, 'XLim', [0 limits(1)], 'YLim', [0 limits(2)]);
end
voxsetchanged(S.h.arearesonator, 'Visible', onoff(on));
setappdata(fig, 'voxtractvary', S);
drawnow limitrate
end

function [x, y] = steps(radius, spacing, first)
% stair line [mm] from cylinder number first to the lips
[x, y] = stairs((first-1:numel(radius))*spacing*1000, 1000*radius([first:end end]));
end

function shownote(S, str, warn)
% note beside the lower plot, red for values beyond physiology
voxsetchanged(S.h.note, 'String', str, 'ForegroundColor', S.textcolors{1 + warn});
end

function s = onoff(on)
if on, s = 'on'; else, s = 'off'; end
end

% -------------------------------------------------------------------------
function openpanel(fig)
% window twice as wide: editor at the left, resonances at the right
global Hndl %#ok<GVMIS>
S.position = get(fig, 'Position');
if strcmp(get(fig, 'WindowState'), 'normal')   % a maximised window keeps its size
    w = min(2*S.position(3), 1);
    h = max(min(1.6*S.position(4), 0.85), S.position(4));   % never lower than before
    place(fig, [max(min(S.position(1), 1 - w), 0), ...
        max(min(max(S.position(2) + S.position(4) - h, 0.06), 0.92 - h), 0), w, h]);
end
S.opened = get(fig, 'Position');
S.h.left  = uipanel(fig, 'Units', 'normalized', 'Position', [0 0 0.5 1], 'BorderType', 'none');
S.h.right = uipanel(fig, 'Units', 'normalized', 'Position', [0.5 0 0.5 1], ...
    'BorderType', 'none', 'HandleVisibility', 'off');
old = findobj(allchild(fig), 'flat', 'Type', 'axes', '-or', 'Type', 'uicontrol');
set(flipud(old), 'Parent', S.h.left);      % keeps the frame behind its controls
drawnow;

blue = [0.145 0.490 0.878];  orange = [0.957 0.447 0.188];  grey = [0.65 0.65 0.65];
green = [0 0.65 0.53];  red = [0.82 0.13 0.18];
P  = S.h.right;
ax = axes('Parent', P, 'Position', [0.10 0.64 0.86 0.33], 'Box', 'off', 'NextPlot', 'add', ...
    'XLim', [0 5000], 'YLim', [-45 25], 'YGrid', 'on', 'HandleVisibility', 'off');   % fixed: changes of the level stay visible
S.h.axtransfer = ax;
S.h.rangearea = patch(ax, [0 1 1 0], [0 0 1 1], grey, 'FaceAlpha', 0.2, 'EdgeColor', 'none');
S.h.original  = line(ax, 0, 0, 'Color', grey, 'LineWidth', 1.5);
S.h.now       = line(ax, 0, 0, 'Color', blue, 'LineWidth', 1.5);
S.h.withresonator = line(ax, 0, 0, 'Color', green, 'LineWidth', 1.5, 'Visible', 'off');
S.h.peak      = line(ax, 0, 0, 'Color', blue, 'LineStyle', 'none', 'Marker', 'o', 'MarkerFaceColor', blue);
S.h.title     = text(ax, 100, 21, '', 'Color', blue, 'FontWeight', 'bold');   % no title and legend: they are slow
S.h.title2    = text(ax, 100, 14, '', 'Color', green, 'FontWeight', 'bold', 'Visible', 'off');
text(ax, 4950, 21, 'original data', 'Color', grey, 'FontWeight', 'bold', 'HorizontalAlignment', 'right');
S.h.rangetext = text(ax, 1500, -44, 'search range', 'Color', grey, 'VerticalAlignment', 'bottom');
xlabel(ax, 'Frequency [Hz]');
ylabel(ax, 'Level in 1 m [dB]');

ax = axes('Parent', P, 'Position', [0.10 0.405 0.50 0.105], 'Box', 'off', 'NextPlot', 'add', ...
    'XScale', 'log', 'XTick', reshape([1; 2; 5]*10.^(-2:3), 1, []), 'YGrid', 'on', 'HandleVisibility', 'off');
S.h.axcurve  = ax;
S.h.beyond   = patch(ax, ones(4, 2), zeros(4, 2), red, 'FaceAlpha', 0.18, 'EdgeColor', 'none');   % below and above physiology
S.h.curve    = line(ax, 1, 0, 'Color', blue, 'LineWidth', 1.5);
S.h.curvetitle = text(ax, 0, 1.13, '', 'Units', 'normalized', 'FontWeight', 'bold', 'VerticalAlignment', 'bottom');
S.h.curvenow = line(ax, 1, 0, 'Color', orange, 'LineStyle', 'none', 'Marker', 'o', 'MarkerFaceColor', orange);

S.h.note = control(P, 'text', [0.62 0.335 0.38 0.045], '', '', 'note');
set(S.h.note, 'HorizontalAlignment', 'left', 'FontWeight', 'bold');
S.h.list = control(P, 'text', [0.62 0.39 0.38 0.14], '', '', 'list');
set(S.h.list, 'HorizontalAlignment', 'left', 'FontName', 'FixedWidth');

% rows of controls, from the top
y = 0.265;
S.h.helmholtz = control(P, 'togglebutton', [0.02 y 0.15 0.05], 'Helmholtz', 'helmholtz', 'helmholtz');
set(S.h.helmholtz, 'TooltipString', 'Mouth cavity and lips as Helmholtz resonator');
control(P, 'text', [0.18 y 0.04 0.04], 'V =', '', '');
S.h.volume = control(P, 'edit', [0.22 y 0.08 0.05], '', 'resonator', 'volume');
control(P, 'text', [0.30 y 0.07 0.04], 'cm³   l =', '', '');
S.h.length = control(P, 'edit', [0.37 y 0.08 0.05], '', 'resonator', 'length');
control(P, 'text', [0.45 y 0.07 0.04], 'mm   A =', '', '');
S.h.area = control(P, 'edit', [0.52 y 0.08 0.05], '', 'resonator', 'area');
control(P, 'text', [0.60 y 0.07 0.04], 'cm²   f =', '', '');
S.h.frequency = control(P, 'edit', [0.67 y 0.08 0.05], '', 'tune', 'frequency');
set(S.h.frequency, 'TooltipString', 'Resonance frequency; a new value changes the area A');
set(S.h.volume, 'TooltipString', 'Volume of the mouth cavity between tongue and lips');
set(S.h.length, 'TooltipString', 'Equivalent length of the lips');
set(S.h.area, 'TooltipString', 'Equivalent vocal tract area at the lips');
control(P, 'text', [0.75 y 0.04 0.04], 'Hz', '', '');
S.h.fromshape = control(P, 'pushbutton', [0.79 y 0.105 0.05], 'From shape', 'fromshape', 'fromshape');
S.h.toshape = control(P, 'pushbutton', [0.895 y 0.095 0.05], 'To shape', 'toshape', 'toshape');
set(S.h.fromshape, 'TooltipString', 'V, l and A from the area function');
set(S.h.toshape, 'TooltipString', 'Writes the resonator into the area function, for Tract Calc and Combi');
y = 0.185;
control(P, 'text', [0.02 y 0.06 0.04], 'Vary', '', '');
S.h.vary = control(P, 'popup', [0.08 y 0.20 0.05], ...
    {'lip opening', 'Helmholtz: area A', 'Helmholtz: length l', 'Helmholtz: volume V'}, 'vary', 'vary');
S.h.slider = control(P, 'slider', [0.30 y+0.005 0.50 0.045], '', 'slider', 'slider');
set(S.h.slider, 'TooltipString', 'Lip opening: scales the last 1 cm of the vocal tract');
addlistener(S.h.slider, 'ContinuousValueChange', @(~, ~) voxtractvary('slide'));
for k = 1:2                                % bars below the slider: below and above physiology
    S.h.sliderbeyond(k) = uipanel(P, 'Units', 'normalized', 'Position', [0.30 y-0.007 0.01 0.01], ...
        'BorderType', 'none', 'BackgroundColor', red, 'Visible', 'off');
end
S.h.value = control(P, 'edit', [0.82 y 0.12 0.05], '', 'value', 'value');
S.nowcolors  = {orange, red};
S.textcolors = {get(S.h.value, 'ForegroundColor'), red};
y = 0.105;
control(P, 'text', [0.02 y 0.06 0.04], 'Aim', '', '');
S.h.aim = control(P, 'popup', [0.08 y 0.20 0.05], {'highest level', 'most energy', 'peak at target'}, 'aim', 'aim');
control(P, 'text', [0.28 y 0.07 0.04], 'from', '', '');
S.h.from = control(P, 'edit', [0.35 y 0.09 0.05], '1500', 'range', 'from');
control(P, 'text', [0.44 y 0.05 0.04], 'to', '', '');
S.h.to   = control(P, 'edit', [0.49 y 0.09 0.05], '2500', 'range', 'to');
control(P, 'text', [0.58 y 0.16 0.04], 'Hz,   target', '', '');
S.h.target = control(P, 'edit', [0.74 y 0.09 0.05], '2000', 'range', 'target');
control(P, 'text', [0.83 y 0.05 0.04], 'Hz', '', '');
y = 0.02;
S.h.find = control(P, 'pushbutton', [0.08 y 0.24 0.06], 'Find maximum', 'find', 'find');
set(S.h.find, 'TooltipString', 'Best value for the chosen aim');
S.h.play = control(P, 'pushbutton', [0.35 y 0.16 0.06], 'Play', 'play', 'play');
set(S.h.play, 'TooltipString', 'Shows all values');
S.h.reset = control(P, 'pushbutton', [0.54 y 0.24 0.06], 'Original shape', 'original', 'original');
set(S.h.reset, 'TooltipString', 'Area function of the vowel, all changes are lost');
S.h.extended = control(P, 'checkbox', [0.80 y 0.19 0.06], 'beyond physiology', 'extended', 'extended');
set(S.h.extended, 'Value', 1, 'TooltipString', ...
    'Slider, search and Play also for values that no mouth can have (red)');

area = Hndl.TractMod.areafunc;
S.h.areaoriginal = line(area, 0, 0, 'Color', grey, 'LineWidth', 1, 'HitTest', 'off', ...
    'PickableParts', 'none', 'HandleVisibility', 'off');
S.h.arealips = line(area, 0, 0, 'Color', orange, 'LineWidth', 2.5, 'HitTest', 'off', ...
    'PickableParts', 'none', 'HandleVisibility', 'off');
S.h.arearesonator = line(area, 0, 0, 'Color', green, 'LineWidth', 1.5, 'HitTest', 'off', ...
    'PickableParts', 'none', 'HandleVisibility', 'off', 'Visible', 'off');
S.h.areatext = text(area, 0, -0.17, ['\bf\color[rgb]{0.145 0.490 0.878}shape now   ' ...
    '\color[rgb]{0.65 0.65 0.65}original data   \color[rgb]{0.957 0.447 0.188}lips   ' ...
    '\color[rgb]{0 0.65 0.53}Helmholtz resonator'], 'Units', 'normalized', 'HitTest', 'off', 'HandleVisibility', 'off');
uistack(S.h.areaoriginal, 'bottom');
set(fig, 'CurrentAxes', area);             % areas3 draws the tubes into gca

S.key = [];  S.original = [];  S.originalkey = [];  S.curvekey = [];  S.user = false;
S.range = [1500 2500];  S.target = 2000;  S.aim = 1;  S.now = 1;  S.color = 1;
S.tubes = false;  S.vary = 1;  S.H = [];  S.extended = true;  S.lipform = [];
S.ranges = {voxrange('lips'), voxrange('area'), voxrange('length'), voxrange('volume')};
setappdata(fig, 'voxtractvary', S);
end

function h = control(P, style, pos, str, action, name)
h = uicontrol(P, 'Style', style, 'Units', 'normalized', 'Position', pos, 'String', str);
if ~isempty(action)
    set(h, 'Callback', sprintf('voxtractvary(''%s'')', action));
end
if ~isempty(name)
    set(h, 'Tag', ['vary_' name]);
end
end

function place(fig, position)
% new position, waits until the window has it: MATLAB lays out controls that
% are created or moved to another parent before for the old size (#101)
set(fig, 'Position', position);
for k = 1:20
    drawnow;
    if max(abs(get(fig, 'Position') - position)) < 0.01
        break
    end
    pause(0.05);
end
end

function closepanel(fig, S)
% editor as before
delete([S.h.right, S.h.areaoriginal, S.h.arealips, S.h.arearesonator, S.h.areatext]);
if strcmp(get(fig, 'WindowState'), 'normal')
    pos = get(fig, 'Position');
    place(fig, [S.position(1:2) + pos(1:2) - S.opened(1:2), S.position(3:4)]);   % + movement by the user
end
set(flipud(get(S.h.left, 'Children')), 'Parent', fig);   % frame behind its controls
delete(S.h.left);
rmappdata(fig, 'voxtractvary');
end
