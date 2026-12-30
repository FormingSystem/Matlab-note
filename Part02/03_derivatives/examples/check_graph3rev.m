function logText = check_graph3rev(folder)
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
    source = fileread(fullfile(here,'graph3rev.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==12)
    logText = sprintf('第二篇 第 3 章　复习\nMATLAB R%s，graph3rev.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,11);
    for n = 1:11
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:11,''),strjoin(outputs,newline)))
    fprintf('GRAPH3REV_OK sections=11\n')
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
        if n==8
            assert(strcmp(ax.XLabel.String,'t / s') && strcmp(ax.YLabel.String,'数值'))
        elseif n==9
            assert(strcmp(ax.XLabel.String,'x / mm') && strcmp(ax.YLabel.String,'y / mm'))
        else
            assert(strcmp(ax.XLabel.String,'x') && strcmp(ax.YLabel.String,'y'))
        end
        assert(isscalar(findall(ax,'Tag','origin')))
        hx = findall(ax,'Tag','xArrow');
        hy = findall(ax,'Tag','yArrow');
        assert(max(hx.XData)>ax.XLim(2) && max(hy.YData)>ax.YLim(2))
        verifyPanels(ax,n)
        if ~isempty(folder)
            file = fullfile(folder,sprintf('graph3rev_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        'dy 2   change 3'
        'slope: 2.7183 -0.5708 0.3679'
        'height: 4 5'
        'at 4: 5.6569 0   last slope -9.0125'
        'at zero: 0 1 -0.0'
        'slopes f: -1 2   g: 2 0'
        'heights: 2.6829 3.8186 3.2822 2.4864'
        'distance_mm: 8'
        'length_mm: 650'
        'bounds: -0.992157 0.992157'
        'end errors: 0.666667 0.412599'
    };
    assert(strcmp(out,expected{n}),out)
end

function verifyPanels(ax,n)
    p = flipud(findobj(ax,'Type','line'));
    counts = [5 2 4 2 3 2 2 3 2 4 2];
    assert(numel(p)==counts(n) && ~isempty(ax.Legend))
    switch n
        case 1
            assert(p(1).YData(201)==4 && p(2).YData(201)==3 && isequal(p(4).YData,[1 3]))
        case 2
            assert(max(abs(p(2).YData-fliplr(p(2).YData)))<1e-13 && abs(p(2).YData(601)-1+pi/2)<1e-13)
        case 3
            assert(p(2).YData(201)==4 && p(3).YData(501)==5 && isequal(p(1).YData([201 501]),[4 5]))
        case 4
            assert(p(2).YData(401)==0 && p(2).XData(end)==5.9 && p(2).YData(end)<-9 && p(1).YData(end)==0)
        case 5
            assert(p(2).YData(501)==1 && p(3).YData(501)==0 && p(3).YData(end)<-10)
        case 6
            assert(isequal(p(1).YData,[5 2 8]) && isequal(p(2).YData,[0 6 6]))
        case 7
            assert(isequal(p(2).YData,p(1).YData(101:100:401)))
        case 8
            assert(isequal(p(1).YData([1 401 601]),[2 -2 2]) && p(2).YData(401)==0 && p(3).YData(201)==0)
        case 9
            assert(isequal(p(1).XData,[0 600]) && isequal(p(1).YData,[0 250]) && ax.DataAspectRatio(1)==ax.DataAspectRatio(2))
        case 10
            assert(all(abs(p(4).XData.^2+p(4).YData.^2-16)<1e-14))
        case 11
            assert(nnz(diff(p(1).YData<0.1))==2 && all(p(2).YData==0.1))
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
