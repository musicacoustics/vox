% extract the combicalc stuff for better readability

% (the parameter mode stored its profiles here when PROFILE was set and
% then calculated; parametermode('save') stores them itself since #74)

CALC = 1;
setenable(CALC)

Infold.combicalc = 1;

% control file (Control checkbox, parameter mode, vox('setcontrol')):
% subglottal pressure, vocal fold tension, mouth opening and positions of
% the vocal folds over time, applied in every sample (#74; replaces the
% FE mode, which read FE*.txt here and in parameterfile_var)
controlname = voxcontrolfile();

% stairs: the sample frequency has to be an integer part of the rate of the
% tract model, which depends on the vowel; set the nearest one (#79; was an
% error in the time loop, "Fs must be 67803/n", that left VOX locked). The
% field keeps the frequency chosen by the user for the next vowels.
if get(Hndl.TractCalcMode, 'Value') ==  1
    chosenrate = Fs;
    lastchange = getappdata(Hndl.FsStr, 'voxcombirate');   % [chosen, set]
    if ~isempty(lastchange) && lastchange(2) ==  Fs
        chosenrate = lastchange(1);
    end
    [combirate, countmax] = voxcombirate(get(Hndl.VOWEL, 'value'), chosenrate);
    if combirate ~=  Fs
        fprintf('combi: sample frequency changed from %g to %g Hz, it has to fit the vocal tract of this vowel (stairs)\n', Fs, combirate);
        Fs = combirate;
        set(Hndl.FsStr, 'String', num2str(Fs));
        set(Hndl.Fs, 'value', Fs);
        setappdata(Hndl.FsStr, 'voxcombirate', [chosenrate, combirate]);
    end
end

% combicalc loop init
n_samples = ceil(TMAX/1000*Fs);%mo: /1000 für ms
t         = [0:n_samples-1]/Fs;   % time beam for graphic display
kk        = 1;

if n_samples > 0
    % combicalc loop
    for ii = 1:n_samples
        data = get(Hndl.figureNumber, 'UserData');
        % do it only once...combicalc init
        if ii ==  1
            %display('eins');
            % same name as vox('input') looks for (was built separately there)
            combi_filename = [voxcombiname() '  '];
            control_init; % call script for initial parameter definitions
            if ~isempty(controlname)   % values of the control file per sample
                disp(['combi: control file ' controlname]);
                ctrlstate   = voxcontrolapply('init', controlname, t);
                % back to the values before the calculation also after an
                % error (on the normal way this is done before saving)
                ctrlcleanup = onCleanup(@() voxcontrolapply('restore', ctrlstate));
            end
            timeindex = 1;  % initialize timeindex for batch
            if BATCH % called only once
                % values before the run: the modulation started from the
                % last modulated values of the previous run before (#74)
                batchbase = struct('tvakt', Infold.tvakt, 'ptg', Infold.ptg, 'radius', data.radius);
                modvar.actstr = Infold.tvakt;
                modvar.subpre = Infold.ptg;
                modvar.radius = data.radius;
                [control1, control2, control3, timevector] = controlfile('call',n_samples,'',Fs,modvar);  % call function for parameter definition
            end;
            if Infold.register ==  0   % loaded fold file
                value = 1;
                % Load file, if available. Otherwise, give empty plot and message in title
                file = SD_NAMES(value,:);
                if file(9) ==  '0'
                    file = 'out_vf_n00000';
                end
                file(file ==  ' ') = []; % get rid of extra blanks in filename
                try
                    foldfile  = load(voxoutdir(file));   % hier werden y, filename etc überschrieben! (in out/, #29)
                    if foldfile.data.Fs ==  Fs    % file Fs = global Fs -> do nothing
                    elseif foldfile.data.Fs > Fs
                        disp('decimate vocal fold signal...');
                        foldfile.data.y = decimate(foldfile.data.y,round(foldfile.data.Fs/Fs));
                        if rem(foldfile.data.Fs,Fs) ~=  0
                            warning('sample rate of fold file is not integer*Fs!');
                        end;
                        data.Fs = Fs;
                    else
                        disp('interpolate vocal fold signal...');
                        foldfile.data.y = interp(foldfile.data.y,round(Fs/foldfile.data.Fs));
                        if rem(foldfile.data.Fs,Fs) ~=  0
                            warning('sample rate of fold file is not Fs/integer!');
                        end;
                        data.Fs = Fs;
                    end;
                    fileout = foldfile.data.y;
                catch
                    error('vocal fold file not present!');
                end; % of try - catch
                out_vf_trach = 0;
                minarea      = glotareadefault;
                % the fold signal is the pressure of the plane wave that the
                % glottal flow sends into the vocal tract, p = U*rho*c/A
                % (press.m: pinak = sum_u*z_voc_1; params.m: z_voc_1 =
                % rho*c/(pi*rvoc^2)), so the flow follows exactly with the
                % rvoc of the fold file: U = p*A/(rho*c) (#49)
                if isfield(foldfile.data, 'Infold') && isfield(foldfile.data.Infold, 'rvoc')
                    filervoc = foldfile.data.Infold.rvoc;
                else
                    filervoc = rvocdefault/1000;   % default of iniinfold [m]
                end
                fileflowfac = pi*filervoc^2/(rho*c);
            end;  % of if Infold.register ==  0

            % video stuff
            if noisemovflag
                % avifile has been removed: VideoWriter (find a free file name)
                noisenum = voxnextnum(fullfile(WORKDIR, 'out'), 'noisemov_');   % counting could pick a number in use
                Hndl.noisemov = VideoWriter(fullfile(WORKDIR, 'out', ['noisemov_' noisenum '.avi']), 'Motion JPEG AVI');
                Hndl.noisemov.FrameRate = 20;
                Hndl.noisemov.Quality   = 100;
                open(Hndl.noisemov);
            end

            % initiate movie file
            Hndl.movisgood  = -1;
            Hndl.foldmovfig = '';
            if GRONF & MOV
                % find free filename (above the highest combimov_*.avi/.fig;
                % counting the files could pick a number in use)
                movnum     = voxnextnum(fullfile(WORKDIR, 'out'), 'combimov_');   % was named datetime (hides the function)
                movfilename = fullfile(WORKDIR, 'out', ['combimov_' movnum '.avi']);
                % make movie file (avifile has been removed: VideoWriter);
                % this created Hndl.noisemov before, so no frames were written
                try
                    Hndl.mov = VideoWriter(movfilename, 'Motion JPEG AVI');
                    Hndl.mov.FrameRate = 20;
                    Hndl.mov.Quality   = 100;
                    open(Hndl.mov);
                    disp(['initialized movie file: ' movfilename]);
                    Hndl.movisgood = 1;
                catch err
                    disp(['could not init movie file: ' err.message]);
                end
                Hndl.foldmovfig = fullfile(WORKDIR, 'out', ['combimov_' movnum '.fig']);
            end

            Hndl.mainwaitfigure = voxwaitbar(0, 'Calculating combined fold/tract signal...');
            voxwaterfall('start', n_samples, 1000*n_samples/Fs, 10);
            voxdrawdue('last', n_samples);

            % why is this:
            BRK      = 0;
            QUIT     = 0;
            glotarea = 0;
        end   % of if combicalc init

        % fold signal from a file shorter than Duration: stop at its end and
        % keep the result, as Break does (was: index error in fileout(ii))
        if Infold.register ==  0 && ii > numel(fileout)
            disp(sprintf('combi: the fold signal of the file ends after %d samples (%.1f ms), the calculation stops there', ...
                numel(fileout), 1000*numel(fileout)/Fs)); %#ok<DSPSP>
            break
        end

%        Hndl.mainwaitfigure = waitbar(ii/n_samples, Hndl.mainwaitfigure);
        Hndl.mainwaitfigure = voxwaitbar(ii/n_samples);

        % makes it possible to end calculation
        if BRK
            disp('combibreak');
            break
        end
        Infold.k = ii;      % parameter for foldsig


        % batch mode stuff
        if BATCH
            % at each timesegment, the according control segment is executed
            if ii/Fs*1000 >=  timevector(timeindex)
                eval(eval('control1(timeindex,:);'));
                eval(eval('control2(timeindex,:);'));
                eval(eval('control3(timeindex,:);'));
                set(Hndl.figureNumber,'UserData',data);
                try
                    areas3('refresh');
                end
                timeindex = timeindex + 1;
            end;
            if IMPORT & (ii <=  size(data.importradius,1))
                data        = get(Hndl.figureNumber,'Userdata');
                data.radius = data.importradius(ii,:);
                % glottal width wimp = [left right]: x of the anterior
                % positions Infold.wmaxla/wmaxra [um] (params.m); the scalar
                % Infold.wmax of the former fold model no longer exists (#58)
                if ii ==  1  % open glottis
                    Infold.wmaxold = [Infold.wmaxla(1), Infold.wmaxra(1)];
                    wimp           = Infold.xmax*1000*[1 1];
                    flag = 0;
                end

                % smoothly closing glottis
                flag = flag +1;
                if flag ==  1
                    delta = floor((wimp-Infold.wmaxold)/200);
                end
                if (ii > data.phonsamples(1)-200) & (ii < data.phonsamples(1))
                    wsel       = wimp > Infold.wmaxold;
                    wimp(wsel) = wimp(wsel) - delta(wsel);
                end
                if ii ==  data.phonsamples(1)
                    wimp = Infold.wmaxold;
                end
                % smoothly opening glottis
                if (ii > data.phonsamples(end)-200) & (ii < data.phonsamples(end))
                    wsel       = wimp < Infold.xmax*1000;
                    wimp(wsel) = wimp(wsel) + delta(wsel);
                end
                if ii ==  data.phonsamples(end)
                    wimp = Infold.xmax*1000*[1 1];
                end
                Infold.wmaxla(1) = wimp(1);
                Infold.wmaxra(1) = wimp(2);


                set(Hndl.figureNumber,'UserData',data);
                vox('refreshtvakt','strsli');
                try
                    areas3('refresh');
                end
                try
                    foldmod('refreshwmax','strsli');
                end
            end
        end;

        % control file: pressure, tension, positions, mouth of this sample
        % (after the batch mode, so that the control file wins) (#74)
        if ~isempty(controlname)
            voxcontrolapply('apply', ctrlstate, ii);
        end


        % == == == == == == == == == == == == == == == == == == == == == == == == == == =
        % call Vocal Folds calculation program
        % == == == == == == == == == == == == == == == == == == == == == == == == == == =
        % == == == == == == == == == == == == == == == == == == == == == == == == == == =
        if Infold.register ==  0   % use sample from fold file
            out_vf_voc = fileout(ii);
            % glottal flow of this sample (no foldsig, so PARFOLD is empty);
            % used by noisesig and the display of sum_uccm (#49)
            PARFOLD.var.flow = out_vf_voc*fileflowfac;
        else
            [out_vf_voc, out_vf_trach, minarea, PARFOLD] ....
                = foldsig(PARFOLD);
        end;

        % == == == == == == == == == == == == == == == == == == == == == == == == == == =
        % get glottal opening area (new value in foldsig->PARFOLD!
        if FOLD
            glotarea = minarea;   % vocal fold area [m^2]
        else
            glotarea = glotareadefault; %1 cm^2
        end;

        % == == == == == == == == == == == == == == == == == == == == == == == == == == =
        % Add glottal noise pressure to the signal
        data = get(Hndl.figureNumber, 'UserData');
        if get(Hndl.TractCalcMode, 'value') ==  1   % stairs
            radius = data.radius(:);
            spacing = data.spacing;
        elseif   get(Hndl.TractCalcMode, 'value') ==  2      % tubes
            areas3('tubecalc');
            data    = get(Hndl.figureNumber, 'UserData');
            radius  = data.radius(data.newradius);
            spacing = data.spacing*(data.newradius-1);
        elseif   get(Hndl.TractCalcMode, 'value') ==  4      % import
            radius  = data.radius(:);
            spacing = data.spacing;
        end;
        if ii ==  1   % initialize PARNOISE
            PARNOISE.out = zeros(length(radius),1); % no noise
            PARNOISE.vortices   = []; % no vortices yet
            PARNOISE.shedtimer = 0;
            PARNOISE.dampdB = DAMPDB;
        end;
        if NOISE
            PARNOISE = noisesig(PARNOISE, PARFOLD.var.flow, ...
                glotarea, radius, spacing, ii);
            %  glotnoise = NoiseFactor*rand*PARFOLD.var.flow*glotarea;   % to be improved!
        end;

        % == == == == == == == == == == == == == == == == == == == == == == == == == == =
        % call Vocal Tract calculation program
        % == == == == == == == == == == == == == == == == == == == == == == == == == == =

        if SD_NAMES(2,7:8) ==  'fi'   % no vocal tract;
            % replace vocaltract by transmission without delay
            p_out_mouth = out_vf_voc;
            pin_gl_ac = 0;
        else
            data = get(Hndl.figureNumber, 'UserData');
            if get(Hndl.TractCalcMode, 'Value') ==  1   % segment calc.
                % == == == == == == == == == == == == == == == == == == == == == == == == == == =
                % loop for calculation of countmax*tractsignal
                % == == == == == == == == == == == == == == == == == == == == == == == == == == =
                % (countmax steps per sample, see voxcombirate)
                for count = 1:countmax
                    %          [p_out_all(ii,:), pin_gl_ac, PARTRACT] = tractsig(ii, ...
                    %            PARTRACT, vowelname, glotarea, out_vf_voc, PARNOISE);
                    [p_out_mouth, pin_gl_ac, PARTRACT] = tractsig(ii, ...
                        PARTRACT, glotarea, out_vf_voc, PARNOISE);
                end;
                Infold.pin_gl_ac = pin_gl_ac;
            elseif   get(Hndl.TractCalcMode, 'Value') ==  2 % tube calc.
                if BRK   % Break during the fold step: ctim2 would return
                    disp('combibreak');   % without assigning its outputs
                    break
                end
                areas3('tubecalc');
                sizetubes = size(data.tubes,1);
                % tubes: conical segments, new calculation since November
                % 2026 (#64, method M2: coneprepare.m, conestep.m,
                % docs/conical-tubes.md); coupling to the folds as in the
                % stairs branch (#50): glottal area, pin_gl_ac; radiation
                % as in tractsig
                [p_out_mouth, pin_gl_ac, PARCTIM] ...
                    = ctim2(data.tubes, 0, data.properties.damping, ii, PARCTIM, ...
                    out_vf_voc, PARNOISE, glotarea, radimproutine);
                Infold.pin_gl_ac = pin_gl_ac;
                y_out_all(:,ii) = PARCTIM.p_boundaries;   % tube ends, glottis to mouth (sizetubes+1)
                % p_out_mouth from ctim2: pressure at the mouth end (was
                % y_out_all(sizetubes,ii), the left end of the last tube)
                data.out.t        = t(1:ii);
                data.out.segments = 1:sizetubes+1;
                data.out.h        = y_out_all;
            elseif   get(Hndl.TractCalcMode, 'Value') ==  4 % import
                [p_out_mouth, pin_gl_ac, PARTRACT] = tractsig(ii, ...
                    PARTRACT, glotarea, out_vf_voc, PARNOISE);
                Infold.pin_gl_ac = pin_gl_ac;
            end
        end;

        % pressures along the tract for the waterfall plot; stairs and import had
        % none in combi (#77)
        if ~isequal(SD_NAMES(2,7:8), 'fi')
            if get(Hndl.TractCalcMode, 'Value') ~=  2
                if ii ==  1
                    y_out_all = zeros(numel(PARTRACT.p_all), n_samples);
                end
                y_out_all(:,ii) = PARTRACT.p_all;
            end
            % shape of the tract beside the curves (#87); a control file, the
            % batch mode or the editor may change it during the calculation
            if ii ==  1 || ~isequal(data.radius, shaperadius)
                shaperadius = data.radius;
                if get(Hndl.TractCalcMode, 'Value') ==  2
                    tractshape = voxtractshape(data.tubes);
                else
                    tractshape = voxtractshape(data.radius, data.spacing);
                end
                voxwaterfall('shape', tractshape);
            end
            if GRONT ==  1 || GRONT ==  3
                voxwaterfall(ii, 1000*t, y_out_all);   % draws only the new samples
            end
        end

        % == == == == == == == == == == == == == == == == == == == == == == == == == == =
        % Generate Mouth signal
        sample(ii)           = ii;    % vector with sample indices
        out_y(ii)            = p_out_mouth;  % signal tract -> mouth
        out_vf_voc_vek(ii)   = out_vf_voc;   % signal glot. -> tract
        out_vf_trach_vek(ii) = out_vf_trach; % signal glot. -> trach
        time                 = sample/Fs*1000;
        glotnoise_vek(ii)    = sum(abs(PARNOISE.out)); % noise  @glottis
        pin_gl_ac_vek(ii)    = pin_gl_ac;    % signal tract -> glottis
        minareamm(ii)        = minarea*1e6;
        minareamm(ii)        = minarea*1e6;
        rvocmm(ii)           = pi*Infold.rvoc^2*1e6;
        ys0(ii)              = Infold.ptg;
        sum_uccm(ii)         = PARFOLD.var.flow*1e6; %#ok<SAGROW> as the vectors above

        % == == == == == == == == == == == == == == == == == == == == == == == == == == =
        % Graphic output of intermediate signals
        if GRON && voxdrawdue(ii)   % every 5th sample (#77)
            time    = [1:ii]/Fs*1000;
            Vektor1 = [minareamm; rvocmm; out_y; glotnoise_vek; sum_uccm];
            Vektor2 = [out_vf_voc_vek; out_vf_trach_vek; pin_gl_ac_vek; ys0];
            Vector3 = Infold.w0lp(1);
            if (voxfigflag('Sound pressure during calculation',1) ==  1)&(ii>1)   %
                set(0,'CurrentFigure',Hndl.infofigure)
                yaxe = Hndl.infofig.yaxe;
                voxsignals({Hndl.infofig.sig1, Hndl.infofig.sig2}, yaxe, time, {Vektor1, Vektor2}, 10);
                ylimit1 = get(yaxe(1),'YLim');
                ylimit2 = get(yaxe(2),'YLim');
                yinc1   = (ylimit1(2)-ylimit1(1))/5;
                yinc2   = (ylimit2(2)-ylimit2(1))/5;
                voxsetchanged(yaxe(1),'YTick',[ylimit1(1):yinc1:ylimit1(2)])
                voxsetchanged(yaxe(2),'YTick',[ylimit2(1):yinc2:ylimit2(2)])
%                 if time > 0.03
%                     display('hallo')
%                 end
                %label('p_{sup} (r), p_{sub} (g), p_{s0} (b) [Pa], A_{glot} [mm^2] (m)');
            else   % initialize output
                if (voxfigflag('Sound pressure during calculation',1) ==  1)
                    close(Hndl.infofigure);
                end
                Scrsize   = get(0,'Screensize');
                Scrwidth  = Scrsize(3);
                Scrheight = Scrsize(4);

                Hndl.infofigure = figure('visible','on','NumberTitle','off', ...
                    'Name','Sound pressure during calculation','Units','Pixels',...
                    'Position',[15 40 620 370]);
                [Hndl.infofig.yaxe,Hndl.infofig.sig1,Hndl.infofig.sig2] ...
                    = plotyy(time,Vektor1, time,Vektor2);

                yaxe = Hndl.infofig.yaxe;
                sig1 = Hndl.infofig.sig1;
                sig2 = Hndl.infofig.sig2;

                set(sig1,    'LineStyle',':')
                set(sig1(1), 'Color','k')
                set(sig1(2), 'Color','m')
                set(sig1(3), 'Color','b')
                set(sig1(4), 'Color','c')
                set(sig1(5), 'Color','r')
                set(sig2,    'LineStyle','-')
                set(sig2(1), 'Color','b')
                set(sig2(2), 'Color','g')
                set(sig2(3), 'Color','c')
                set(sig2(4), 'Color','k')
                set(yaxe(1), 'YLimMode', 'auto');
                set(yaxe(2), 'YLimMode', 'auto');
                xlabel('Time [ms]');
                set(get(yaxe(1),'Ylabel'),'String','A_{g} (k), A_{VT} (m) [mm^2], p_{m} (b), noise (c) [Pa], u (r) [mm^3/s]');
                set(get(yaxe(2),'Ylabel'),'String','p^{g} (b), p_{g} (g), p_{in} (c), p_{s0} (k) [Pa]');
                voxcolor(Hndl.infofigure);   % black (k) lines follow the theme
            end
        end; % of GRONs
    end; % end combicalc main loop

    disp('loop end');
    % signals: all samples, so that earlier parts can be shown afterwards
    if GRON && exist('yaxe', 'var') && all(ishghandle(yaxe)) && numel(out_y) > 1
        voxsignals({Hndl.infofig.sig1, Hndl.infofig.sig2}, yaxe, (1:numel(out_y))/Fs*1000, ...
            {[minareamm; rvocmm; out_y; glotnoise_vek; sum_uccm], ...
            [out_vf_voc_vek; out_vf_trach_vek; pin_gl_ac_vek; ys0]}, 10, true);
        ylimit1 = get(yaxe(1),'YLim');
        ylimit2 = get(yaxe(2),'YLim');
        yinc1   = (ylimit1(2)-ylimit1(1))/5;
        yinc2   = (ylimit2(2)-ylimit2(1))/5;
        set(yaxe(1),'YTick',ylimit1(1):yinc1:ylimit1(2))
        set(yaxe(2),'YTick',ylimit2(1):yinc2:ylimit2(2))
    end
    if exist('y_out_all', 'var')
        ncalc = min(numel(out_y), size(y_out_all,2));   % less than n_samples after Break
        y_out_all = y_out_all(:,1:ncalc);
        data.out.t        = t(1:ncalc);   % stairs: were those of an earlier Tract Calc
        data.out.segments = 1:size(y_out_all,1);
        data.out.h        = y_out_all;
        data.out.shape    = tractshape;   % at the end of the calculation (#87)
        if GRONT ==  1 || GRONT ==  3
            voxwaterfall('end', 1000*data.out.t, y_out_all);
        end
    end

    % control file: pressure, tension, positions and area function back to
    % the values before the calculation; the values used are kept with the
    % result (data.control)
    if ~isempty(controlname)
        voxcontrolapply('restore', ctrlstate);
        if ~isempty(ctrlstate.mouthidx)
            data.radius = ctrlstate.radius;
        end
        nused = numel(out_y);
        data.control = struct('file', controlname, 'names', {ctrlstate.names}, ...
            'values', ctrlstate.values(1:nused, :));
    elseif isfield(data, 'control')
        data = rmfield(data, 'control');   % of a loaded controlled result
    end
    % batch mode: active stress, subglottal pressure and tract radii back to
    % the values before the run; they kept the last modulated values, and
    % every further run started from there (#74)
    if BATCH && exist('batchbase', 'var')
        Infold.tvakt = batchbase.tvakt;
        Infold.ptg   = batchbase.ptg;
        data.radius  = batchbase.radius;
        batchdata = get(Hndl.figureNumber, 'UserData');
        batchdata.radius = batchbase.radius;
        set(Hndl.figureNumber, 'UserData', batchdata);
        vox('refreshptg', 'strsli');
        vox('refreshtvakt', 'strsli');
    end

    if ishghandle(Hndl.mainwaitfigure)   % vox('break') may have closed it already
        close(Hndl.mainwaitfigure)
    end

    % finish stuff
    BRK = 0;
    f = findobj(allchild(0),'flat','Tag','TMWWaitbar');
    if ~isempty(f)
        close(f)
    end


        
    % video stuff
    if noisemovflag
        close(Hndl.noisemov);   % VideoWriter close returns nothing
    end

    % close video file, otherwise we cannot open it
    if GRONF & MOV & Hndl.movisgood > 0
        disp(['saved movie file: ' fullfile(Hndl.mov.Path, Hndl.mov.Filename)]);
        close(Hndl.mov);
    end
    
    % save area function for later, when external forces is active
    guiname = 'external_forces_gui';        % name of gui
    [isda]  = voxfigflag(guiname, 1);
    if isda
       Hndl.efgui     = openfig(guiname, 'reuse');
       handles        = guihandles(Hndl.efgui);
       ef_force       = get(handles.forceslider,     'Value'); % get value of force
       % take duration into account
       ef_duration    = get(handles.durationslider,  'Value')*100; % get value of duration in percent of f0
       if ef_force>0 && ef_duration>0
           areafilename   = ['externalforce_glottalarea_' sprintf('%g', ef_force*100) 'mN_'  sprintf('%g', ef_duration) 'percent.csv'];
           areafilename   = voxoutdir(areafilename);   % into out/ (#29)
           writematrix(Infold.completeareafunction, areafilename);   % csvwrite is not recommended
           disp(['wrote area function into file: ' areafilename]);
       end
    end
    
    
    if QUIT ==  0
        data.y                      = out_y;
        data.out.out_vf_voc_vek     = out_vf_voc_vek;
        data.out.out_vf_trach_vek   = out_vf_trach_vek;
        data.out.glotnoise_vek      = glotnoise_vek;
        data.out.pin_gl_ac_vek      = pin_gl_ac_vek;
        data.Fs                            = Fs;
        Infold.maxm                        = MAXM;
        Infold.asym               = 1;
        data.Infold                      = Infold;
        data.Tmax                         = max(time);
        combi_filename(combi_filename ==  ' ') = []; % get rid of extra blanks in filename
        % (Para named its results out_B... and FE results out_cF..._<nnn>;
        % since #74 a control file adds its name, see voxcombiname, and the
        % parameter mode saves every profile's result as para_<file>_<n>)
        data.filename                   = combi_filename;
        save(voxoutdir(combi_filename), 'data');   % vox('input') loads it from out/ (#29)
        SD_NAMES(4,:) = sprintf('%-15.15s', combi_filename);   % 15 characters (longer with a control file)
        set(Hndl.INPUT, 'value', 4);
        % vox('break') sets CALC to 0; vox('input') would then clear the signal
        % window (GRON) as for a loaded result (#77)
        CALC = 1; %#ok<NASGU> global, read by vox('input')
        vox('input');
    end;
else
    disp('there was a bug with samples calculation.');
end
CALC = 0;
setenable(CALC)