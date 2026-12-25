function w0g = interpvf(w0,wmax,MAXM,a,lg,w0lp,wmaxla,w0rp,wmaxra);

% This function calculates the Restposition of the 
% Vocal folds in 3 different modes: Linear, und Polynomial
% for males and females.
% 
% Input:
%     - Distances of the vocal folds to Midline
%     - Event of Restpositions Pop-Up Menu (in Vocal Folds Mod)
% 
% Output:
%     - Interpolated polynoms.
%     - w0 (Restpositions)
%     
% Other .m files required:
% Inifold
% Params
%
% Author: Malte Kob, Edwin Calderón
% RWTH Aachen, Department of Phoniatrics, Pedaudiology and Communications Disorder
% email address: mkob@ukaachen.de, edwin.calderon@rwth-aachen.de
% Copyright (c) 2007-2008 Malte Kob
% $Revision: 1.98 $  $Date: 2008/17/03 16:44 $

global Infold male_dist female_dist male_dist_org female_dist_org male_dist_lin female_dist_lin;

% params calls this at every sample: the last result is used again as long as
% all inputs are the same (sliders, batch mode and control files change them
% during the calculation) (#77)
persistent lastin lastw0g
in = {Infold.shape, w0, wmax, MAXM, a, lg, w0lp, wmaxla, w0rp, wmaxra};
if ~isempty(lastw0g) && isequal(in, lastin)
    w0g = lastw0g;
    return
end

% Messures of curved rest positions --------------------

%old male and female data
male_dist_org = [0.0 0.52 1.15 1.60 2.18 2.30 2.45 2.51]/1000;
female_dist_org = [0.0 0.80 1.38 1.73 1.95 2.10 2.20 2.40]/1000;

%new data
a_dist_org_new = [0.0 0.975 1.3 1.45 1.63 1.7 1.85 1.9]/1000;
b_dist_org_new = [0.0 1.0 1.4 1.7 1.95 2.0 2.23 2.35]/1000;
c_dist_org_new = [0.0 1.1 1.5 1.9 2.05 2.3 2.55 2.6]/1000;
d_dist_org_new = [0.0 1.0 1.3 1.65 1.8 1.85 2.0 2.2]/1000;

%linear data
male_dist_lin = [0:2.51/7:2.51]/1000;
female_dist_lin = [0:2.4/7:2.4]/1000;

a_dist_lin = [0:1.9/7:1.9]/1000;
b_dist_lin = [0:2.35/7:2.35]/1000;
c_dist_lin = [0:2.6/7:2.6]/1000;
d_dist_lin = [0:2.2/7:2.2]/1000;

%Output data
male_dist = male_dist_org - male_dist_lin;
female_dist = female_dist_org - female_dist_lin;

new_a_dist = a_dist_org_new - a_dist_lin;
new_b_dist = b_dist_org_new - b_dist_lin;
new_c_dist = c_dist_org_new - c_dist_lin;
new_d_dist = d_dist_org_new - d_dist_lin;

%Slider values for left and right folds
diffl = wmaxla(1) - w0lp(1);
diffr = wmaxra(1) - w0rp(1);

if (diffl==0) 
    %Parallel line to Midline
    dist_slider_left = ((ones(1,8)*(-25))+wmaxla(1))/1e6;
    linear_left = ([ones(1,MAXM)*(-25)]/1e6)+wmax(1,1);
elseif (diffl > 0) 
    %Line with positive gradient
    dist_slider_left = [w0lp(1):diffl/7:wmaxla(1)]/1e6;
    linear_left = [w0(1,1):(wmax(1,1)-w0(1,1))/(MAXM-1):wmax(1,1)]; 
elseif (diffl < 0) 
    %Line with negative gradient
    dist_slider_left = [w0lp(1):diffl/7:wmaxla(1)]/1e6;
    linear_left = [w0lp(1):diffl/(MAXM-1):wmaxla(1)]/1e6;
end

if (diffr==0)
    %Parallel line to Midline
    dist_slider_right = ((ones(1,8)*(-25))+wmaxra(1))/1e6; 
    linear_right = ([ones(1,MAXM)*(-25)]/1e6)+wmax(2,1);
elseif (diffr > 0)
    %Line with positive gradient
    dist_slider_right = [w0rp(1):diffr/7:wmaxra(1)]/1e6;
    linear_right = [w0(2,1):(wmax(2,1)-w0(2,1))/(MAXM-1):wmax(2,1)];
elseif (diffr < 0)
    %Line with negative gradient
    dist_slider_right = [w0rp(1):diffr/7:wmaxra(1)]/1e6;
    linear_right = [w0rp(1):diffr/(MAXM-1):wmaxra(1)]/1e6;
end

%Help variables ----------------------------------------
x = [0:2:14]/1000;
y = 0:a:lg;

%Polynoms, only for the selected shape ------------------
val = Infold.shape;
switch val
    case 2                       % for female restposition
        dist = female_dist;
    case 3                       % for male restposition
        dist = male_dist;
    case 4
        dist = new_a_dist;
    case 5
        dist = new_b_dist;
    case 6
        dist = new_c_dist;
    case 7
        dist = new_d_dist;
end

% initial width of glottal slit in m -------------------
if MAXM > 1
    switch val
        case 1                       % for linear restposition
            w0g(1,1:MAXM) = linear_left(1:MAXM);
            w0g(2,1:MAXM) = linear_right(1:MAXM);
        case {2, 3, 4, 5, 6, 7}
            poly_left  = pchip(x, dist + dist_slider_left, y);
            poly_right = pchip(x, dist + dist_slider_right, y);
            w0g(1,1:MAXM) = poly_left(1:MAXM);
            w0g(2,1:MAXM) = poly_right(1:MAXM);
    end
else
    w0g = w0;
end

lastin  = in;
lastw0g = w0g;
