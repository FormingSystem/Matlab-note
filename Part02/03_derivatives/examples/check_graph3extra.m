function logText = check_graph3extra(folder)
% 逐节和整份运行，复查坐标、曲线、标记、图例和回显。指定新目录时导出各图。
% SPDX-License-Identifier: Apache-2.0
    arguments
        folder (1,:) char = ''
    end
    if ~isempty(folder)
        assert(~isfile(folder) && ~isfolder(folder),'请指定尚未使用的目录。')
        [ok,msg,id] = mkdir(folder);
        assert(ok && isempty(id),'无法新建导出目录。%s',msg)
    end
    restore = derivatives301_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    source = fileread(fullfile(here,'graph3extra.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==15)
    logText = sprintf('第二篇 第 3 章　附加题\nMATLAB R%s，graph3extra.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,14);
    for n = 1:14
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:14,''),strjoin(outputs,newline)))
    fprintf('GRAPH3EXTRA_OK sections=14\n')
end

function out = replay(source,sections,folder)
    entry = findall(groot,'Type','figure');
    previous = get(groot,'DefaultFigureVisible');
    restore = onCleanup(@() finish(entry,previous));
    set(groot,'DefaultFigureVisible','off')
    out = run_record_block(source);
    created = setdiff(findall(groot,'Type','figure'),entry);
    assert(numel(created)==numel(sections))
    [~,order] = sort([created.Number]);
    for i = 1:numel(sections)
        fig = created(order(i));
        n = sections(i);
        ax = findall(fig,'Type','axes');
        assert(isscalar(ax))
        assert(strcmp(ax.XAxisLocation,'origin') && strcmp(ax.YAxisLocation,'origin'))
        assert(~isempty(ax.XLabel.String) && ~isempty(ax.YLabel.String))
        assert(isscalar(findall(ax,'Tag','origin')))
        hx = findall(ax,'Tag','xArrow');
        hy = findall(ax,'Tag','yArrow');
        assert(max(hx.XData)>ax.XLim(2) && max(hy.YData)>ax.YLim(2))
        verifyPanels(ax,n)
        if ~isempty(folder)
            file = fullfile(folder,sprintf('graph3extra_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        'a -2  d 0.5    a 2  d -0.5'
        'H(1) 0.367879   H(6) 0.014873'
        'base 3.17543  height 2.75'
        'f-g at 0.5 and 1.5 : -0.125 0.125'
        'delta x (m) 125 -125'
        'bottom 0.5   contact 1.5'
        'positive x contacts 2.5981 0.8660'
        'A (15.00, 25.98)  P (111.57, 0) mm'
        'P (3,2.4)  y intercepts 3.75  -4.2667'
        'angle 71.5651 deg'
        'P (0.5,2)  horizontal travel 5.5'
        'crossing -2.30940  -2.06559  -2.00392'
        'midpoint heights 20.000  6.125  -12.375'
        'intercepts -5  11'
    };
    assert(strcmp(out,expected{n}),out)
end

function verifyPanels(ax,n)
    p = flipud(findobj(ax,'Type','line'));
    counts = [6 4 3 4 5 4 6 4 5 5 5 6 6 4];
    assert(numel(p)==counts(n) && ~isempty(ax.Legend))
    switch n
        case 1
            assert(isequal(p(6).XData,[0.5 -0.5]) && p(3).YData(251)==-2)
        case 2
            assert(abs(p(1).YData(251)-1/exp(1))<1e-14 && p(2).YData(1)==0.3)
        case 3
            assert(p(2).YData(2)==2.75 && all(p(3).YData==1.25))
        case 4
            assert(p(1).YData(201)==p(2).YData(201) && p(1).YData(101)<p(2).YData(101))
        case 5
            assert(p(3).XData(1)>75 && p(4).YData(1)==25)
        case 6
            assert(min(p(2).YData)==0.5 && p(3).YData(2)==1.5)
        case 7
            assert(p(4).YData(1)==6 && p(6).YData(2)==4.5)
        case 8
            assert(abs(diff(p(2).XData)^2+diff(p(2).YData)^2-1e4)<1e-9)
        case 9
            assert(p(5).YData(4)<-4 && abs(p(5).XData(3)-1.92)<1e-12)
        case 10
            assert(max(p(2).YData)==1 && all(p(5).XData==3))
        case 11
            assert(p(3).XData(1)==2 && diff(p(4).XData)>0 && diff(p(4).YData)==0)
        case 12
            assert(all(diff(p(5).XData)>0) && all(p(5).XData<-2))
        case 13
            assert(p(5).YData(1)==20 && p(5).YData(3)==-12.375)
        case 14
            assert(isequal(p(3).YData,[-11 1]) && abs(mean(p(4).YData)-11)<1e-12)
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
