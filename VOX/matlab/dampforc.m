% Calculation of the Dampingforces from a resulting springconstant
%---------------------------------------------------------------------
% dampforc.m
%
%
%
% input:
%
%		x_1		:		x-displacement of masses one timestep T ago
%		z_1		:		z-displacement of masses one timestep T ago
%
%	from cplforc.m
%
%		ftv		:		forces between neighbour vocalis-masses
%		ftm		:		forces between neighbour mucosa-masses
%
%	from nndist.m
%
%		rv			:		distances between neighbour vocalismasses
%		rm			:		distances between neighbour mucosamasses
%
%	from params.m
%
%		k1x		:		springconstant of the spring
%								between the vocalis-mass and the mucosa-mass
%								in x-direction
%		k1z		:		springconstant of the spring
%								between the vocalis-mass and the mucosa-mass
%								in z-direction
%		k2x		:		springconstant of the spring
%								between the vocalis-mass and the boundary
%								in x-direction
%		k2z		:		springconstant of the spring
%								between the vocalis-mass and the boundary
%								in z-direction
%		mv			:		mass of vocalis
%		mm			:		mass of mucosa
%		cetaxv	:		dampingfactor of k2x
%		cetazv	:		dampingfactor of k2z
%		cetaxm	:		dampingfactor of k1x
%		cetazm	:		dampingfactor of k1z
%		cetatxv	:		dampingfactor of springs between vocalismasses
%								(x-component)
%		cetatxm	:		dampingfactor of springs between mucosamasses
%								(x-component)
%		cetatzv	:		dampingfactor of springs between vocalismasses
%								(z-component)
%		cetatzm	:		dampingfactor of springs between mucosamasses
%								(z-component)
%
%
% output:
%
%		fdxv		:		x-component of the dampingforce acting
%								on the vocalis-mass
%		fdxm		:		x-component of the dampingforce acting
%								on the mucosa-mass
%		fdzv		:		z-component of the dampingforce acting
%								on the vocalis-mass
%		fdzm		:		z-component of the dampingforce acting
%								on the mucosa-mass
%
%---------------------------------------------------------------------

xv_1 = x_1(:,1:MAXM);
xm_1 = x_1(:,MAXM+1:2*MAXM);
zv_1 = z_1(:,1:MAXM);
zm_1 = z_1(:,MAXM+1:2*MAXM);

% total spring-constants ---------------------------------------------

kdtxv = ftv ./ rv;
kdtzv = ftv ./ rv;
kdtxm = ftm ./ rm;
kdtzm = ftm ./ rm;
kdxv  = k2x;
kdzv  = k2z;
kdxm  = k1x;
kdzm  = k1z;

% degrees of damping -------------------------------------------------
% basti made spring vector extension

% both folds and all masses at once, the operations in the same order as in the
% former loops over single masses (bit-identical, #77)
J = 1:MAXM;
Dxv(1,J) = 2 * cetaxv(1,J) .* sqrt(lmv(1,J)*kdxv .* reshape(Infold.lmbsfac(J),1,[]));
Dzv(1,J) = 2 * cetazv(1,J) .* sqrt(lmv(1,J)*kdzv .* reshape(Infold.lmbsfac(J),1,[]));
Dxm(1,J) = 2 * cetaxm(1,J) .* sqrt(lmm(1,J)*kdxm .* reshape(Infold.lmmsfac(J),1,[]));
Dzm(1,J) = 2 * cetazm(1,J) .* sqrt(lmm(1,J)*kdzm .* reshape(Infold.lmmsfac(J),1,[]));
Dtxv(1,J) = 2 * cetatxv(1,J) .* sqrt(lmv(1,MAXM).*kdtxv(1,J));
Dtxm(1,J) = 2 * cetatxm(1,J) .* sqrt(lmm(1,MAXM).*kdtxm(1,J));
Dtzv(1,J) = 2 * cetatzv(1,J) .* sqrt(lmv(1,MAXM).*kdtzv(1,J));
Dtzm(1,J) = 2 * cetatzm(1,J) .* sqrt(lmm(1,MAXM).*kdtzm(1,J));
Dxv(2,J) = 2 * cetaxv(2,J) .* sqrt(rmv(1,J)*kdxv .* reshape(Infold.rmbsfac(J),1,[]));
Dzv(2,J) = 2 * cetazv(2,J) .* sqrt(rmv(1,J)*kdzv .* reshape(Infold.rmbsfac(J),1,[]));
Dxm(2,J) = 2 * cetaxm(2,J) .* sqrt(rmm(1,J)*kdxm .* reshape(Infold.rmmsfac(J),1,[]));
Dzm(2,J) = 2 * cetazm(2,J) .* sqrt(rmm(1,J)*kdzm .* reshape(Infold.rmmsfac(J),1,[]));
Dtxv(2,J) = 2 * cetatxv(2,J) .* sqrt(rmv(1,MAXM).*kdtxv(2,J));
Dtxm(2,J) = 2 * cetatxm(2,J) .* sqrt(rmm(1,MAXM).*kdtxm(2,J));
Dtzv(2,J) = 2 * cetatzv(2,J) .* sqrt(rmv(1,MAXM).*kdtzv(2,J));
Dtzm(2,J) = 2 * cetatzm(2,J) .* sqrt(rmm(1,MAXM).*kdtzm(2,J));

% result2ng damping forces -------------------------------------------
if MAXM > 1
   fdxv(:,1) = ...
      -Dxv(:,1) .* (xv(:,1) - xv_1(:,1))/T ...
      + Dxm(:,1) .* ((xm(:,1) - xm_1(:,1)) - (xv(:,1) - xv_1(:,1)))/T ...
      - Dtxv(:,1) .* ((xv(:,1) - x0v0(:,1)) - (xv_1(:,1) - x0v0(:,1)))/T ...
      - Dtxv(:,2) .* ((xv(:,1) - xv(:,2)) - (xv_1(:,1) - xv_1(:,2)))/T;
   fdxm(:,1) = ...
      - Dxm(:,1) .* ((xm(:,1) - xm_1(:,1)) - (xv(:,1) - xv_1(:,1)))/T ...
      - Dtxm(:,1) .* ((xm(:,1) - x0m0(:,1)) - (xm_1(:,1) - x0m0(:,1)))/T ...
      - Dtxm(:,2) .* ((xm(:,1) - xm(:,2)) - (xm_1(:,1) - xm_1(:,2)))/T;
   fdzv(:,1) = ...
      -Dzv(:,1) .* (zv(:,1) - zv_1(:,1))/T ...
      + Dzm(:,1) .* ((zm(:,1) - zm_1(:,1)) - (zv(:,1) - zv_1(:,1)))/T ...
      - Dtzv(:,1) .* ((zv(:,1) - z0v0(1,1:2)') - (zv_1(:,1) - z0v0(1,1:2)'))/T ...
      - Dtzv(:,2) .* ((zv(:,1) - zv(:,2)) - (zv_1(:,1) - zv_1(:,2)))/T;
   fdzm(:,1) = ...
      - Dzm(:,1) .* ((zm(:,1) - zm_1(:,1)) - (zv(:,1) - zv_1(:,1)))/T ...
      - Dtzm(:,1) .* ((zm(:,1) - z0m0(1,1:2)') - (zm_1(:,1) - z0m0(1,1:2)'))/T ...
      - Dtzm(:,2) .* ((zm(:,1) - zm(:,2)) - (zm_1(:,1) - zm_1(:,2)))/T;
end
J = 2:MAXM-1;
fdxv(:,J) = ...
   -Dxv(:,J) .* (xv(:,J) - xv_1(:,J))/T ...
   + Dxm(:,J) .* ((xm(:,J) - xm_1(:,J)) - (xv(:,J) - xv_1(:,J)))/T ...
   - Dtxv(:,J) .* ((xv(:,J) - xv(:,J-1)) - (xv_1(:,J) - xv_1(:,J-1)))/T ...
   - Dtxv(:,J+1) .* ((xv(:,J) - xv(:,J+1)) - (xv_1(:,J) - xv_1(:,J+1)))/T;

fdxm(:,J) = ...
   - Dxm(:,J) .* ((xm(:,J) - xm_1(:,J)) - (xv(:,J) - xv_1(:,J)))/T ...
   - Dtxm(:,J) .* ((xm(:,J) - xm(:,J-1)) - (xm_1(:,J) - xm_1(:,J-1)))/T ...
   - Dtxm(:,J+1) .* ((xm(:,J) - xm(:,J+1)) - (xm_1(:,J) - xm_1(:,J+1)))/T;

fdzv(:,J) = ...
   -Dzv(:,J) .* (zv(:,J) - zv_1(:,J))/T ...
   + Dzm(:,J) .* ((zm(:,J) - zm_1(:,J)) - (zv(:,J) - zv_1(:,J)))/T ...
   - Dtzv(:,J) .* ((zv(:,J) - zv(:,J-1)) - (zv_1(:,J) - zv_1(:,J-1)))/T ...
   - Dtzv(:,J+1) .* ((zv(:,J) - zv(:,J+1)) - (zv_1(:,J) - zv_1(:,J+1)))/T;
fdzm(:,J) = ...
   - Dzm(:,J) .* ((zm(:,J) - zm_1(:,J)) - (zv(:,J) - zv_1(:,J)))/T ...
   - Dtzm(:,J) .* ((zm(:,J) - zm(:,J-1)) - (zm_1(:,J) - zm_1(:,J-1)))/T ...
   - Dtzm(:,J+1) .* ((zm(:,J) - zm(:,J+1)) - (zm_1(:,J) - zm_1(:,J+1)))/T;
fdxv(:,MAXM) = ...
   - Dxv(:,MAXM) .* (xv(:,MAXM) - xv_1(:,MAXM))/T ...
   + Dxm(:,MAXM) .* ((xm(:,MAXM) - xm_1(:,MAXM)) - (xv(:,MAXM) - xv_1(:,MAXM)))/T ...
   - Dtxv(:,MAXM) .* ((xv(:,MAXM) - xv(:,MAXM-1)) - (xv_1(:,MAXM) - xv_1(:,MAXM-1)))/T ...
   - Dtxv(:,MAXM) .* ((xv(:,MAXM) - x0vmaxmp1(:,1)) - (xv_1(:,MAXM) - x0vmaxmp1(:,1)))/T;
fdxm(:,MAXM) = ...
   - Dxm(:,MAXM) .* ((xm(:,MAXM) - xm_1(:,MAXM)) - (xv(:,MAXM) - xv_1(:,MAXM)))/T ...
   - Dtxm(:,MAXM) .* ((xm(:,MAXM) - xm(:,MAXM-1)) - (xm_1(:,MAXM) - xm_1(:,MAXM-1)))/T ...
   - Dtxm(:,MAXM) .* ((xm(:,MAXM) - x0mmaxmp1(:,1)) - (xm_1(:,MAXM) - x0mmaxmp1(:,1)))/T;
fdzv(:,MAXM) = ...
   - Dzv(:,MAXM) .* (zv(:,MAXM) - zv_1(:,MAXM))/T ...
   + Dzm(:,MAXM) .* ((zm(:,MAXM) - zm_1(:,MAXM)) - (zv(:,MAXM) - zv_1(:,MAXM)))/T ...
   - Dtzv(:,MAXM) .* ((zv(:,MAXM) - zv(:,MAXM-1))-(zv_1(:,MAXM) - zv_1(:,MAXM-1)))/T ...
   - Dtzv(:,MAXM) .* ((zv(:,MAXM) - z0vmaxmp1(1,1:2)')-(zv_1(:,MAXM) - z0vmaxmp1(1,1:2)'))/T;
fdzm(:,MAXM) = ...
   - Dzm(:,MAXM) .* ((zm(:,MAXM) - zm_1(:,MAXM)) - (zv(:,MAXM) - zv_1(:,MAXM)))/T ...
   - Dtzm(:,MAXM) .* ((zm(:,MAXM) - zm(:,MAXM-1)) - (zm_1(:,MAXM) - zm_1(:,MAXM-1)))/T ...
   - Dtzm(:,MAXM) .* ((zm(:,MAXM) - z0mmaxmp1(1,1:2)') - (zm_1(:,MAXM) - z0mmaxmp1(1,1:2)'))/T;




if MAXM < 1
   fdxv(i,1) = ...
      -Dxv(i,1) * (xv(i,1) - xv_1(i,1))/T ...
      + Dxm(i,1) * ((xm(i,1) - xm_1(i,1)) - (xv(i,1) - xv_1(i,1)))/T ...
      - Dtxv(i,1) * ((xv(i,1) - x0v0(i,1)) - (xv_1(i,1) - x0v0(i,1)))/T ...
      - Dtxv(i,2) * ((xv(i,1) - x0vmaxmp1) - (xv_1(i,1) - x0vmaxmp1))/T;
   fdxm(i,1) = ...
      - Dxm(i,1) * ((xm(i,1) - xm_1(i,1)) - (xv(i,1) - xv_1(i,1)))/T ...
      - Dtxm(i,1) * ((xm(i,1) - x0mmaxmp1) - (xm_1(i,1) - x0mmaxmp1))/T ...
      - Dtxm(i,2) * ((xm(i,1) - x0mmaxmp1) - (xm_1(i,1) - x0mmaxmp1))/T;
   fdzv(i,1) = ...
      -Dzv(i,1) * (zv(i,1) - zv_1(i,1))/T ...
      + Dzm(i,1) * ((zm(i,1) - zm_1(i,1)) - (zv(i,1) - zv_1(i,1)))/T ...
      - Dtzv(i,1) * ((zv(i,1) - z0v0(1,i)) - (zv_1(i,1) - z0v0(1,i)))/T ...
      - Dtzv(i,2) * ((zv(i,1) - z0vmaxmp1) - (zv_1(i,1) - z0vmaxmp1))/T;
   fdzm(i,1) = ...
      - Dzm(i,1) * ((zm(i,1) - zm_1(i,1)) - (zv(i,1) - zv_1(i,1)))/T ...
      - Dtzm(i,1) * ((zm(i,1) - z0m0(1,i)) - (zm_1(i,1) - z0m0(1,i)))/T ...
      - Dtzm(i,2) * ((zm(i,1) - z0mmaxmp1) - (zm_1(i,1) - z0mmaxmp1))/T;
end

if GRON   % only for the display in siggi; one more row per sample
   testfdxv1(n,1:MAXM) = fdxv(1,:);
   testfdxv2(n,1:MAXM) = fdxv(2,:);
   testfdxm1(n,1:MAXM) = fdxm(1,:);
   testfdxm2(n,1:MAXM) = fdxm(2,:);
   testfdzv1(n,1:MAXM) = fdzv(1,:);
   testfdzv2(n,1:MAXM) = fdzv(2,:);
   testfdzm1(n,1:MAXM) = fdzm(1,:);
   testfdzm2(n,1:MAXM) = fdzm(2,:);
end