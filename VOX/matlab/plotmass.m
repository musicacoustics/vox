% Plot der Massen in der Draufsicht und im Schnitt durch die Massen

global inx

finx =  1; % index of folds for single display (sectional and 3D view)
xmax =  3;
xmin = -3;
zmax =  4;
zmin = -2;
NoColIndx = 1; %last Timestep without Collision
if (voxfigflag('Deflection of masses',1) == 1) && isequal(Hndl.plotmassmaxm, MAXM)
    set(0,'CurrentFigure',Hndl.plotmassfig)
    plotedit(Hndl.plotmassfig,'off');
    plotedit(Hndl.plotmassfig,'hidetoolsmenu');

    % move the masses; axes, texts and unchanged objects are not drawn again
    % (#77; there was one object per mass, face and edge, and subplot(...)
    % was called for every mass)
    refresh = 1;
    testfill(xv, zv, dv, thv, xm, zm, dm, thm, a, MAXM, refresh, zmax, zmin,Infold);
    massview = plotmassview(xv, xm, zv, zm, fextxv, fextxm, dv, dm, thv, thm, a, MAXM, Infold);
    for viewname = {'side1', 'side2', 'toplines', 'openlines'}
        voxsetchanged(Hndl.plotmassobj.(viewname{1}), ...
            'XData', massview.(viewname{1}).X, 'YData', massview.(viewname{1}).Y);
    end
    for viewname = {'top1', 'top2'}   % the colour shows an external force
        voxsetchanged(Hndl.plotmassobj.(viewname{1}), 'XData', massview.(viewname{1}).X, ...
            'YData', massview.(viewname{1}).Y, 'FaceColor', massview.(viewname{1}).C);
    end
    voxsetchanged(Hndl.plotmassobj.open, 'XData', massview.open.X, ...
        'YData', massview.open.Y, 'FaceVertexCData', massview.open.C);

    % update frequency txt
    if Infold.extForceF0inSamples(size(Infold.extForceF0inSamples, 2)) > 0
        ef_f0_Hz = Fs/Infold.extForceF0inSamples(size(Infold.extForceF0inSamples, 2));
        my_f0 = ['f0: ' sprintf('%5.1f', ef_f0_Hz) ' Hz'];
        voxsetchanged(Hndl.ef_f0_txt, 'String', my_f0);
    end

    % makin movie
    if GRONF & MOV & Hndl.movisgood > 0
        % at first get size from figure...
        set(Hndl.plotmassfig, 'units', 'pixels');
        posnsize = get(Hndl.plotmassfig, 'Position');
        set(Hndl.plotmassfig, 'units', 'normalized');
        sizex = posnsize(3)-(mod(posnsize(3), 4)); % make multiple of 4 because of indeo5 codec
        sizey = posnsize(4)-(mod(posnsize(4), 4)); % make multiple of 4 because of indeo5 codec
        % origin 0, not 1: [1 1 w h] reaches 1 pixel outside the figure,
        % which getframe now rejects
        grabposnsize = [0 0 sizex sizey];
        try
            grabframe    = getframe(Hndl.plotmassfig, grabposnsize);
            writeVideo(Hndl.mov, grabframe);   % addframe has been removed
        catch err   % e.g. window resized: frame size must stay constant
            close(Hndl.mov);
            Hndl.movisgood = -1;
            warning('Movie stopped after a frame could not be written: %s', err.message);
        end
    end

else	% create figure
    try
        set(0,'CurrentFigure',Hndl.plotmassfig)
        if ~isequal(Hndl.plotmassmaxm, MAXM)
            clf
        end
    catch
        Scrsize   = get(0,'Screensize');
        Scrwidth  = Scrsize(3);
        Scrheight = Scrsize(4);

        Hndl.plotmassfig = figure('visible', 'on', ...
            'NumberTitle','off', ...
            'Name','Deflection of masses', ...
            'Units','Normalized', ...
            'MenuBar', 'none',  ...
            'Position',[Scrwidth-0.5 Scrheight-0.5 0.25 0.5]);
        % (DoubleBuffer removed: no effect since R2014b graphics)

        % set pos of window
        dockwindowPosSize = get(Hndl.figureNumber, 'Position');
        try
            if ~isempty(Hndl.efgui)
                dockwindowPosSize = get(Hndl.efgui, 'Position');
            end
        end
        plotMassPosSize   = get(Hndl.plotmassfig, 'Position');
        newPMPosSize      = [dockwindowPosSize(1)+dockwindowPosSize(3)+0.005, dockwindowPosSize(2), plotMassPosSize(3), dockwindowPosSize(4)];
        set(Hndl.plotmassfig, 'Position', newPMPosSize);
    end;

    Hndl.plotmassmaxm = MAXM;
    massview = plotmassview(xv, xm, zv, zm, fextxv, fextxm, dv, dm, thv, thm, a, MAXM, Infold);

    Hndl.plotmassax1 = subplot(4,1,2);

    % side view
%    set(gca,'DrawMode','fast')
    rectangle('Position',[-1/2*a*1000, zmin, ...
        1/2*a*1000, zmax-zmin], 'FaceColor', [0.4 0.4 0.4], ...
        'Parent', Hndl.plotmassax1);
    rectangle('Position',[MAXM*a*1000, zmin, ...
        1/2*a*1000, zmax-zmin], 'FaceColor', [0.4 0.4 0.4]);
    Hndl.plotmassobj.side1 = patch('XData', massview.side1.X, 'YData', massview.side1.Y, 'FaceColor', [0.5 0.5 0.5]);
    Hndl.plotmassobj.side2 = patch('XData', massview.side2.X, 'YData', massview.side2.Y, 'FaceColor', [0.7 0.7 0.7]);
    axis([-1/2*a*1000 (MAXM+1/2)*a*1000 zmin zmax]);
    line([0 MAXM*a*1000], [0 0], ...
        'Color','k', 'LineStyle',':')
    xlabel('One fold, side view, y [mm] -->');
    ylabel('z [mm] -->');

    % perspective plot on masses
    Hndl.plotmassax2 = subplot(4,1,1);
    set(gca,'NextPlot','add');%,'DrawMode','fast')
    refresh = 0;
    testfill(xv, zv, dv, thv, xm, zm, dm, thm, a, MAXM, refresh, zmax, zmin,Infold);

    % top plot on masses
    Hndl.plotmassax3 = subplot(4,1,3);
%    set(gca,'DrawMode','fast')
    rectangle('Position',[ xmin,   -a/2*1000, 2*(-xmin), a/2*1000], 'FaceColor', [0.4 0.4 0.4]);
    rectangle('Position',[ xmin, MAXM*a*1000, 2*(-xmin), a/2*1000], 'FaceColor',[0.4 0.4 0.4]);
    Hndl.plotmassobj.top1 = patch('XData', massview.top1.X, 'YData', massview.top1.Y, 'FaceColor', massview.top1.C);
    Hndl.plotmassobj.top2 = patch('XData', massview.top2.X, 'YData', massview.top2.Y, 'FaceColor', massview.top2.C);
    % plot edgeline
    Hndl.plotmassobj.toplines = line(massview.toplines.X, massview.toplines.Y, 'Color', 'black');
    axis([-3 3 -1/2*a*1000 (MAXM+1/2)*a*1000]);
    line([0 0], [0 MAXM*a*1000], ...
        'Color','k', 'LineStyle',':')
    xlabel('Both folds, top view, x [mm] -->');
    ylabel('y [mm] -->');

    %mo: test
    Hndl.plotmassax4 = subplot(4,1,4);
%    set(gca,'DrawMode','fast')
    rectangle('Position',[ xmin,   -a/2*1000, 2*(-xmin), a/2*1000], 'FaceColor', [0.4 0.4 0.4]);
    rectangle('Position',[ xmin, MAXM*a*1000, 2*(-xmin), a/2*1000], 'FaceColor',[0.4 0.4 0.4]);
    % plot edgelines, right and left
    Hndl.plotmassobj.openlines = line(massview.openlines.X, massview.openlines.Y, 'Color', 'black');
    %opening (data of the phonovibrogram: voxvibrorow, called by siggi)
    Hndl.plotmassobj.open = patch('XData', massview.open.X, 'YData', massview.open.Y, ...
        'FaceColor', 'flat', 'FaceVertexCData', massview.open.C);

    axis([-1 1 -1/2*a*1000 (2*MAXM+1)*a*1000]);
    line([0 0], [0 MAXM*a*1000], ...
        'Color','k', 'LineStyle',':')
    xlabel('Both folds, top view, x [mm] -->');
    ylabel('y [mm] -->');

    
    % make text for frequency
    btnPos = [0.35 0 0.40 0.030];
    Hndl.ef_f0_txt = uicontrol( ...
        'Style','text', ...
        'Units','normalized', ...
        'Position',btnPos, ...
        'HorizontalAlignment','center', ...
        'String','n/a');
    voxcolor(Hndl.plotmassfig);   % black edge and zero lines follow the theme
end
inx=inx+1;