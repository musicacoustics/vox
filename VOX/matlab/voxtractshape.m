function shape = voxtractshape(varargin)
%VOXTRACTSHAPE  Shape of the vocal tract, stored with a result
%   SHAPE = VOXTRACTSHAPE(RADIUS, SPACING) for the stairs model: cylinders
%   of equal length (data.radius, data.spacing [m]). Curve i of the pressures
%   along the tract (data.out.h) is the pressure in cylinder i.
%
%   SHAPE = VOXTRACTSHAPE(TUBES) for the tube model (data.tubes: length, left
%   and right radius [m] of every tube). Curve i of the pressures is the
%   pressure at the left end of tube i.
%
%   In both cases the last curve is the pressure at the mouth.
%   SHAPE.tubes   one row [length, left radius, right radius] per section [m]
%   SHAPE.centre  true if the curves belong to the centres of the sections
%
%   See also voxwaterfall (draws the shape beside the curves).
if nargin == 2
    r = varargin{1}(:);
    shape = struct('tubes', [varargin{2}*ones(size(r)), r, r], 'centre', true);
else
    shape = struct('tubes', varargin{1}, 'centre', false);
end
end
