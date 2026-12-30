function logText = check_approxgraph310(folder)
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
    source = fileread(fullfile(here,'approxgraph310.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==5)
    logText = sprintf('第二篇 第 3 章　探索专题　多项式近似\nMATLAB R%s，approxgraph310.m 分节实测\n', ...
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
    fprintf('APPROXGRAPH310_OK sections=4\n')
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
            file = fullfile(folder,sprintf('approxgraph310_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        'x = 3: f = -0.989992, L = 1.0, P = -3.5'
        'x = -1.26124243 1.26124243'
        'x = 31: f = 6.000, L = 7.500, P = 4.125'
        'x = 5: 0.283662 -11.500000 14.541667 -7.159722 2.528398'
    };
    assert(strcmp(out,expected{n}),out)
end

function verifyPanels(ax,n)
    p = flipud(findobj(ax,'Type','line'));
    x = p(1).XData;
    assert(isreal(x) && all(diff(x)>0))
    count = [5 6 5 5];
    assert(numel(p)==count(n))
    switch n
        case 1
            labels = {'cos x','切线 L','抛物线 P'};
            assert(isequal(x([1 end]),[-3 3]))
            expected = [cos(x); ones(size(x)); polyval([-0.5 0 1],x)];
            checkGuide(p(4),3,[-3.5 1])
            assert(isequal(p(5).XData,[3 3 3]))
            assert(isequal(p(5).YData,[cos(3) 1 -3.5]))
        case 2
            labels = {'cos x + 0.1','cos x − 0.1','抛物线 P'};
            assert(isequal(x([1 end]),[-1.7 1.7]))
            expected = [cos(x)+0.1; cos(x)-0.1; polyval([-0.5 0 1],x)];
            z = p(6).XData;
            h = p(6).YData;
            assert(max(abs(z-[-1 1]*1.2612424278583974))<1e-12)
            assert(all(ismember(z,ax.XTick)))
            assert(max(abs(h+0.1-cos(z)))<1e-12 && max(abs(h-1+z.^2/2))<1e-12)
            for k = 1:2
                checkGuide(p(k+3),z(k),[0 h(k)])
            end
        case 3
            labels = {'平方根函数','切线 L','抛物线 P'};
            assert(isequal(x([1 end]),[-5 31]))
            expected = [sqrt(x+5); (x+14)/6; polyval([-1 44 488],x)/216];
            assert(all(expected(:,x==4)==3,'all') && any(x==4))
            checkGuide(p(4),31,[4.125 7.5])
            assert(isequal(p(5).XData,[-5 4 31 31 31]))
            assert(isequal(p(5).YData,[0 3 6 7.5 4.125]))
        case 4
            labels = {'cos x','T_2','T_4','T_6','T_8'};
            assert(isequal(ax.XLim,[-5 5]) && isequal(ax.YLim,[-1.4 1.4]))
            assert(isequal(x([1 end]),ax.XLim))
            c = [1 -1/2 1/24 -1/720 1/40320];
            expected = zeros(5,numel(x));
            expected(1,:) = cos(x);
            for k = 2:5
                expected(k,:) = polyval(c(k:-1:1),x.^2);
                assert(all(abs(expected(k,[1 end]))>1.4))
            end
            assert(abs(expected(2,end)-cos(5))<abs(expected(3,end)-cos(5)))
    end
    assert(isequal(reshape(ax.Legend.String,1,[]),labels))
    for k = 1:size(expected,1)
        assert(isequal(p(k).XData,x) && isequal(size(p(k).YData),size(x)))
        assert(isreal(p(k).YData) && all(isfinite(p(k).YData)))
        assert(max(abs(p(k).YData-expected(k,:)))<1e-12)
    end
end

function checkGuide(lineHandle,x,y)
    assert(isequal(lineHandle.XData,[x x]) && isequal(lineHandle.YData,y))
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
