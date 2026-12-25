function [ velocity_vx, velocity_vz, velocity_mx, velocity_mz ] = velocity( T, xv, xm, zv, zm, x_1, z_1 )
%the velocity function calculates the velocity of the left and right
%vocal folds for the x- and z-direction and returns these as output parameters

global velocity_vx
global velocity_vz

global velocity_mx
global velocity_mz



half = length(x_1)/2;   % masses per fold: columns of the vocalis, then of the mucosa
velocity_vx = (xv(1:2,:) - x_1(1:2,1:half)) .* T;   % (2xMAXM) matrix with the velocity of each mass
velocity_vz = (zv(1:2,:) - z_1(1:2,1:half)) .* T;
velocity_mx = (xm(1:2,:) - x_1(1:2,half+1:2*half)) .* T;
velocity_mz = (zm(1:2,:) - z_1(1:2,half+1:2*half)) .* T;


return

