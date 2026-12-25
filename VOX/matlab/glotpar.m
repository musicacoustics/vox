% Calculation of geometrical glottal parameters. The 'switches'
% vc and mc are set
%---------------------------------------------------------------------
% glotpar.m
%
% input:
%
%		xv			:		x-position of vocalis-mass
%		xm			:		x-position of mucosa-mass
%
%	from inifold.m:
%
%		dv			:		depth of vocalis-mass
%		dm			:		depth of mucosa-mass
%		wc			:		critical width for both masses
%
%	from params.m
%
%		cetav_o	:		dampingfactor if vocalismasses are open
%		cetav_c	:		dampingfactor if mucosamasses are closed
%		cetam_o	:		dampingfactor if vocalismasses are open
%		cetam_c	:		dampingfactor if mucosamasses are closed
%		cetaz_o	:		dampingfactor if vocalis and mucosa have no contact
%		cetaz_c	:		dampingfactor if vocalis and mucosa have contact
%
%
%
%
%
% output:
%
%		xvm		    :		point, where the couplespring is fixed at the vocalis-mass
%		wv			:		width of the glottal slit from the axis of symmetry
%								(half the opening-width) at the vocalis-mass in cm
%		wm			:		width of the glottal slit from the axis of symmetry
%								(half the opening-width) at the mucosa-mass
%		vc			:		1 if the glottis is closed at the vocalis-masses
%							0 else
%		mc			:		1 if the glottis is closed at the mucosa-masses
%							0 else
%		gc			:		1 if the glottis is closed somewhere
%							0 else
%		contz		:		1 if vocalismass and mucosamass are in contact
%							0 else
%		av			:		glottal area between the corresponding vocalis-masses
%		am			:		glottal area between the corresponding mucosa-masses
%  	    amin  	    :       minimum area in the glottal passage
%		ke			:		pressure recovery coefficient
%		cetaxv      :		dampingfactor for the vocalismass in x-direction
%		cetazv      :		dampingfactor for the vocalismass in z-direction
%		cetaxm      :		dampingfactor for the mucosamass in x-direction
%		cetazm      :		dampingfactor for the mucosamass in z-direction
%
%
%---------------------------------------------------------------------


xvm = xv - (dv-dm)/2;								    %m


% glottal widths -----------------------------------------------------

% wv = xv-dv/2;											%m
% wm = xm-dm/2;											%m

% all masses at once, results as with the former loops (#77)
J = 1:MAXM;
wv(1,J) = xv(1,J)-dv/2-reshape(Infold.lvoffset(J),1,[])/1e4;   % left fold  [m]
wm(1,J) = xm(1,J)-dm/2-reshape(Infold.lmoffset(J),1,[])/1e4;
wv(2,J) = xv(2,J)-dv/2-reshape(Infold.rvoffset(J),1,[])/1e4;   % right fold [m]
wm(2,J) = xm(2,J)-dm/2-reshape(Infold.rmoffset(J),1,[])/1e4;


% closing flags ------------------------------------------------------
width  = wv(1,J) + wv(2,J);
closed = (xv(1,J)-reshape(Infold.lvoffset(J),1,[])/1e3 == dv/2 & xv(2,J)-reshape(Infold.rvoffset(J),1,[])/1e3 == dv/2) ...
   | (wv(1,J) < 0 & wv(2,J) < 0) | width <= 0;
av(1,J) = width * a;
av(1,closed) = 0;
vc(J) = double(closed);

width  = wm(1,J) + wm(2,J);
closed = (xm(1,J)-reshape(Infold.lmoffset(J),1,[])/1e3 == dv/2 & xm(2,J)-reshape(Infold.rmoffset(J),1,[])/1e3 == dv/2) ...
   | (wm(1,J) < 0 & wm(2,J) < 0) | width <= 0;
am(1,J) = width * a;
am(1,closed) = 0;
mc(J) = double(closed);

contz = (zm<(zv+(thm+thv)/2));


% glottal areas ------------------------------------------------------
 
amin(J) = min(av(1,J),am(1,J));									%m^2

% dampingfactors -----------------------------------------------------

cetaxv(1:2,J) = vc(J) .* cetav_c(1:2,J) + cetav_o(1:2,J);
cetaxm(1:2,J) = mc(J) .* cetam_c(1:2,J) + cetam_o(1:2,J);
cetazv = (contz .* cetaz_c + cetaz_o);
cetazm = (contz .* cetaz_c + cetaz_o);


