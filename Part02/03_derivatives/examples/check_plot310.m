function logText = check_plot310(folder)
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
    source = fileread(fullfile(here,'plot310.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==5)
    logText = sprintf('第二篇 3.10　线性近似与微分\nMATLAB R%s，plot310.m 分节实测\n', ...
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
    fprintf('PLOT310_OK sections=4\n')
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
            assert(n==1 || ~isempty(data))
            for p = reshape(data,1,[])
                assert(isreal(p.XData) && isreal(p.YData) && numel(p.XData)==numel(p.YData))
                assert(any(isfinite(p.XData) & isfinite(p.YData)))
            end
            assert(~isempty(ax(j).XLabel.String) && ~isempty(ax(j).YLabel.String))
        end
        verifyPanels(ax,n)
        if ~isempty(folder)
            file = fullfile(folder,sprintf('plot310_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        'at x = 4: f = 3, L = 3'
        'bounds -2.75000 15.25000'
        'limit 0.37500: x = -2.75000 15.25000 limit 0.09375: x = 0.06250 9.06250'
        'dx 0.500 dy 1.000 delta 1.875'
    };
    assert(strcmp(regexprep(strtrim(out),'\s+',' '),expected{n}),out)
end

function verifyPanels(ax,n)
    assert(isscalar(ax))
    p = flipud(findobj(ax,'Type','line'));
    x = p(1).XData;
    y = p(1).YData;
    switch n
        case 1
            assert(max(abs(y.^2-x-5))<1e-12 && all(y>=0))
            assert(max(abs(p(2).YData-(x+14)/6))<1e-12 && p(3).XData==4 && p(3).YData==3)
        case 2
            assert(max(abs(y-p(2).YData-.75))<1e-12)
            assert(max(abs(p(4).YData-(p(4).XData+14)/6))<1e-12)
        case 3
            x=x+4;
            assert(max(abs(y-abs((x+14)/6-sqrt(x+5))))<1e-12)
            for j=1:2
                z=p(j+3).XData+4;
                assert(all(abs((z+14)/6-sqrt(z+5)-p(j+3).YData)<1e-12))
                assert(z(1)<4 && z(2)>4)
            end
        case 4
            assert(max(abs(y-x.^3+x-1))<1e-12)
            assert(all(p(4).XData==1.5) && diff(p(4).YData)==1.875)
            assert(all(p(7).XData==1.85) && diff(p(7).YData)==1)
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
