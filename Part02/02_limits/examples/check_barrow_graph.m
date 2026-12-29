function logText = check_barrow_graph(folder)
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
    restore = limits902_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    source = fileread(fullfile(here,'barrow_graph.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==4)
    logText = sprintf('第二篇写作专题　早期求切线的方法\nMATLAB R%s，barrow_graph.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,3);
    for n = 1:3
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        checkGraphValues(strjoin(lines(2:end),newline),n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:3,''),strjoin(outputs,newline)))
    fprintf('BARROW_GRAPH_OK sections=3\n')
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
        assert(~isempty(ax))
        for j = 1:numel(ax)
            assert(strcmp(ax(j).XAxisLocation,'origin') && strcmp(ax(j).YAxisLocation,'origin'))
            assert(~isempty(findall(ax(j),'Tag','xArrow')) && ~isempty(findall(ax(j),'Tag','yArrow')))
            assert(~isempty(ax(j).XLabel.String) && ~isempty(ax(j).YLabel.String))
        end
        if ~isempty(folder)
            file = fullfile(folder,sprintf('barrow_graph_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        '-2 -12 -12 0 0 -2 1 3 3'
        '1.00 3.000000 1.00 0.000000 0.40 0.000000 0.75 1.921875 1.00 1.921875 0.75 1.750000'
        '-40 4.736 40 4.864'
    };
    assert(strcmp(regexprep(out,'\s+',' '),expected{n}))
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end

function checkGraphValues(sourceText,sectionNumber)
    originalFigures = findall(groot,'Type','figure');
    oldVisibility = get(groot,'DefaultFigureVisible');
    restoreVisibility = onCleanup(@() finish(originalFigures,oldVisibility));
    set(groot,'DefaultFigureVisible','off')
    evalc(sourceText);
    switch sectionNumber
        case 1  % 同一直线也能再遇到曲线
            assert(isequal([b.XData b.YData],[-2 -12]) && strcmp(b.Marker,'diamond'))
            assert(isequal(p.XData(idx),[-2 0 1]) && isequal(p.YData(idx),[-12 0 3]))
            assert(isequal(q.YData(idx),[-12 -2 3]) && isequal(q.XData,p.XData))
            assert(all(abs((p.YData-q.YData)-(x-1).^2.*(x+2))<1e-12))
        case 2  % 小三角形的顶点在哪里
            assert(isequal(X,[1 1 .4 .75 1 .75]) && isequal(Y,[3 0 0 123/64 123/64 7/4]))
            assert(p.YData(76)==Y(4) && q.YData(76)==Y(6))
            assert(q.YData(41)==0 && X(2)-X(3)==3/5 && p.YData(101)==3)
        case 3  % 把允许的误差画成水平线
            assert(isequal(r.XData,[-40 40]) && all(abs(r.YData-[4.736 4.864])<1e-12))
            assert(isequal(q.YData,[4.8 4.8]) && isequal(p.YData(idx),r.YData))
    end
end
