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
%        highest level, most energy, or strongest peak at a target frequency
%      - "Find maximum" sets the best lip opening, "Play" shows all of them,
%        "Original shape" returns to the data of the vowel
%   The shape is that of the editor: Tract Calc and Combi use it.
%   Levels: sound pressure in 1 m distance for the same glottal flow,
%   relative to the maximum of the original shape within the range.
%
%   VOXTRACTVARY('update') is called by areas3 after every change; it
%   returns at once if the panel is closed or a calculation runs.
%   S = VOXTRACTVARY('state') returns the state of the panel (for tests).
%
%   See also areas3, voxtracttransfer, voxcontrolapply.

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
        setlips(fig, S, exp(get(S.h.slider, 'Value')), true);

    case 'slider'
        setlips(fig, S, exp(get(S.h.slider, 'Value')));

    case 'lips'
        v = str2double(get(S.h.lips, 'String'));
        if isfinite(v) && v > 0
            setlips(fig, S, min(max(v, S.lim(1)), S.lim(2)));
        else
            set(S.h.lips, 'String', sprintf('%.2f', S.lipnow));
        end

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
        lo = log(x(max(k-1, 1)));
        hi = log(x(min(k+1, numel(x))));
        best = exp(fminbnd(@(v) -aimvalue(S, exp(v)), lo, hi, optimset('TolX', 1e-3)));
        if aimvalue(S, best) < y(k)    % maximum at the end of the scale
            best = x(k);
        end
        setlips(fig, S, best);

    case 'play'
        now0 = S.lipnow;
        for v = [S.xgrid, fliplr(S.xgrid)]
            if ~ishghandle(fig) || isempty(getappdata(fig, 'voxtractvary'))
                return                     % closed meanwhile
            end
            setlips(fig, getappdata(fig, 'voxtractvary'), v, true);
            pause(0.02);
        end
        setlips(fig, getappdata(fig, 'voxtractvary'), now0);

    case 'original'
        data = get(Hndl.figureNumber, 'UserData');
        data.radius = reshape(S.original, size(data.radius));
        redraw(fig, S, data);
end
end

% -------------------------------------------------------------------------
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
radius(idx,:) = S.radius(idx)*(sqrt(lipsarea(:).'/pi)/100/S.radius(end));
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

function [x, y] = levelcurve(S, x)
% aim of the search over the lip opening x [cm^2]
f = (S.range(1):10:S.range(2))';
L = 20*log10(abs(transfer(S, withlips(S, x), f))) - S.ref;
switch S.aim
    case 1                                 % highest level
        y = max(L, [], 1);
    case 2                                 % energy, relative to the original
        y = 10*log10(sum(10.^(L/10), 1)) - S.refenergy;
    otherwise                              % distance of the peak to the target
        y = zeros(1, size(L, 2));
        for m = 1:numel(y)
            y(m) = -abs(peakfrequency(f, L(:,m)) - S.target);
        end
end
end

function fp = peakfrequency(f, L)
% frequency of the maximum, between the points by a parabola
[~, k] = max(L);
fp = f(k);
if k > 1 && k < numel(L)
    fp = fp + (f(2) - f(1))/2*(L(k-1) - L(k+1))/(L(k-1) - 2*L(k) + L(k+1));
end
end

function y = aimvalue(S, x)
[~, y] = levelcurve(S, x);
end

function F = resonances(S, radius)
% resonances below 5 kHz: maxima with small wall losses
f = (100:4:5000)';
L = abs(transfer(S, radius, f, S.opt.damping/10));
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
    p.maxdevlimit, S.range, S.target, S.aim};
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
    F = resonances(O, original);
    if numel(F) > 1                        % range around the second resonance
        S.range  = min(max(50*round(F(2)*[0.8 1.25]/50), 50), 5000);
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
    S.ref       = max(Lo);
    S.refenergy = 10*log10(sum(10.^((Lo - S.ref)/10)));
    S.originalres = resonances(O, original);
    set(S.h.original, 'XData', f, 'YData', 20*log10(abs(transfer(O, original, f))) - S.ref);
end
L   = 20*log10(abs(transfer(S, S.radius, f))) - S.ref;
Lr  = 20*log10(abs(transfer(S, S.radius, fr))) - S.ref;
[peak, k] = max(Lr);
set(S.h.now, 'XData', f, 'YData', L);
set(S.h.peak, 'XData', fr(k), 'YData', peak);
set(S.h.rangearea, 'XData', S.range([1 2 2 1]), 'YData', [-45 -45 25 25]);
set(S.h.title, 'String', sprintf('Maximum in the range: %.0f Hz, %+.1f dB', peakfrequency(fr, Lr), peak));

% lip opening
S.lipnow = 1e4*pi*S.radius(end)^2;
liporig  = 1e4*pi*original(end)^2;
S.lim    = [0.1, max(10, 1.5*liporig)];
idx      = lipindex(numel(S.radius), S.spacing);
S.lim(2) = min(S.lim(2), 1e4*pi*(0.04*S.radius(end)/max(S.radius(idx)))^2);  % 40 mm as in areas3
S.xgrid  = exp(linspace(log(S.lim(1)), log(S.lim(2)), 41));
ckey = [{round(withlips(S, 1), 9), S.xgrid, S.aim, S.target, mode}, S.originalkey, key(4:7)];
if ~isequal(ckey, S.curvekey)              % the curve is the same for all lip openings
    S.curvekey = ckey;
    [~, S.ygrid] = levelcurve(S, S.xgrid);
    set(S.h.curve, 'XData', S.xgrid, 'YData', S.ygrid);
end
y    = S.ygrid;
ynow = aimvalue(S, S.lipnow);
set(S.h.curvenow, 'XData', S.lipnow, 'YData', ynow);
labels = {'Level [dB]', 'Energy [dB]', '- |peak - target| [Hz]'};
span = max([max(y) - min(y), 1]);
voxsetchanged(get(S.h.axcurve, 'YLabel'), 'String', labels{S.aim});
voxsetchanged(S.h.axcurve, 'XLim', S.lim, 'YLim', [max(min(y), max(y) - 40*(S.aim < 3) - 1e6*(S.aim > 2)) - 0.05*span, max(y) + 0.1*span]);
set(S.h.slider, 'Min', log(S.lim(1)), 'Max', log(S.lim(2)), ...
    'Value', min(max(log(S.lipnow), log(S.lim(1))), log(S.lim(2))));
set(S.h.lips, 'String', sprintf('%.2f', S.lipnow));
voxsetchanged(S.h.target, 'Enable', onoff(S.aim == 3));
set(S.h.list, 'String', { ...
    ['original' sprintf('%6d', S.originalres) ' Hz'], ...
    ['now     ' sprintf('%6d', resonances(S, S.radius)) ' Hz']});

% area function: original data and lips
[xo, yo] = steps(original, S.spacing, 1);
voxsetchanged(S.h.areaoriginal, 'XData', xo, 'YData', yo);
[xl, yl] = steps(S.radius, S.spacing, idx(1));
set(S.h.arealips, 'XData', xl, 'YData', yl);
setappdata(fig, 'voxtractvary', S);
drawnow limitrate
end

function [x, y] = steps(radius, spacing, first)
% stair line [mm] from cylinder number first to the lips
[x, y] = stairs((first-1:numel(radius))*spacing*1000, 1000*radius([first:end end]));
end

function s = onoff(on)
if on, s = 'on'; else, s = 'off'; end
end

% -------------------------------------------------------------------------
function openpanel(fig)
% window twice as wide: editor at the left, resonances at the right
global Hndl %#ok<GVMIS>
S.position = get(fig, 'Position');
w = min(2*S.position(3), 1);
h = min(1.4*S.position(4), 0.85);
set(fig, 'Position', [max(min(S.position(1), 1 - w), 0), ...
    min(max(S.position(2) + S.position(4) - h, 0.06), 0.92 - h), w, h]);
S.opened = get(fig, 'Position');
part = S.position(3)/w;
S.h.left  = uipanel(fig, 'Units', 'normalized', 'Position', [0 0 part 1], 'BorderType', 'none');
S.h.right = uipanel(fig, 'Units', 'normalized', 'Position', [part 0 1-part 1], ...
    'BorderType', 'none', 'HandleVisibility', 'off');
old = findobj(allchild(fig), 'flat', 'Type', 'axes', '-or', 'Type', 'uicontrol');
set(flipud(old), 'Parent', S.h.left);      % keeps the frame behind its controls

blue = [0.145 0.490 0.878];  orange = [0.957 0.447 0.188];  grey = [0.65 0.65 0.65];
P  = S.h.right;
ax = axes('Parent', P, 'Position', [0.10 0.60 0.86 0.32], 'Box', 'off', 'NextPlot', 'add', ...
    'XLim', [0 5000], 'YLim', [-45 25], 'YGrid', 'on', 'HandleVisibility', 'off');   % fixed: changes of the level stay visible
S.h.axtransfer = ax;
S.h.rangearea = patch(ax, [0 1 1 0], [0 0 1 1], grey, 'FaceAlpha', 0.2, 'EdgeColor', 'none');
S.h.original  = line(ax, 0, 0, 'Color', grey, 'LineWidth', 1.5);
S.h.now       = line(ax, 0, 0, 'Color', blue, 'LineWidth', 1.5);
S.h.peak      = line(ax, 0, 0, 'Color', blue, 'LineStyle', 'none', 'Marker', 'o', 'MarkerFaceColor', blue);
S.h.title     = text(ax, 100, 21, '', 'FontWeight', 'bold');   % no title and legend: they are slow
text(ax, 4950, 21, 'original data', 'Color', grey, 'HorizontalAlignment', 'right');
text(ax, 4100, 21, 'now', 'Color', blue, 'HorizontalAlignment', 'right');
xlabel(ax, 'Frequency [Hz]');
ylabel(ax, 'Level in 1 m [dB]');

ax = axes('Parent', P, 'Position', [0.10 0.33 0.50 0.15], 'Box', 'off', 'NextPlot', 'add', ...
    'XScale', 'log', 'XTick', [0.1 0.2 0.5 1 2 5 10 20], 'YGrid', 'on', 'HandleVisibility', 'off');
S.h.axcurve  = ax;
S.h.curve    = line(ax, 1, 0, 'Color', blue, 'LineWidth', 1.5);
S.h.curvenow = line(ax, 1, 0, 'Color', orange, 'LineStyle', 'none', 'Marker', 'o', 'MarkerFaceColor', orange);
xlabel(ax, 'Lip opening [cm^2]');

S.h.list = control(P, 'text', [0.62 0.34 0.38 0.12], '', '', 'list');
set(S.h.list, 'HorizontalAlignment', 'left', 'FontName', 'FixedWidth');
control(P, 'text', [0.02 0.16 0.16 0.05], 'Lip opening', '', '');
S.h.slider = control(P, 'slider', [0.18 0.165 0.42 0.045], '', 'slider', 'slider');
set(S.h.slider, 'TooltipString', 'Scales the last 1 cm of the vocal tract');
addlistener(S.h.slider, 'ContinuousValueChange', @(~, ~) voxtractvary('slide'));
S.h.lips = control(P, 'edit', [0.62 0.16 0.10 0.05], '', 'lips', 'lips');
control(P, 'text', [0.72 0.16 0.07 0.05], 'cm²', '', '');
control(P, 'text', [0.02 0.09 0.16 0.05], 'Search', '', '');
S.h.aim = control(P, 'popup', [0.18 0.09 0.24 0.05], {'highest level', 'most energy', 'peak at target'}, 'aim', 'aim');
control(P, 'text', [0.42 0.09 0.05 0.05], 'in', '', '');
S.h.from = control(P, 'edit', [0.47 0.09 0.09 0.05], '1500', 'range', 'from');
control(P, 'text', [0.56 0.09 0.03 0.05], '-', '', '');
S.h.to   = control(P, 'edit', [0.59 0.09 0.09 0.05], '2500', 'range', 'to');
control(P, 'text', [0.68 0.09 0.17 0.05], 'Hz, target', '', '');
S.h.target = control(P, 'edit', [0.85 0.09 0.09 0.05], '2000', 'range', 'target');
S.h.find = control(P, 'pushbutton', [0.18 0.02 0.22 0.055], 'Find maximum', 'find', 'find');
set(S.h.find, 'TooltipString', 'Best lip opening for the chosen aim');
S.h.play = control(P, 'pushbutton', [0.42 0.02 0.14 0.055], 'Play', 'play', 'play');
set(S.h.play, 'TooltipString', 'Shows all lip openings');
S.h.reset = control(P, 'pushbutton', [0.58 0.02 0.22 0.055], 'Original shape', 'original', 'original');
set(S.h.reset, 'TooltipString', 'Area function of the vowel, all changes are lost');

area = Hndl.TractMod.areafunc;
S.h.areaoriginal = line(area, 0, 0, 'Color', grey, 'LineWidth', 1, 'HitTest', 'off', ...
    'PickableParts', 'none', 'HandleVisibility', 'off');
S.h.arealips = line(area, 0, 0, 'Color', orange, 'LineWidth', 2.5, 'HitTest', 'off', ...
    'PickableParts', 'none', 'HandleVisibility', 'off');
uistack(S.h.areaoriginal, 'bottom');
set(fig, 'CurrentAxes', area);             % areas3 draws the tubes into gca

S.key = [];  S.original = [];  S.originalkey = [];  S.curvekey = [];  S.user = false;
S.range = [1500 2500];  S.target = 2000;  S.aim = 1;  S.lipnow = 1;  S.color = 1;  S.tubes = false;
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

function closepanel(fig, S)
% editor as before
set(get(S.h.left, 'Children'), 'Parent', fig);
delete([S.h.left, S.h.right, S.h.areaoriginal, S.h.arealips]);
pos = get(fig, 'Position');
set(fig, 'Position', [S.position(1:2) + pos(1:2) - S.opened(1:2), S.position(3:4)]);   % + movement by the user
rmappdata(fig, 'voxtractvary');
end
