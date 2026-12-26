function value = voxrangemark(action, slider, varargin)
%VOXRANGEMARK  Slider and field with marked physiological range (#104)
%   VOXRANGEMARK('create', SLIDER, FIELD, LABEL, NAME, STEPS) gives the
%   slider the scale of VOXRANGE(NAME) and steps STEPS = [arrow trough] in
%   the unit of the parameter (the trough step is also the width of the
%   handle). Red bars below the slider mark values beyond physiology.
%   VOXRANGEMARK('show', SLIDER, VALUE) shows VALUE: slider, field, and the
%   note at the label (beyond physiology in red, ingressive pressure). The
%   slider stays at its end if a control file or an old result has a value
%   beyond the scale; the field shows the value.
%   VALUE = VOXRANGEMARK('string', SLIDER, OLD) reads the field: a number
%   beyond the scale becomes the end of the scale, anything else OLD.
%   VALUE = VOXRANGEMARK('slider', SLIDER, OLD) reads the slider, rounded to
%   the step of its arrows if it has been moved.
%
%   See also voxrange, voxoutside, voxgui.

if ~strcmp(action, 'create')
    M = getappdata(slider, 'voxrange');
end
switch action
    case 'create'
        [field, label, name, steps] = varargin{:};
        R   = voxrange(name);
        red = [0.82 0.13 0.18];
        M = struct('R', R, 'field', field, 'label', label, 'step', steps(1), ...
            'text', get(label, 'String'), 'colors', {{get(field, 'ForegroundColor'), red}});
        span = diff(R.scale);
        set(slider, 'Min', R.scale(1), 'Max', R.scale(2), 'SliderStep', steps/span);
        pos    = get(slider, 'Position');
        pixels = getpixelposition(slider);
        arrow  = 13/pixels(3);                                      % width of an arrow of the slider
        handle = (1 - 2*arrow)*steps(2)/(span + steps(2));          % width of its handle
        track  = @(v) pos(1) + pos(3)*(arrow + handle/2 + (1 - 2*arrow - handle)*(v - R.scale(1))/span);
        ends  = [R.scale(1) R.physio(1); R.physio(2) R.scale(2)];
        for k = 1:2
            if diff(ends(k,:)) > 0
                uipanel(get(slider, 'Parent'), 'Units', 'normalized', 'BorderType', 'none', ...
                    'BackgroundColor', red, 'Tag', ['voxrange_' name], ...
                    'Position', [track(ends(k,1)) pos(2)-0.007 track(ends(k,2))-track(ends(k,1)) 0.005]);
            end
        end
        tip = sprintf('physiological: %g to %g %s', R.physio, R.unit);
        set([slider, field, label], 'TooltipString', [get(slider, 'TooltipString') ', ' tip]);
        setappdata(slider, 'voxrange', M);

    case 'show'
        value   = varargin{1};
        outside = voxoutside(value, M.R) ~= 0;
        note    = '';
        if outside
            note = ': beyond physiology';
        elseif value < 0 && ~isempty(M.R.negative)
            note = [': ' M.R.negative];
        end
        set(slider, 'Value', min(max(value, M.R.scale(1)), M.R.scale(2)));
        set(M.field, 'String', num2str(value));
        voxsetchanged(M.field, 'ForegroundColor', M.colors{1 + outside});
        voxsetchanged(M.label, 'String', [M.text note], 'ForegroundColor', M.colors{1 + outside});

    case 'string'
        value = str2num(get(M.field, 'String')); %#ok<ST2NM> also 2*400, as before
        if ~isnumeric(value) || ~isscalar(value) || ~isreal(value) || ~isfinite(value)
            value = varargin{1};
        end
        value = min(max(value, M.R.scale(1)), M.R.scale(2));

    case 'slider'
        value = get(slider, 'Value');
        if abs(value - varargin{1}) < 1e-6*M.step
            value = varargin{1};                       % not moved
        else
            value = M.step*round(value/M.step);
        end

    otherwise
        error('vox:rangemark', 'voxrangemark: unknown action "%s"', action);
end
end
