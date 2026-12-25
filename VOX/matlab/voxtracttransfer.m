function T = voxtracttransfer(geo, f, opt)
%VOXTRACTTRANSFER  Transfer function of the vocal tract without time loop
%   T = VOXTRACTTRANSFER(GEO, F, OPT) calculates the transfer function of the
%   vocal tract for the frequencies F [Hz] in the frequency domain (#82).
%   GEO describes the shape from the glottis to the lips, either
%      GEO.radius, GEO.spacing   cylinders of equal length (stairs) [m]; a
%                                matrix holds one shape per column
%      GEO.tubes                 cones, one row [length, left radius, right
%                                radius] per tube, see radiusconvert [m]
%   With GEO.helmholtz (volume, length, area and cavity, see voxhelmholtz) GEO
%   describes only the part behind the mouth cavity; the mouth is a Helmholtz
%   resonator at its end (#84): compliance of the volume, mass of the neck,
%   radiation of the model, the wall losses of the model. The four values can
%   be rows, one resonator per column.
%   OPT has the fields
%      damping   stairs: loss per cylinder (Xi0), tubes: viscothermal
%                constant (XI), as data.properties.damping
%      radimp    radiation at the lips, 1: low f, 2: all f (piston)
%      c, rho    speed of sound [m/s] and density of the air [kg/m^3]
%
%   T.mouth  pressure at the mouth. Stairs: spectrum of the result of Tract
%            Calc (impulse 1 into the first cylinder); tubes: per particle
%            velocity 1 m/s at the glottis
%   T.far    pressure in 1 m distance per volume velocity 1 m^3/s at the
%            glottis; this one tells how loud a resonance is outside: the
%            pressure at the mouth also rises when closed lips keep the
%            sound inside
%   Rows of the results: frequencies, columns: shapes.
%
%   The stairs are the equations of voctract with every delay of one step
%   replaced by q = exp(-j*2*pi*f*dt), so both give the same result. The
%   tubes are cones with spherical waves (transfer matrices) and the wall
%   losses of ctim2.
%
%   See also voctract, ctim2, voxtractvary, voxhelmholtz.

f = f(:);
if isfield(geo, 'tubes')
    T = tubes(geo, f, opt);
else
    T = stairsmodel(geo, f, opt);
end
end

% -------------------------------------------------------------------------
function T = stairsmodel(geo, f, opt)
% From the lips to the glottis: u outgoing, v ingoing wave of a cylinder
radius  = geo.radius;
spacing = geo.spacing;
if isvector(radius)
    radius = radius(:);
end
n  = size(radius, 1);
Fs = round(opt.c/spacing);              % as in voctract
q  = exp(-2j*pi*f/Fs);
d  = (1 - opt.damping)*q;               % one step with wall loss
S  = pi*radius.^2;
if isfield(geo, 'helmholtz')
    H     = geo.helmholtz;
    loss  = -log(1 - opt.damping)*opt.c/spacing;       % per second
    Rneck = tubesend(sqrt(H.area/pi), 2j*pi*max(f, 1e-3), opt);
    [Z, ratio, Zrad] = resonator(H, f, loss, loss, Rneck, opt);
    Z0    = opt.rho*opt.c/S(n,:);
    Rend  = (Z - Z0)./(Z + Z0);
    u     = ones(size(Rend));
    v     = d.*Rend;
    flow  = (1 - Rend)/Z0.*ratio;
    mouth = flow.*Zrad;
else
    [Rend, Tend] = stairsend(radius(n,:), Fs, q, opt);
    u = ones(numel(f), size(radius, 2));
    v = q.*Rend;
    mouth = Tend + v;                   % voctract: pressure at the lips
    flow  = (1 - Rend).*S(n,:)/(opt.rho*opt.c);
end
for i = n:-1:2
    r  = (S(i-1,:) - S(i,:))./(S(i-1,:) + S(i,:));
    u1 = (u./d + r.*v)./(1 + r);
    v  = d.*(r.*u1 + (1 - r).*v);
    u  = u1;
end
in      = u - d.*v;                     % closed glottis, impulse 1
T.mouth = mouth./in;
T.far   = 1j*2*pi*f*opt.rho/(4*pi).*flow./(in.*S(1,:)/(opt.rho*opt.c));
end

% -------------------------------------------------------------------------
function [R, T] = stairsend(r, Fs, q, opt)
% reflection and transmission of the lips, as in voctract
if opt.radimp == 2
    fmax = round(Fs/2);
    k    = 2*pi*(0:100:fmax)/opt.c;
    R    = zeros(numel(q), numel(r));
    T    = R;
    for m = 1:numel(r)
        kd = k*2*r(m);
        z  = 1 - 2*besselj(1, kd)./kd + 2j*mstruv(kd)./kd.^2;
        z(isnan(z)) = 0;
        R(:,m) = fir((z - 1)./(z + 1), q);
        T(:,m) = fir(2*z./(z + 1), q);
    end
else
    dt = 1/Fs;
    b  = -opt.c./(2*r);
    E  = exp(b*dt);
    A1 = E.*((b*dt - 1) + exp(-b*dt))./(dt*b.^2);
    A2 = E.*(1 - (1 + b*dt).*exp(-b*dt))./(dt*b.^2);
    R  = b.*(A2 + A1.*q)./(1 - E.*q);
    T  = 1;                             % voctract adds the outgoing wave
end
end

function H = fir(X, q)
% impulse response of voctract for the spectrum X, first half
h = real(ifft([X, fliplr(X)]));
H = polyval(fliplr(h(1:end/2)), q);
end

% -------------------------------------------------------------------------
function [Z, ratio, Zrad] = resonator(H, f, losscavity, lossneck, R, opt)
% impedance Z at the entrance of the cavity, flow of the neck / flow into
% the cavity, radiation impedance; the losses replace s by s + loss, as for
% waves in a tube
s     = 2j*pi*max(f, 1e-3);
Zrad  = opt.rho*opt.c./H.area.*(1 + R)./(1 - R);
Zneck = (s + lossneck).*opt.rho.*H.length./H.area + Zrad;
Y     = (s + losscavity).*H.volume/(opt.rho*opt.c^2);
Z     = 1./(Y + 1./Zneck);
ratio = Z./Zneck;
end

% -------------------------------------------------------------------------
function T = tubes(geo, f, opt)
tub = geo.tubes;
s = 2j*pi*max(f, 1e-3);
A = 1;  B = 0;  C = 0;  D = 1;          % [p; U] left = [A B; C D]*[p; U] right
for i = 1:size(tub, 1)
    L  = tub(i,1);  r1 = tub(i,2);  r2 = tub(i,3);
    r  = sqrt((r1^2 + r1*r2 + r2^2)/3);
    G  = s/opt.c + opt.damping*sqrt(s)/(sqrt(2)*r*opt.c^1.5);
    ch = cosh(G*L);  sh = sinh(G*L);
    g  = (r2 - r1)/L;                   % 0: cylinder
    Y1 = pi*r1^2./(s*opt.rho);
    Y2 = pi*r2^2./(s*opt.rho);
    % spherical waves: r*p is a plane wave, U = -Y*dp/dx
    a1 = (r2*ch - g*sh./G)/r1;
    b1 = r2*sh./(G.*Y2)/r1;
    c1 = Y1/r1.*(g*a1 + r2*G.*sh - g*ch);
    d1 = Y1/r1.*(g*b1 + r2*ch./Y2);
    [A, B, C, D] = deal(A.*a1 + B.*c1, A.*b1 + B.*d1, C.*a1 + D.*c1, C.*b1 + D.*d1);
end
if isfield(geo, 'helmholtz')
    H    = geo.helmholtz;
    loss = @(r) opt.damping*sqrt(s)./(sqrt(2)*r*sqrt(opt.c));
    [Z, inneck, Zrad] = resonator(H, f, loss(sqrt(H.volume./H.cavity/pi)), ...
        loss(sqrt(H.area/pi)), tubesend(sqrt(H.area/pi), s, opt), opt);
else
    rend = tub(end,3);
    R    = tubesend(rend, s, opt);
    Z    = opt.rho*opt.c/(pi*rend^2)*(1 + R)./(1 - R);
    Zrad = Z;
    inneck = 1;
end
ratio = inneck./(C.*Z + D);             % flow at the lips / flow at the glottis
T.mouth = pi*tub(1,2)^2*ratio.*Zrad;
T.far   = s*opt.rho/(4*pi).*ratio;
end

function R = tubesend(r, s, opt)
% reflection of the lips with radius r
if opt.radimp == 2
    kd = 2*abs(s)/opt.c.*r;
    z  = 1 - 2*besselj(1, kd)./kd + 2j*mstruv(kd)./kd;
    R  = (z - 1)./(z + 1);
else
    R  = -1./(1 + s*2.*r/opt.c);
end
end
