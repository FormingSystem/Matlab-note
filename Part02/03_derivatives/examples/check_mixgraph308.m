function logText = check_mixgraph308(folder)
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
    source = fileread(fullfile(here,'mixgraph308.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==4)
    logText = sprintf('第二篇第 3 章　应用专题　手术中控制红细胞流失\nMATLAB R%s，mixgraph308.m 分节实测\n', ...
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
    % 让网格错过第 2 小时，保留终点。查询时刻仍单独代入。
    for n = 1:3
        source = regexprep(parts{n+1},'^[^\n]*\n','');
        source = strrep(source,'0:0.02:4','[0:0.17:4 4]');
        source = strrep(source,'0:0.02:5','[0:0.17:5 5]');
        assert(contains(source,'0.17'))
        assert(strcmp(replay(source,n,''),outputs{n}))
    end
    fprintf('MIXGRAPH308_OK sections=3\n')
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
            file = fullfile(folder,sprintf('mixgraph308_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function verifyPanels(fig,n)
    ax = findall(fig,'Type','axes');
    xNames = {'t (h)','x (L)','t (h)'};
    yNames = {'R (L)','h (%)','体积 (L)'};
    assert(isscalar(ax) && strcmp(ax.YLabel.String,yNames{n}))
    assert(strcmp(ax.XLabel.String,xNames{n}))
    assert(strcmp(ax.XAxisLocation,'origin') && strcmp(ax.YAxisLocation,'origin'))
    assert(isscalar(findall(ax,'Tag','xArrow')) && isscalar(findall(ax,'Tag','yArrow')))
    lg = findall(fig,'Type','legend');
    ln = flipud(findobj(ax,'Type','line'));
    lineCount = [5 5 6];
    labelCount = [5 5 3];
    assert(numel(ln)==lineCount(n) && isscalar(lg) && numel(lg.String)==labelCount(n))
    x = ln(1).XData;
    a = ln(1).YData;
    b = ln(2).YData;
    assert(all(diff(x)>0) && x(1)==0 && all(diff(a)<0))
    tol = 1e-12;
    switch n
        case 1
            assert(x(end)==4 && isequal(x,ln(2).XData))
            assert(max(abs(a-2.25*exp(-x/8)))<tol)
            v = x;
            v(x>2) = 2+(x(x>2)-2)/4;
            assert(max(abs(b-2.25*exp(-v/5)))<tol)
            assert(all(a(2:end-1)>b(2:end-1)) && abs(a(end)-b(end))<tol)
            assert(isequal([ln(3:5).XData],[2 2 4]))
            expected = 2.25*exp(-[0.25 0.4 0.5]);
            assert(max(abs([ln(3:5).YData]-expected))<tol)
        case 2
            assert(x(end)==5 && isequal(b,[25 25]) && isequal(ln(2).XData,[0 5]))
            assert(max(abs(a-9*(5-x)*exp(-0.5)))<tol)
            cut = ln(5).XData;
            assert(0<cut && cut<5 && abs(9*(5-cut)*exp(-0.5)-25)<tol)
            assert(isequal(ln(4).XData,[0 cut]) && max(abs(ln(4).YData-[a(1) 25]))<tol)
            assert(abs(ln(5).YData-25)<tol && isequal(ln(3).XData,[cut cut]))
            assert(isequal(ln(3).YData,[0 25]))
            assert(all(a(x<cut)>25) && all(a(x>cut)<25))
        case 3
            c = ln(3).YData;
            assert(x(end)==4 && isequal(x,ln(2).XData,ln(3).XData))
            assert(max(abs(a-2.25*exp(-x/8)))<tol)
            assert(max(abs(c-1.25*exp((4-x)/8)))<tol)
            assert(max(abs(b-c-(2.25-1.25*exp(0.5))))<tol)
            assert(abs(a(1)-b(1))<tol && all(b(2:end)>a(2:end)) && all(a>c))
            assert(isequal([ln(4:6).XData],[4 4 4]))
            assert(max(abs([ln(4:6).YData]-[a(end) b(end) c(end)]))<tol)
            assert(abs(b(end)-a(end)-(a(1)-c(1))*(1-exp(-0.5)))<tol)
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
