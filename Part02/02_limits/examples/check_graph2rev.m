function logText = check_graph2rev(folder)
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
    source = fileread(fullfile(here,'graph2rev.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==32)
    logText = sprintf('第二篇第 2 章复习　极限与导数\nMATLAB R%s，graph2rev.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,31);
    for n = 1:31
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:31,''),strjoin(outputs,newline)))
    fprintf('GRAPH2REV_OK sections=31\n')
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
            data = findobj(ax(j),'Type','line');
            assert(~isempty(data))
            for p = reshape(data,1,[])
                assert(isreal(p.XData) && isreal(p.YData) && numel(p.XData)==numel(p.YData))
                assert(any(isfinite(p.XData) & isfinite(p.YData)))
            end
            assert(~isempty(ax(j).XLabel.String) && ~isempty(ax(j).YLabel.String))
        end
        if ~isempty(folder)
            file = fullfile(folder,sprintf('graph2rev_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        '0 0 0 1 2 2 2 4 4'
        '6.000 2.444 4'
        '2 -1'
        '1 1'
        '-19 21 0.99 1.01'
        '-1 1 0'
        '-1 -1 1 -0.001 -0.1 100 0.001 0.1 100 1 1 1'
        '-2 2 3 2 -2 1 3 4'
        '2 3 2 1'
        '0 2.54030 -2 0.11222 2 2.54030 4 0.11222'
        '-6 -2.94796 -3 -2.70889 3 2.86295 6 2.96324'
        '-1 1 5 2 2 2'
        '1 2 2 4 3 2 2 2 5 4 1 1'
        '1.5 -1.125 -2.5 1.375 2 2 2 0 2.5 8.125 6.5 1.625'
        '-1 1 1 3 3 1'
        '-1 2 1 0 3 -2'
        '-1 -2 0 0 1 2'
        '-1 0 0 3 1 0'
        '1 2 1 2'
        '1 2 1 -1'
        '3 0 2.99219 -8'
        '-1 -0.5 3 2.5'
        '-1 -0.75 3 -0.75'
        '-1 1 -1 2 0 1 1 1'
        '-1 0 0.6667 -2 0 -1 0.0000 0 1 0 -0.6667 2'
        '-1 0.5 0.25 0.4'
        '4 45 6 35 8 35'
        '4 -7.5 6 -2.5 8 -5'
        '2 1.75 3.75 4 3.75 3.75 6 3.75 1.75'
        '2 1 4 0 6 -1'
        '-0.5 0 0 0 0.5 0'
    };
    assert(strcmp(regexprep(out,'\s+',' '),expected{n}))
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
