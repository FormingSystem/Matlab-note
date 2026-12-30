function logText = check_graph308(folder)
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
    source = fileread(fullfile(here,'graph308.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==4)
    logText = sprintf('第二篇第 3 章　3.8 指数级增长与衰减\nMATLAB R%s，graph308.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,3);
    for n = 1:3
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        assert(~isempty(outputs{n}))
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:3,''),strjoin(outputs,newline)))
    % 故意让两个绘图网格都错过查询时刻，标记与回显仍应相同。
    for n = 1:2
        source = regexprep(parts{n+1},'^[^\n]*\n','');
        source = regexprep(source,'t = 0:0\.(05|1):','t = 0:0.7:');
        assert(contains(source,'t = 0:0.7:'))
        assert(strcmp(replay(source,n,''),outputs{n}))
    end
    fprintf('GRAPH308_OK sections=3\n')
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
        verifyPanels(fig,n)
        if ~isempty(folder)
            file = fullfile(folder,sprintf('graph308_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function verifyPanels(fig,n)
    ax = findall(fig,'Type','axes');
    xNames = 'ttt';
    yNames = {'P','m','T'};
    assert(isscalar(ax) && strcmp(ax.YLabel.String,yNames{n}))
    assert(strcmp(ax.XLabel.String,xNames(n)))
    assert(strcmp(ax.XAxisLocation,'origin') && strcmp(ax.YAxisLocation,'origin'))
    assert(isscalar(findall(ax,'Tag','xArrow')) && isscalar(findall(ax,'Tag','yArrow')))
    lg = findall(fig,'Type','legend');
    ln = flipud(findobj(ax,'Type','line'));
    assert(numel(ln)==4 && isscalar(lg) && numel(lg.String)==4)
    x = ln(1).XData;
    a = ln(1).YData;
    b = ln(2).YData;
    assert(all(diff(x)>0) && all(isfinite(a)))
    switch n
        case 1
            assert(isequal(ln(2).XData,[3 7]) && isequal(b,[200 300]))
            assert(ln(3).XData==11 && ln(3).YData==414 && ln(4).XData==11)
            assert(ln(4).YData==450)
            assert(max(abs(a-200*1.5.^((x-3)/4)))<1e-10)
        case 2
            assert(all(diff(a)<0) && all(b==20) && ln(3).XData==12 && ln(3).YData==20)
            assert(max(abs(a-80*exp(-log(2)*x/6)))<1e-11 && ln(4).XData==15)
            assert(abs(ln(4).YData-10*sqrt(2))<1e-12)
        case 3
            assert(all(diff(a)<0 & diff(b)>0) && all(ln(3).YData==20))
            assert(isequal(ln(4).YData,[80 50]) && isequal(ln(4).XData,[0 10]))
            assert(max(abs(a-20+5*(b-20)))<1e-12 && a(x==20)==35 && b(end)==19.8125)
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
