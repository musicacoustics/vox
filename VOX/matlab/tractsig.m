function [p_out_mouth, pin_gl_ac, PARTRACT] = ...
   tractsig(ii, PARTRACT, glotarea, out_vf_voc, PARNOISE);

% TRACTSIG calculates the behaviour of the human vocal
% tract for various vowels
% TRACTSIG uses the recursive pressure calculation described in Barjau,
% JASA Vol.105, No.3, Mar.1999, p.1951-1964, especially ec.(8) on p.1956.
%
% Copyright (c) September 1999 by Ulrich Reiter
% last modified 29.6.2000 and 4.11.2000 by Malte Kob
%
% output:	p_out_mouth		pressure at mouth
%					p_out_mouth		pressure at glottis
%         pin_gl_ac     pressure into glottis
%         PARTRACT      struct containing pressure values and
%                       geometrical coefficients
%
% input:	ii            calculation step
%         PARTRACT      struct containing pressure values and
%                       geometrical coefficients
%         	(vowel      number of vowel to be calculated) modified by Daniel Riemann
%         	vowelname   name of vowel to be calculated  end of modification 18.01.2000
%         glotarea      opening area of the glottis, calculated by Nils
%         out_vf_voc    vocal fold out, calculated by Nils (foldsig.m)
%					PARNOISE			struct with data from noisesig

global c GRONT Hndl Xi0 radimproutine

% The waves are row vectors since #77 (were nested structs such as
% pmr2.junction(i).time(k)); index = junction, row = time (1: newest value):
%   pmr2(1:2,i)  outgoing wave in cylinder i
%   ppl2(i)      ingoing wave at junction i (2 to lastj)
%   zmR(1:2,i)   state of the radiation at junction i (lastj)
%   pmR, pmT, ppR, ppT   reflected and transmitted parts

data = get(Hndl.figureNumber, 'UserData');
if ~isstruct(PARTRACT)
   [Bm, Bp, a32, Teta32, A32, rvoc, numcyl, lastj, ~, damp, ...
      ~, ~, ~, ~, ~, ~, ~, ~, Rm] = initract;   % ~: waves as structs, all zero
   PARTRACT = struct();
   PARTRACT.geom = struct('radius', data.radius, 'spacing', data.spacing, ...
      'c', c, 'Xi0', Xi0, 'Bm', Bm, 'Bp', Bp, 'a32', a32, 'Teta32', Teta32, ...
      'A32', A32, 'numcyl', numcyl, 'lastj', lastj, 'rvoc', rvoc, 'damp', damp);
   PARTRACT.Rm = Rm;
   pmr2 = zeros(2,numcyl);
   ppl2 = zeros(1,lastj);
   pmR  = zeros(1,lastj);
   pmT  = zeros(1,numcyl);
   ppR  = zeros(1,numcyl);
   ppT  = zeros(1,numcyl);
   zmR  = zeros(2,lastj);
else
   geom = PARTRACT.geom;
   if ~isequal(data.radius, geom.radius) || ~isequal(data.spacing, geom.spacing) ...
         || ~isequal(c, geom.c) || ~isequal(Xi0, geom.Xi0)
      % the area function changes during the calculation (batch mode,
      % control file, import, editor): coefficients as in initract
      PARTRACT.geom = tractgeometry(geom, data.radius, data.spacing, c, Xi0);
      geom = PARTRACT.geom;
   end
   Bm 		= geom.Bm;
   Bp 		= geom.Bp;
   a32 		= geom.a32;
   Teta32 	= geom.Teta32;
   A32 		= geom.A32;
   numcyl 	= geom.numcyl;
   lastj 	= geom.lastj;
   rvoc 	= geom.rvoc;
   damp 	= geom.damp;
   Rm 		= PARTRACT.Rm;
   pmr2 	= PARTRACT.pmr2;
   ppl2 	= PARTRACT.ppl2;
   pmR 		= PARTRACT.pmR;
   pmT 		= PARTRACT.pmT;
   ppR 		= PARTRACT.ppR;
   ppT 		= PARTRACT.ppT;
   zmR 		= PARTRACT.zmR;
end
i = 2:numcyl;   % junctions between the cylinders
vocarea = pi*(rvoc^2);
Bglotm 	= glotarea/vocarea;    % area ratio at node glottis->VT (outgoing wave)
if glotarea == 0
   Bglotp = 1e10;
else
   Bglotp 	= 1/Bglotm;            % area ratio at node VT->glottis (ingoing wave)
end;
T1m 		= 2*glotarea/(vocarea+glotarea);

% start of calculus routine----------------------------------------------------

pmr2(1,1) = ppR(1) + out_vf_voc*T1m;
%pmr2(1,1) = out_vf_voc;

% reflection and transmission of outgoing wave at input end (glottis)
pmR(1) = out_vf_voc*(Bglotm-1)/(Bglotm+1);
pmT(1) = pmR(1) + out_vf_voc;

% add noise
pmT(1) = pmT(1) + PARNOISE.out(1);

% reflection and transmission of outgoing wave
pmR(i) = pmr2(1,i-1).*(Bm(i)-1)./(Bm(i)+1);     % reflected part of pmr2
pmT(i) = pmR(i) + pmr2(1,i-1);                  % transmitted part of pmr2

% add noise
pmT(i) = pmT(i) + reshape(PARNOISE.out(i), 1, []);

% reflection of outgoing wave at output end; see Barjau ec.(8), p.1956
% zmR = z(t+dt)
% pmR = p_sub(F)(t+dt)
if radimproutine == 1
   zmR(1,lastj) = ...
      zmR(2,lastj)*Teta32 ...
      + A32(1)*pmr2(2,numcyl) ...
      + A32(2)*pmr2(1,numcyl);
   pmR(lastj) = a32*zmR(1,lastj);

   p_out_mouth = pmR(lastj) + pmr2(1,lastj-1);
   %p_out_mouth(lastj)= -pmR(lastj);
elseif radimproutine == 2
   Rm.state(:,2) ...
      = Rm.A*Rm.state(:,1) ...
      + Rm.B*pmr2(1,numcyl);
   pmR(lastj) ...
      = Rm.C*Rm.state(:,1) ...
      + Rm.D*pmr2(1,numcyl);
   Rm.state(:,1) = Rm.state(:,2);
   %	pmR(lastj) = pmr2(1,numcyl) * R;
   p_out_mouth = pmR(lastj) + pmr2(1,lastj-1);
end

% reflection and transmission of ingoing wave
ppR(i) = ppl2(i+1).*(Bp(i)-1)./(Bp(i)+1);       % reflected part of ppl2
ppT(i) = ppR(i) + ppl2(i+1);                    % transmitted part of ppl2

% reflection and transmission of ingoing wave at input end (glottis)
% ppR(1) = ppl2(2)*(Bglotp-1)/(Bglotp+1); % should be valid
ppR(1) = ppl2(2); % modified to match voctract (D)!	% should be erased
% ppT(1) = ppR(1)+ppl2(2); % not in voctract! % should be valid

% pressure reflected to glottis
%p_out_glottis = ppR(1);

% pressure per cylinder as in voctract, and at the mouth (waterfall in combi, #77)
PARTRACT.p_all = [pmr2(1,:) + ppl2(2:lastj), p_out_mouth];

% timeshift of outgoing waves (older values of ppl2 are not used)
pmr2(2,1:numcyl) = pmr2(1,1:numcyl);
zmR(2,lastj)     = zmR(1,lastj);
% end of timeshift

% newest element of outgoing wave (incl. from glottis = from Nils)
% (junction 1 without pmT: modified to match voctract (E))
pmr2(1,i) = ppR(i) + pmT(i);
pmr2(1,i) = damp*pmr2(1,i);
pmr2(1,1) = ppR(1); % line added to match voctract (E)
pmr2(1,1) = damp*pmr2(1,1); % line added to match voctract (E)

% newest element of ingoing wave
ppl2(lastj) = pmR(lastj);
ppl2(i) = pmR(i) + ppT(i);
ppl2(i) = damp*ppl2(i);

% newest element of ingoing wave into vocal folds (to Nils)
pin_gl_ac = pmR(1)+ppT(1);

% for i=1:numcyl;
%   dudu1(i) = pmr2.junction(i).time(1);		% wave runs downstream
%   dudu2(i) = ppl2.junction(i+1).time(1);	% wave runs upstream
%   p_out_mouth(i) = ...
%     dudu1(i)+dudu2(i);
% end
%p_out_mouth(i) = pmr2.junction(numcyl).time(1)
%               + ppl2.junction(numcyl+1).time(1);

% if (GRONT == 2) | (GRONT == 3)
%   mdudu=max(max(abs([dudu1;dudu2;p_out_mouth(1:numcyl)])));
% 	if figflag('Sound pressure in the vocal tract',1) == 1
% 	  plot(1:lastj, [dudu1 pmr2.junction(lastj-1).time(1)], 'r-', ...
%  	   	1:lastj, [dudu2 pmR.junction(lastj).time(1)],    		'b-', ...
%   	  1:lastj, p_out_mouth,		'k-', ...
%       1:lastj, [PARNOISE.out; 0]', 'g-', ...
% 			'Parent', Hndl.tractsigfigplot);
% 	else
% 		Hndl.tractsigfig = figure('visible','on','NumberTitle','off', ...
% 					'Name','Sound pressure in the vocal tract','Units','normalized',...
% 					'Position',[.5 .05 .5 .4]);
% 		set(Hndl.tractsigfig,'MenuBar', 'none');
% 	  Hndl.tractsigfigplot = axes;
% 		plot(1:lastj, [dudu1 pmr2.junction(lastj-1).time(1)], 'r-', ...
%  	   	1:lastj, [dudu2 pmR.junction(lastj).time(1)],    		'b-', ...
%   	  1:lastj, p_out_mouth,       												'k-');
% 	end
% grid on
% axis([-inf inf -mdudu mdudu]);
% axis([-inf inf -1 1]);
%end
PARTRACT.Rm   = Rm;
PARTRACT.pmr2 = pmr2;
PARTRACT.ppl2 = ppl2;
PARTRACT.pmR  = pmR;
PARTRACT.pmT  = pmT;
PARTRACT.ppR  = ppR;
PARTRACT.ppT  = ppT;
PARTRACT.zmR  = zmR;
end

% -------------------------------------------------------------------------
function geom = tractgeometry(geom, radius, spacing, c, Xi0)
% reflection and radiation coefficients of an area function, as in initract
geom.radius  = radius;
geom.spacing = spacing;
geom.c       = c;
geom.Xi0     = Xi0;
numcyl = length(radius);		% number of cylinders constituting the VT model
geom.numcyl = numcyl;
geom.lastj  = numcyl+1;			% index of last junction (=output end)
c0 = c;							% sound speed in air [m/s], GLOBAL!
Fs = round(c0/spacing);			% sampling frequency
dt = 1/Fs;						% time increment [s]
geom.damp = 1-Xi0;
for i = 2:numcyl
   geom.Bm(i) = (radius(i-1)/radius(i))^2;	% Sout/Sin
end
geom.Bm(1) = 1;	% dummy value for division in next line
geom.Bp = 1./geom.Bm;
a = -c0/(2*radius(numcyl));
geom.a32 = a;
b3 = a;
geom.Teta32 = exp(b3*dt);		% matrix Teta for output end
TT21 = ((b3*dt-1)+exp(-b3*dt))/(dt*b3^2);	% 2nd row, 1st col.
TT22 = (1-(1+b3*dt)*exp(-b3*dt))/(dt*b3^2);
TetaT32 = [TT21 TT22];			% matrix	TetaTilde for output end
geom.A32 = geom.Teta32*TetaT32;	% matrix A (1 row, 2 columns) for output end
geom.rvoc = radius(1);
end
