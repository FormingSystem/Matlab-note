function logText = check_graph311a(folder)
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
    source = fileread(fullfile(here,'graph311a.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==3)
    logText = sprintf('第二篇 第 3 章　3.11 双曲函数　H26、H32\nMATLAB R%s，graph311a.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,2);
    for n = 1:2
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:2,''),strjoin(outputs,newline)))
    fprintf('GRAPH311A_OK sections=2\n')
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
        assert(strcmp(ax.XLabel.String,'x') && strcmp(ax.YLabel.String,'y'))
        assert(isscalar(findall(ax,'Tag','origin')))
        hx = findall(ax,'Tag','xArrow');
        hy = findall(ax,'Tag','yArrow');
        assert(max(hx.XData)>ax.XLim(2) && max(hy.YData)>ax.YLim(2))
        verifyPanels(ax,n)
        if ~isempty(folder)
            file = fullfile(folder,sprintf('graph311a_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {'x = 0: NaN 1 NaN','x = 1: 0.8814 0 NaN'};
    assert(strcmp(out,expected{n}),out)
end

function verifyPanels(ax,n)
    p = flipud(findobj(ax,'Type','line'));
    x = p(1).XData;
    step = [200 1000];
    m = step(n);
    assert(max(abs(x-(-3*m:3*m)/m))<1e-14)
    if n==1
        labels = {'csch x','sech x','coth x'};
        mask = [x~=0; true(size(x)); x~=0];
        assert(numel(p)==3)
    else
        labels = {'acsch x','asech x','acoth x'};
        mask = [x~=0; x>0 & x<=1; abs(x)>1];
        assert(numel(p)==4 && p(4).XData==1 && p(4).YData==0)
        assert(strcmp(p(4).Marker,'o') && ~strcmp(p(4).MarkerFaceColor,'none'))
    end
    assert(isequal(reshape(ax.Legend.String,1,[]),labels))
    fn = {@sinh,@cosh,@tanh};
    for j = 1:3
        v = p(j).YData;
        k = mask(j,:);
        assert(isequal(p(j).XData,x) && isequal(isnan(v),~k))
        assert(isreal(v) && all(isfinite(v(k))))
        if n==1
            assert(max(abs(v(k).*fn{j}(x(k))-1))<1e-13)
        else
            assert(max(abs(fn{j}(v(k)).*x(k)-1))<1e-13)
            if j==2, assert(all(v(k)>=0)), end
        end
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
