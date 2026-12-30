function logText = check_graph4start(folder)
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
    restore = applications4_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    source = fileread(fullfile(here,'graph4start.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==5)
    logText = sprintf('第二篇 第 4 章导入\nMATLAB R%s，graph4start.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,4);
    for n = 1:4
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:4,''),strjoin(outputs,newline)))
    fprintf('GRAPH4START_OK sections=4\n')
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
        if n==2
            assert(strcmp(ax.Visible,'off') && isequal(ax.DataAspectRatio,[1 1 1]))
        else
            assert(strcmp(ax.XAxisLocation,'origin') && strcmp(ax.YAxisLocation,'origin'))
            assert(~isempty(ax.XLabel.String) && ~isempty(ax.YLabel.String))
            assert(isscalar(findall(ax,'Tag','origin')))
            hx = findall(ax,'Tag','xArrow');
            hy = findall(ax,'Tag','yArrow');
            assert(max(hx.XData)>ax.XLim(2) && max(hy.YData)>ax.YLim(2))
        end
        verifyPanels(ax,n)
        if ~isempty(folder)
            file = fullfile(folder,sprintf('graph4start_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        'sample 72 KiB   model 73 KiB'
        'OA (plan) 2 mm   BF 3.464102 mm'
        'angle 60 deg    drop 1.154701 mm'
        '50 vs 60: 0.004306  at 55: 128.485416'
    };
    assert(strcmp(out,expected{n}),out)
end

function verifyPanels(ax,n)
    p = flipud(findobj(ax,'Type','line'));
    counts = [4 6 4 4];
    assert(numel(p)==counts(n) && (n==2 || ~isempty(ax.Legend)))
    switch n
        case 1
            assert(p(1).YData(151)==9 && isequal(p(2).YData,[0 8 8 0]) && p(4).XData==1.5)
            assert(isnumeric(p(2).MarkerFaceColor))
        case 2
            assert(isequal(p(4).XData,[0 2]) && isequal(p(4).YData,[0 0]))
            assert(all(abs(p(5).XData-1)<1e-12) && abs(diff(p(5).YData)+2*sqrt(3))<1e-12)
            assert(numel(findall(ax,'Type','patch'))==1 && numel(findall(ax,'Type','text','String','O'))==1)
        case 3
            assert(abs(p(2).YData(2)+2/sqrt(3))<1e-12 && p(3).XData(2)==2 && abs(p(4).YData(end)+0.31)<1e-12)
        case 4
            assert(p(2).YData(3)<p(2).YData(1) && p(3).YData<min(p(2).YData) && numel(p(1).XData)==301)
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
