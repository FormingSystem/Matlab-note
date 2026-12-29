function logText = check_graph103(folder)
% 验证各节的对象和回显，再整份运行。指定新目录时另存八张结果图。
% SPDX-License-Identifier: Apache-2.0
    arguments
        folder (1,:) char = ''
    end
    if ~isempty(folder)
        assert(~isfile(folder) && ~isfolder(folder),'请指定尚未使用的目录。')
        mkdir(folder)
    end
    restore = domain901_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    source = fileread(fullfile(here,'graph103.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==9)
    logText = sprintf('第二篇 1.3　从基本函数衍生新的函数\nMATLAB R%s，graph103.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,numel(parts)-1);
    for j = 1:numel(outputs)
        lines = splitlines(strtrim(parts{j+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',j)))
        outputs{j} = replay(strjoin(lines(2:end),newline),j,folder);
        logText = [logText newline lines{1} newline outputs{j} newline]; %#ok<AGROW>
    end
    allOutputs = replay(source,0,'');
    compact = @(s) regexprep(strtrim(s),'\s+',' ');
    assert(strcmp(compact(allOutputs),compact(strjoin(outputs,newline))))
    fprintf('GRAPH103_OK sections=8\n')
end

function out = replay(source,n,folder)
    entry = findall(groot,'Type','figure');
    previous = get(groot,'DefaultFigureVisible');
    restore = onCleanup(@() finish(entry,previous)); %#ok<NASGU>
    set(groot,'DefaultFigureVisible','off')
    out = run_record_block(source);
    created = setdiff(findall(groot,'Type','figure'),entry);
    if n==0
        assert(numel(created)==8)
        return
    end
    assert(isscalar(created))
    ax = findobj(created,'Type','axes');
    assert(isscalar(ax) && strcmp(ax.XAxisLocation,'origin') && strcmp(ax.YAxisLocation,'origin'))
    arrows = [findall(ax,'Tag','xArrow'); findall(ax,'Tag','yArrow')];
    assert(numel(arrows)==2 && max(arrows(1).XData)>ax.XLim(2) ...
        && max(arrows(2).YData)>ax.YLim(2) && isscalar(findall(ax,'Tag','origin')))
    lines = findobj(ax,'Type','line');
    counts = [3 3 3 2 2 2 2 1];
    assert(numel(lines)==counts(n))
    assert(isequal(ax.XLabel.Rotation,0) && isequal(ax.YLabel.Rotation,0))
    solid = findobj(lines,'LineStyle','-');
    dashed = findobj(lines,'LineStyle','--');
    dashDot = findobj(lines,'LineStyle','-.');
    x = solid.XData;
    switch n
        case 1
            assert(isequal(x([1 end]),[0 1]) && all(diff(x)>0))
            checkLine(solid,x,2+0.5*sin(2*pi*x))
            checkLine(dashed,x,2-0.5*cos(2*pi*x))
            checkLine(dashDot,x,2+0.5*cos(2*pi*x))
            assert(isequal(x(solid.YData==2.5),0.25))
            assert(isequal(x(dashed.YData==2.5),0.5))
            assert(isequal(x(dashDot.YData==2.5),[0 1]))
        case 2
            assert(isequal(x([1 end]),[0 2*pi]) && all(diff(x)>0))
            checkLine(solid,x,cos(x))
            checkLine(dashed,x,2*cos(x))
            checkLine(dashDot,x,2*cos(x).^2-1)
            assert(isequal(ax.XTick,(0:4)*pi/2))
        case 3
            assert(isequal(x([1 end]),[0 4]) && all(diff(x)>0))
            checkLine(solid,x,sqrt(x))
            checkLine(dashed,x,-sqrt(x))
            checkLine(dashDot,-x,sqrt(x))
        case 4
            assert(isequal(x([1 end]),[1 -3.5]) && all(diff(x)<0))
            checkLine(solid,x,3-2*sqrt(2*(1-x)))
            markers = findobj(lines,'Marker','o');
            checkLine(markers,[1 0.5 -1],[3 1 -1])
            assert(isnumeric(markers.MarkerFaceColor) && strcmp(markers.LineStyle,'none'))
        case 5
            assert(isequal(x([1 end]),[0 8]) && all(diff(x)>0))
            checkLine(solid,x,2-1.2*cos(pi*x/2))
            test = findobj(lines,'Marker','diamond');
            checkLine(test,1.5,2.87)
            assert(strcmp(test.LineStyle,'none'))
            assert(abs(test.YData-solid.YData(x==1.5)-(0.87-0.6*sqrt(2)))<1e-12)
        case 6
            checkLine(solid,-2:3,[3 2 1 0 1 2])
            checkLine(dashed,-2:3,[1 0 -1 0 1 2])
            assert(isequal(solid.YData(x>=1),dashed.YData(x>=1)))
        case 7
            checkLine(solid,[-2 0 2 4],[2 0 1 3])
            checkLine(dashed,[-2 0 2 4],[0 1 3 0])
            assert(isnumeric(solid.MarkerFaceColor) && isnumeric(dashed.MarkerFaceColor))
            f = @(q) interp1(x,solid.YData,q);
            g = @(q) interp1(x,dashed.YData,q);
            assert(isequal([f(g(2)) g(f(2)) f(g(-2))],[2 2 0]))
            assert(f(g(0))==0.5 && g(f(0))==1)
        case 8
            checkLine(solid,0:7,[0 0 0 2 4 6 6 6])
    end
    if ~isempty(folder)
        file = fullfile(folder,sprintf('graph103_%02d.png',n));
        print(created,file,'-dpng','-r120')
        info = imfinfo(file);
        assert(info.Width==1920 && info.Height==1080)
    end
end

function checkLine(h,x,y)
    assert(isscalar(h) && isequal(h.XData,x) && isequal(size(h.YData),size(y)))
    assert(all(abs(h.YData-y)<1e-12))
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
