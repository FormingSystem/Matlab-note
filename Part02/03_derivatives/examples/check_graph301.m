function logText = check_graph301(folder)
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
    source = fileread(fullfile(here,'graph301.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==29)
    logText = sprintf('第二篇 3.1　多项式与指数函数的导数\nMATLAB R%s，graph301.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,28);
    for n = 1:28
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:28,''),strjoin(outputs,newline)))
    fprintf('GRAPH301_OK sections=28\n')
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
            file = fullfile(folder,sprintf('graph301_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        'at 0: 0 0'
        'at 4: 8 8 8'
        'heights: -11 5 -11'
        'at 1: 2.000 3.000 2.718'
        'x = 0.6931, y = 0.6137'
        '-2.0000 -1.0000 -1.0000 1.2500 0.0000 3.0000 1.0000 1.2500 2.0000 -1.0000'
        '0.0000 2.0000 1.0000 1.7183 2.0000 0.3891 3.0000 3.0855'
        '0 2.000 2.000 1 5.437 4.000'
        '-2.0000 -4.0000 -4.0000 1.0000 -1.0000 -1.0000'
        '0.0000 0.0000 0.5000 1.0000 0.5000 0.5000 4.0000 0.0000 0.5000'
        '-1.0000 1.0000 0.0000 0.0000 2.0000 0.0000 1.0000 1.0000 0.0000'
        '-1.0000 6.0000 0.0000 -0.5000 4.4688 -4.6875 0.5000 -0.4688 -4.6875 1.0000 -2.0000 0.0000'
        '-2 -0.1250 0 -1 2.9375 3 0 0.0000 0 1 -2.9375 -3 2 0.1250 0'
        '0 1.0104 1.0000 1 -1.2533 -1.2817 2 -0.5337 -0.6109 3 NaN 8.0855'
        '1.0000 1.6667 1.0000 -1.0000 2.2500 2.2500 0.0000 -0.6667 4.0000 1.3333 -1.0000 -0.5000'
        '0.0000 0.0000 1.0000 1.0000 1.0000 0.7183 -0.2817 -3.2817'
        '0.0000 0.0000 -2.0000 8.0000 1.0000 -1.0000 -2.0000 -4.0000 2.0000 -4.0000 -2.0000 8.0000'
        '0.693147 1.693147 -0.386294'
        '1 1.5 1.5 -3 5.5 5.5'
        '-2 3 -1 2 3 -1'
        '0 2 -2 4 10 -2'
        '5 2 3'
        '2 NaN'
        'NaN -0 NaN'
        '-2 NaN 0 NaN 2'
        '6 4 12 -4 -6 12'
        '-1.5 -1.5 -1'
        '1 1 1 3 5 5'
    };
    assert(strcmp(regexprep(out,'\s+',' '),expected{n}))
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
