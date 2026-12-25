function n = voxmaxsegments
%VOXMAXSEGMENTS  Default of the largest number of tube segments
%   N = VOXMAXSEGMENTS returns 10: at most 10 cones approximate the area
%   function in the tube model (2 before #97). VOX proposes this number at the
%   start, when Tubes is chosen, when the tract editor is opened with tubes
%   and with its button Defaults. A number typed into the field Maxsegments of
%   the editor applies until then.
%
%   See also voxduration (default durations), areaintpol, areas3.
n = 10;
end
