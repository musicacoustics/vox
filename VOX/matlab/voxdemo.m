function voxdemo(options)
%VOXDEMO  Self-running show of the features of VOX, with large captions
%   voxdemo runs through the vowels, the resonances in the tract editor, the
%   waves in the vocal tract and the coupled calculation. A window with large
%   letters explains what is shown, so that it can be watched from a
%   distance. Close this window to stop the show.
%
%   voxdemo(Language="de")   German captions (default "en")
%   voxdemo(Minutes=10)      repeats the show for 10 minutes (default: once)
%   voxdemo(Pictures=FOLDER) saves a picture of every scene in FOLDER
%   voxdemo(Speed=5)         pauses 5 times shorter (for tests)
%
%   The show works in a copy of VOX in tempdir: your own results do not
%   change. Scenes of features that this version of VOX does not have are
%   left out. Start vox again afterwards.
%
%   See also vox, voxtractvary, voxwaterfall, voxvowelkeys.
arguments
    options.Language (1,1) string {mustBeMember(options.Language, ["en", "de"])} = "en"
    options.Minutes (1,1) double = 0
    options.Pictures (1,1) string = ""
    options.Speed (1,1) double {mustBePositive} = 1
end
global Hndl TMAX %#ok<GVMIS> VOX is driven through its globals

back = cd;
goback = onCleanup(@() cd(back));
cd(workingcopy);
nscene  = 0;
caption = [];
start   = tic;
vox;
opencaption;
stopped = onCleanup(@() delete(caption(ishghandle(caption))));
set(Hndl.figureNumber, 'Units', 'normalized', 'Position', [0 0.47 0.55 0.46]);
set(Hndl.surfs, 'Value', 0);
names = cellstr(get(Hndl.VOWEL, 'String'));
ny    = find(startsWith(names, '/y')).';
first = true;
try
    while first || toc(start) < 60*options.Minutes
        show(first);
        first = false;
    end
    say(["VOX", "End of the show"], ["VOX", "Ende der Vorführung"], 3);
catch err
    if ~ishghandle(caption)   % the user has closed the window
        disp('voxdemo: stopped');
    else
        rethrow(err);
    end
end

    function show(calculatefirst)
        say(["VOX", "A physical model of the human voice"], ["VOX", "Ein physikalisches Modell der menschlichen Stimme"], 5);
        if calculatefirst
            say(["Vowels", "First the impulse responses of some vowels are calculated."], ...
                ["Vokale", "Zuerst werden die Impulsantworten einiger Vokale berechnet."], 1);
            set(Hndl.gront, 'Value', 1);
            vox('gront');
            set(Hndl.INPUT, 'Value', 2);
            vox('input');
            duration(40);
            for v = [1:4 ny]
                choose(v);
                quiet('tractcalc');
            end
        end

        if exist('voxvowelkeys', 'file')
            say(["Arrow keys", "Up and down step through the vowels; signal and spectrum follow at once."], ...
                ["Pfeiltasten", "Pfeil auf und ab wechseln den Vokal; Signal und Spektrum folgen sofort."], 4);
            choose(1);
            for key = ["downarrow", "downarrow", "downarrow", "uparrow", "uparrow"]
                rest(2);
                voxvowelkeys(Hndl.keyfocus, struct('Key', char(key), 'Modifier', {{}}));
            end
            picture(Hndl.figureNumber);
            rest(2);
        end

        for v = ny
            choose(v);
            say(["Swedish 'ny'", "New in the vowel menu: " + names{v} + "." + source(v, "en")], ...
                ["Schwedisches „ny“", "Neu in der Vokalliste: " + names{v} + "." + source(v, "de")], 6);
            picture(Hndl.figureNumber);
        end

        if exist('voxtractvary', 'file')
            resonances;
        end
        waves;
        combi;
    end

    function resonances
        if ~isempty(ny), choose(ny(1)); else, choose(1); end
        set(Hndl.ModTract, 'Value', 1);
        vox('modtract');
        voxtractvary('toggle');
        set(Hndl.ModTractFig, 'Units', 'normalized', 'Position', [0 0.04 1 0.40]);
        say(["Tract editor: resonances", "Left the shape of the vocal tract, right its resonances. Orange: the lips."], ...
            ["Trakt-Editor: Resonanzen", "Links die Form des Vokaltrakts, rechts seine Resonanzen. Orange: die Lippen."], 7);
        picture(Hndl.ModTractFig);
        say(["Lip opening", "The lips open and close. The second resonance moves and changes its level."], ...
            ["Lippenöffnung", "Die Lippen öffnen und schließen sich. Die zweite Resonanz wandert und ändert ihren Pegel."], 1);
        voxtractvary('play');
        rest(2);
        say(["Find maximum", "VOX searches the lip opening with the strongest second resonance."], ...
            ["Maximum suchen", "VOX sucht die Lippenöffnung mit der stärksten zweiten Resonanz."], 2);
        voxtractvary('find');
        rest(5);
        picture(Hndl.ModTractFig);
        voxtractvary('original');
        if exist('voxhelmholtz', 'file')
            say(["Helmholtz resonator", "The mouth cavity as a resonator with volume and neck (green), compared with the shape (blue)."], ...
                ["Helmholtz-Resonator", "Die Mundhöhle als Resonator mit Volumen und Hals (grün), im Vergleich zur Form (blau)."], 2);
            voxtractvary('helmholtz');
            rest(5);
            picture(Hndl.ModTractFig);
            voxtractvary('play');
            rest(2);
        end
        set(Hndl.ModTract, 'Value', 0);
        vox('modtract');
    end

    function waves
        set(Hndl.gront, 'Value', 2);
        vox('gront');
        duration(6);
        list = 1;
        if numel(ny) > 1, list = [1 ny(2)]; end
        for v = list
            choose(v);
            say(["Waves in the vocal tract", "Vowel " + names{v} + ": an impulse starts at the glottis (bottom) and runs to the lips (top). Left: the area function. Waves are reflected at its steps."], ...
                ["Wellen im Vokaltrakt", "Vokal " + names{v} + ": Ein Impuls startet an der Glottis (unten) und läuft zu den Lippen (oben). Links die Flächenfunktion. An ihren Stufen wird die Welle reflektiert."], 1);
            quiet('tractcalc');
            rest(8);
            picture(Hndl.voctractfig);
        end
    end

    function combi
        choose(3);
        duration(60);
        say(["Vocal folds and tract together", "The folds start to vibrate, and the sound of every cycle runs through the vocal tract."], ...
            ["Stimmlippen und Trakt gekoppelt", "Die Stimmlippen beginnen zu schwingen, und der Klang jeder Periode läuft durch den Vokaltrakt."], 1);
        quiet('combicalc');
        rest(6);
        picture(Hndl.voctractfig);
        picture(Hndl.figureNumber);
        set(Hndl.gront, 'Value', 1);
        vox('gront');
        set(Hndl.INPUT, 'Value', 2);
        vox('input');
        duration(40);
    end

    function str = source(v, language)
        % where the data come from, from the entry of the menu
        list = ["est", " Estimated from published formants.", " Geschätzt aus veröffentlichten Formanten."
                "MRI", " Measured with MRI (Ericsdotter 2005).", " Gemessen mit MRT (Ericsdotter 2005)."
                "X-ray", " Measured with X-rays (Fant 2001).", " Gemessen mit Röntgenbildern (Fant 2001)."];
        str = "";
        for i = 1:size(list, 1)
            if contains(names{v}, list(i, 1))
                str = list(i, 2 + (language == "de"));
            end
        end
    end

    function choose(v)
        set(Hndl.VOWEL, 'Value', v);
        vox('refreshPopup');
    end

    function duration(ms)
        TMAX = ms;
        set(Hndl.DurationStr, 'String', num2str(ms));
        vox('refreshDuration', 'strsli');
    end

    function quiet(action) %#ok<INUSD> used in evalc
        evalc('vox(action)');
        rest(0);
    end

    function opencaption
        % hidden handle: VOX draws into gcf and closes all windows
        caption = figure('Name', 'VOX show', 'NumberTitle', 'off', 'MenuBar', 'none', 'Color', [0.1 0.12 0.2], ...
            'Units', 'normalized', 'Position', [0.56 0.55 0.43 0.38], 'HandleVisibility', 'off');
        ax = axes(caption, 'Position', [0 0 1 1], 'Visible', 'off', 'XLim', [0 1], 'YLim', [0 1]);
        text(ax, 0.05, 0.80, '', 'Tag', 'head', 'Color', 'w', 'FontUnits', 'normalized', 'FontSize', 0.13, 'FontWeight', 'bold');
        annotation(caption, 'textbox', [0.03 0.03 0.94 0.64], 'String', '', 'Tag', 'body', 'Color', 'w', ...
            'EdgeColor', 'none', 'FontUnits', 'normalized', 'FontSize', 0.095, 'Interpreter', 'none');
    end

    function say(en, de, seconds)
        words = en;
        if options.Language == "de", words = de; end
        set(findall(caption, 'Tag', 'head'), 'String', words(1));
        set(findall(caption, 'Tag', 'body'), 'String', words(2));
        figure(caption);
        rest(seconds);
        nscene = nscene + 1;
    end

    function rest(seconds)
        drawnow;
        pause(seconds/options.Speed);
        if ~ishghandle(caption)
            error('voxdemo:stopped', 'stopped');
        end
    end

    function picture(fig)
        if options.Pictures ~= "" && first
            if ~isfolder(options.Pictures), mkdir(options.Pictures); end
            exportapp(fig, fullfile(options.Pictures, sprintf('scene%02d_%d.png', nscene, fig.Number)));
        end
    end
end

function work = workingcopy
% copy of VOX without its results
source = fileparts(mfilename('fullpath'));
work   = fullfile(tempdir, ['voxdemo_' char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'))]);
mkdir(work);
items = dir(source);
for k = find(~ismember({items.name}, {'.', '..', 'out'}))
    copyfile(fullfile(source, items(k).name), fullfile(work, items(k).name));
end
end
