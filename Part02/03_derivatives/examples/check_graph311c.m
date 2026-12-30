function logText = check_graph311c(folder)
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
    source = fileread(fullfile(here,'graph311c.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==5)
    logText = sprintf('第二篇 第 3 章　3.11 双曲函数　应用练习\nMATLAB R%s，graph311c.m 分节实测\n', ...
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
    fprintf('GRAPH311C_OK sections=4\n')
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
            file = fullfile(folder,sprintf('graph311c_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        'x_m = -3.8497 3.8497'
        'right_m = 8.0533 5.8547 4.9068'
        'v4_mps = 9.8923 4.9497'
        'peak = 0.76159416 0.99505475 0.99999997'
    };
    assert(strcmp(out,expected{n}),out)
end

function verifyPanels(ax,n)
    p = flipud(findobj(ax,'Type','line'));
    x = p(1).XData;
    assert(isreal(x) && all(diff(x)>0))
    count = [5 3 3 3];
    assert(numel(p)==count(n))
    switch n
        case 1
            expected = 15-4*cosh(x/4);
            assert(isequal(x([1 end]),[-5 5]) && max(expected)==11)
            assert(isequal(p(2).YData,[9 9]) && isequal(p(2).XData,[-5 5]))
            z = p(5).XData;
            assert(max(abs(15-4*cosh(z/4)-9))<1e-13 && z(1)<0 && z(2)>0)
            assert(isequal(p(5).YData,[9 9]))
            for i = 1:2
                assert(isequal(p(i+2).YData,[0 9]) && all(p(i+2).XData==z(i)))
            end
        case 2
            a = [5;10;20];
            expected = 4+2*a.*sinh(x./(2*a)).^2;
            assert(all(diff(expected(:,end))<0) && all(min(expected,[],2)==4))
            labels = {'a = 5 m','a = 10 m','a = 20 m'};
        case 3
            V = sqrt(19.6./[0.2;0.8]);
            expected = V.*tanh(9.8*x./V);
            assert(max(abs(p(3).YData-0.9*V.'))<1e-12)
            assert(max(abs(p(3).XData-log(19)*V.'/19.6))<1e-12)
            labels = {'k = 0.2 kg/m','k = 0.8 kg/m'};
        case 4
            expected = tanh([1;3;9]*sin(pi*x));
            labels = {'n = 1','n = 3','n = 9'};
            assert(all(ismember([-1 0 1],x)))
            for k = 1:3
                assert(all(p(k).YData(ismember(x,[-1 0 1]))==0))
            end
    end
    if ismember(n,[2 3])
        assert(ax.Legend.Position(2)>ax.Position(2)-ax.YLim(1)*ax.Position(4)/diff(ax.YLim))
    end
    if n>1, assert(isequal(reshape(ax.Legend.String,1,[]),labels)); end
    for k = 1:size(expected,1)
        assert(isequal(p(k).XData,x) && isequal(size(p(k).YData),size(x)))
        assert(isreal(p(k).YData) && all(isfinite(p(k).YData)))
        assert(max(abs(p(k).YData-expected(k,:)))<1e-12)
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
